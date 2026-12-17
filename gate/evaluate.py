"""Assurance gate: decide every finding from the versioned policy in gate-policy.md.

Every finding is normalised to (source, check, level, resource). Decision order:
  1. an unexpired exception naming that exact source, check and resource;
  2. a rule matching source and check, or source and level;
  3. the policy default.
Missing evidence blocks: if either scanner output is absent or unreadable, the gate fails.
Exit 1 if anything is decided "block", else 0.
"""
import argparse
import datetime
import json
import os
import re
import sys

DECISIONS = ("block", "warn", "record", "accept")


# ---------- policy ----------
def md_tables(text):
    """Return {heading: [row dicts]} for every markdown table under a ## heading."""
    tables, heading, header = {}, None, None
    for line in text.splitlines():
        h = re.match(r"^#{1,3}\s+(.*)", line)
        if h:
            heading, header = h.group(1).strip().lower(), None
            continue
        if not line.strip().startswith("|"):
            header = None if not line.strip() else header
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if header is None:
            header = [c.lower() for c in cells]
            continue
        if all(re.fullmatch(r":?-{2,}:?", c) for c in cells):
            continue
        tables.setdefault(heading, []).append(dict(zip(header, cells)))
    return tables


def strip_code(s):
    return s.strip().strip("`").strip()


def load_policy(path):
    text = open(path, encoding="utf-8").read()
    t = md_tables(text)
    meta = {strip_code(r.get("field", "")).lower(): strip_code(r.get("value", "")) for r in t.get("gate policy", []) + t.get("policy", [])}
    default = meta.get("default", "block").lower()
    if default not in DECISIONS:
        raise ValueError(f"policy default '{default}' is not one of {DECISIONS}")
    rules = []
    for r in t.get("rules", []):
        src, match, dec = strip_code(r.get("source", "")).lower(), strip_code(r.get("match", "")), strip_code(r.get("decision", "")).lower()
        if not src or not match or dec not in DECISIONS:
            continue
        rules.append({"source": src, "match": match, "decision": dec, "why": r.get("objective / reason", r.get("reason", ""))})
    exceptions = []
    for r in t.get("exceptions", []):
        src, chk, res = (strip_code(r.get(k, "")) for k in ("source", "check", "resource"))
        if not src or not chk or not res:
            continue
        exceptions.append({"source": src.lower(), "check": chk, "resource": res, "reason": r.get("reason", ""),
                           "approver": r.get("approver", ""), "expires": strip_code(r.get("expires", ""))})
    return {"version": meta.get("version", "?"), "owner": meta.get("owner", "?"), "default": default,
            "rules": rules, "exceptions": exceptions}


# ---------- scanners ----------
def json_documents(text):
    """Checkov writes one JSON document per -d directory, back to back. Read them all."""
    dec, i, docs = json.JSONDecoder(), 0, []
    while i < len(text):
        while i < len(text) and text[i].isspace():
            i += 1
        if i >= len(text):
            break
        obj, i = dec.raw_decode(text, i)
        docs.extend(obj if isinstance(obj, list) else [obj])
    return docs


def load_checkov(path):
    reports = json_documents(open(path, encoding="utf-8").read())
    out = []
    for rep in reports:
        if not isinstance(rep, dict) or "results" not in rep:
            continue
        for f in rep["results"].get("failed_checks", []):
            level = (f.get("severity") or "unrated").lower()
            fp = (f.get("repo_file_path") or f.get("file_path") or "").lstrip("/")
            out.append({"source": "checkov", "check": f["check_id"], "level": level,
                        "resource": f"{fp}:{f.get('resource', '?')}", "title": f.get("check_name", "")})
    if not reports or not any(isinstance(r, dict) and "results" in r for r in reports):
        # checkov writes {"passed":0,"failed":0,...} summary objects when nothing was scanned
        raise ValueError("checkov output contains no scan results")
    return out


def load_zizmor(path):
    doc = json.load(open(path, encoding="utf-8"))
    if not isinstance(doc, list):
        raise ValueError("zizmor output is not a list of findings")
    out = []
    for f in doc:
        if f.get("ignored"):
            continue
        det = f.get("determinations", {})
        loc = (f.get("locations") or [{}])[0]
        sym = loc.get("symbolic", {})
        key = sym.get("key", {})
        lk = key.get("Local") or {}
        given = lk.get("given_path") or lk.get("verbatim_path") or str(key)
        route = []
        for part in (sym.get("route") or {}).get("route", []):
            route.append(str(part.get("Key", part.get("Index", ""))))
        row = (((loc.get("concrete") or {}).get("location") or {}).get("start_point") or {}).get("row")
        where = given.replace("\\", "/")
        if route:
            where += ":" + ".".join(route[:4])
        if row is not None:
            where += f"@L{row + 1}"
        out.append({"source": "zizmor", "check": f.get("ident", "?"), "level": str(det.get("severity", "unknown")).lower(),
                    "resource": where, "title": f.get("desc", "")})
    return out


# ---------- decision ----------
def decide(finding, policy, today):
    for ex in policy["exceptions"]:
        if ex["source"] == finding["source"] and ex["check"] == finding["check"] and ex["resource"] == finding["resource"]:
            try:
                live = datetime.date.fromisoformat(ex["expires"]) >= today
            except ValueError:
                live = False
            if live:
                return "accept", f"exception: {ex['reason']} (approver {ex['approver']}, expires {ex['expires']})"
    for r in policy["rules"]:
        if r["source"] != finding["source"]:
            continue
        m = r["match"]
        if m.lower().startswith("level:"):
            if finding["level"] == m.split(":", 1)[1].strip().lower():
                return r["decision"], f"rule: {r['source']} level {finding['level']}"
        elif m == finding["check"]:
            return r["decision"], f"rule: {r['source']} {m}"
    return policy["default"], "policy default"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--policy", default="gate-policy.md")
    ap.add_argument("--checkov", default="run-output/checkov.json")
    ap.add_argument("--zizmor", default="run-output/zizmor.json")
    ap.add_argument("--out", default="run-output/gate-decision.md")
    a = ap.parse_args()

    problems, findings = [], []
    policy = load_policy(a.policy)
    for name, path, loader in (("checkov", a.checkov, load_checkov), ("zizmor", a.zizmor, load_zizmor)):
        if not os.path.exists(path) or os.path.getsize(path) == 0:
            problems.append(f"{name}: no output at {path}. A check that did not run is not a check that passed.")
            continue
        try:
            findings += loader(path)
        except (ValueError, KeyError, TypeError) as exc:
            problems.append(f"{name}: unreadable output ({exc}).")

    today = datetime.date.today()
    rows = []
    for f in sorted(findings, key=lambda x: (x["source"], x["check"], x["resource"])):
        d, why = decide(f, policy, today)
        rows.append({**f, "decision": d, "why": why})
    counts = {d: sum(1 for r in rows if r["decision"] == d) for d in DECISIONS}
    blocked = counts["block"] > 0 or bool(problems)
    verdict = "BLOCKED" if blocked else "PASSED"

    env = os.environ.get
    md = [f"# Gate decision: {verdict}", "",
          "| Field | Value |", "|---|---|",
          f"| Policy | gate-policy.md v{policy['version']} (owner {policy['owner']}, default `{policy['default']}`) |",
          f"| Run | {env('GITHUB_SERVER_URL', '')}/{env('GITHUB_REPOSITORY', 'local')}/actions/runs/{env('GITHUB_RUN_ID', '-')} |",
          f"| Commit | `{env('GITHUB_SHA', 'local')}` |",
          f"| Event | {env('GITHUB_EVENT_NAME', 'local')} |",
          f"| Findings | {len(rows)}: block {counts['block']}, warn {counts['warn']}, record {counts['record']}, accepted by exception {counts['accept']} |",
          ""]
    if problems:
        md += ["## Missing evidence (blocks)", ""] + [f"- {p}" for p in problems] + [""]
    md += ["## Decisions", "", "| Decision | Source | Check | Level | Resource | Why |", "|---|---|---|---|---|---|"]
    order = {d: i for i, d in enumerate(DECISIONS)}
    for r in sorted(rows, key=lambda x: (order[x["decision"]], x["source"], x["check"], x["resource"])):
        md.append(f"| {r['decision']} | {r['source']} | {r['check']} | {r['level']} | `{r['resource']}` | {r['why']} |")
    text = "\n".join(md) + "\n"
    os.makedirs(os.path.dirname(a.out) or ".", exist_ok=True)
    open(a.out, "w", encoding="utf-8").write(text)
    summary = env("GITHUB_STEP_SUMMARY")
    if summary:
        open(summary, "a", encoding="utf-8").write(text)
    print(text)
    return 1 if blocked else 0


if __name__ == "__main__":
    sys.exit(main())
