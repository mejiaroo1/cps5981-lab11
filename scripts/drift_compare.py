"""Compare declared state (rendered from iac/local) with deployed state.

Usage: drift_compare.py DECLARED.json DEPLOYED.json
Prints a markdown drift report. Exit 0: no drift. Exit 2: drift. Exit 1: cannot compare.
"""
import json
import sys


def rules(path):
    with open(path, encoding="utf-8") as fh:
        doc = json.load(fh)
    return {(r["port"], r["protocol"], r["source"]): r for r in doc.get("ingress", [])}


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        return 1
    try:
        declared, deployed = rules(sys.argv[1]), rules(sys.argv[2])
    except (OSError, ValueError, KeyError) as exc:
        print(f"# Drift report\n\nCannot compare: {exc}")
        return 1
    only_deployed = [deployed[k] for k in sorted(deployed.keys() - declared.keys(), key=str)]
    only_declared = [declared[k] for k in sorted(declared.keys() - deployed.keys(), key=str)]
    out = ["# Drift report", "", f"Declared: `{sys.argv[1]}` ({len(declared)} rules)  ",
           f"Deployed: `{sys.argv[2]}` ({len(deployed)} rules)", ""]
    if not only_deployed and not only_declared:
        out.append("**No drift:** deployed state matches the declaration.")
        print("\n".join(out))
        return 0
    out += [f"**{len(only_deployed) + len(only_declared)} divergence(s).**", "",
            "| Where | Rule | Port | Source | Stated purpose |", "|---|---|---|---|---|"]
    for r in only_deployed:
        out.append(f"| deployed only (not in any template) | {r['name']} | {r['port']}/{r['protocol']} | {r['source']} | {r.get('purpose', '')} |")
    for r in only_declared:
        out.append(f"| declared only (missing in deployment) | {r['name']} | {r['port']}/{r['protocol']} | {r['source']} | {r.get('purpose', '')} |")
    out += ["", "Every divergence has a story. Reconcile it through review: change the template, or remove the deployed change."]
    print("\n".join(out))
    return 2


if __name__ == "__main__":
    sys.exit(main())
