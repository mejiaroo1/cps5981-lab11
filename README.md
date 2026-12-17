# cougar-iac · CPS 5981 Lab 11 · Infrastructure-as-Code Assurance

**Who can change what reaches production, and does that require review?**

> **Disclosure (read first).** The instructor's template (`kennethmelie/cps5981-lab11-template`) and the lab page were not available to me. The template is not public, and the lab page would not load. I rebuilt this repository from the Unit 11 technical white paper (KEAN-CPS5981-WP-011) and the course delivery guide (KEAN-CPS5981-CD-011). The rebuild follows the paper's layout, tools and versions, seeded weaknesses W1–W8, gate semantics (§3.2) and run sequence A, B, C, D1, D2. The file contents are my reconstruction, so finding counts differ from the paper's 55. Every run and scan result in `submission/` is real output from this repository's GitHub Actions runs.

Cougar Advising is declared for **AWS** (`iac/aws`) and **Google Cloud** (`iac/gcp`). The Terraform is scanned and reviewed, **never applied**: no cloud account is needed.

| Path | What it is |
|---|---|
| `iac/aws`, `iac/gcp` | the same advising system on two clouds (`[W#]` comments mark each seeded weakness and what replaced it) |
| `iac/local` | the declared network posture, rendered locally with `hashicorp/local` 2.5.2 |
| `deployed/` | the deployed state (stands in for a provider refresh of the live environment) |
| `gate-policy.md` | the versioned policy: the only file the gate reads |
| `gate/evaluate.py` | the gate: normalises Checkov and zizmor findings and decides each from the policy |
| `scripts/drift_compare.py` | declared vs deployed; exit code 2 on drift |
| `.github/workflows/assure.yml` | the assurance gate (hardened in Lab 11: least privilege, pinned actions, no injection) |
| `.github/workflows/drift-check.yml` | the scheduled drift check |
| `submission/` | the Lab 11 deliverables and run record: start at [`submission/README.md`](submission/README.md) |

## Seeded weaknesses (from the white paper)

| # | Weakness | Control objective |
|---|---|---|
| W1 | Exports bucket public (AWS ACL with no public access block; GCP `allUsers`) | No public exposure of student data |
| W2 | Deploy identity is account owner (`Action *` on `Resource *`; `roles/owner`) | Least privilege for the pipeline |
| W3 | GitHub OIDC trust with no repository condition | Only this pipeline may deploy |
| W4 | SSH open to 0.0.0.0/0 | Restricted administrative access |
| W5 | Audit trail off or incomplete | Audited change |
| W6 | Plaintext database password in start-up scripts | Secrets not in templates |
| W7 | Injectable, unpinned, over-privileged workflow | Protected pipeline |
| W8 | Port 22 rule present only in `deployed/` | Declared equals deployed |

All values are fake: no real account, project, password or credential appears here.
