# Lab 11 submission · Oscar Mejia · CPS 5981 Fall 2026

Repository: https://github.com/mejiaroo1/cps5981-lab11

> **Disclosure.** The instructor's template repository is not public, and the lab page would not load, so this repository is my rebuild from the Unit 11 white paper and course delivery guide (see the top-level README). It follows the paper's layout, tool versions, seeded weaknesses, gate semantics and run sequence. The finding counts are from my rebuild and differ from the paper's (for example, 46 Checkov + 9 zizmor = 55 in Run A). Every run below is a real GitHub Actions run of this repository, and every file here was downloaded from that run's artifact.

## Run record

| Run | What was committed | Gate | Findings | Run |
|---|---|---|---|---|
| A | Starter as built (policy v0.1.0, default warn) | PASSED | 55: block 0, warn 55 | [49963249290](https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49963249290) |
| B | Policy v1.0.0 on PR #1 | **BLOCKED** | 55: block 45, warn 3, record 7 | [49963552803](https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49963552803) |
| (between) | Infrastructure fixed by control objective; policy v1.1.0 with 3 exact exceptions | BLOCKED | 25: block 9 (all pipeline), warn 4, record 9, accepted 3 | [49963984834](https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49963984834) |
| C | Pipeline hardened, CODEOWNERS added | PASSED | 16: block 0, warn 4, record 9, accepted 3 | [49964126266](https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49964126266) |
| C2 | PR #3: CloudTrail delivery policy (a review finding the scanner passed) | PASSED | 16: block 0, warn 4, record 9, accepted 3 | [49964731754](https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49964731754) |
| C3 | PR #5: Session Manager permissions for the app role (a second review finding the scanner passed) | PASSED | 16: block 0, warn 4, record 9, accepted 3 | [49965534615](https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49965534615) |
| D1 | drift-check on the starter | FAILED (exit 2) | 1 divergence: `temp-debug-ssh` 22/tcp from 0.0.0.0/0 | [49963337153](https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49963337153) |
| D2 | drift-check after reconciling through PR #2 | PASSED | No drift | [49964434453](https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49964434453) |

Pull requests:

- [#1](https://github.com/mejiaroo1/cps5981-lab11/pull/1): policy, infrastructure and pipeline (Runs B, between, C).
- [#2](https://github.com/mejiaroo1/cps5981-lab11/pull/2): drift reconciliation.
- [#3](https://github.com/mejiaroo1/cps5981-lab11/pull/3): trail delivery.
- [#4](https://github.com/mejiaroo1/cps5981-lab11/pull/4): the first version of this folder.
- [#5](https://github.com/mejiaroo1/cps5981-lab11/pull/5): the Session Manager path.
- [#6](https://github.com/mejiaroo1/cps5981-lab11/pull/6): this folder updated to the final run.

## Files

| File | What it is |
|---|---|
| [`iac-before/`](iac-before/), [`iac-after/`](iac-after/) | Both clouds' templates as they were (starter `c88334a`) and as they are (`d7efbb1`). They are identical to the `iac-snapshot` in the Run A and Run C3 artifacts. |
| [`scan-before.json`](scan-before.json), [`scan-after.json`](scan-after.json) | Raw Checkov 3.4.3 output from Run A (46 failed) and Run C3 (16 failed). |
| [`pipeline-scan-before.json`](pipeline-scan-before.json), [`pipeline-scan-after.json`](pipeline-scan-after.json) | Raw zizmor 1.32.0 output from Run A (9 findings) and Run C3 (none). |
| [`remediation-diff.md`](remediation-diff.md), [`remediation.patch`](remediation.patch) | The change and the reason for each element, by control objective, plus the full diff. |
| [`control-comparison.md`](control-comparison.md) | Eight objectives across AWS and GCP, what found each weakness, the "neither found" row, and what IaC analysis found that application analysis could not. |
| [`gate-decisions/`](gate-decisions/) | The gate's decision table from Runs A, B, between, C, C2 and C3. |
| [`drift/`](drift/) | Drift reports from Runs D1 and D2. |
| [`branch-protection/`](branch-protection/) | The `protect-main` ruleset as the API returns it, CODEOWNERS, and the refused direct push to `main`. |
| [`../gate-policy.md`](../gate-policy.md) | Policy v1.1.0: rules by objective, exact-finding exceptions and change log. |

## Limits I am stating, not hiding

- **Review is required but not independent.** The ruleset requires a pull request and a passing `assure` check, and refuses direct pushes, force pushes and deletion. It requires 0 approvals because I am the only collaborator, and GitHub does not let an author approve their own pull request. With a second maintainer this becomes 1 approval plus code-owner review.
- **The evaluator is in the repository it judges.** `gate/` and `gate-policy.md` are owned through CODEOWNERS and change only by pull request, but whoever owns the repository can still weaken them in a reviewed pull request. That kind of change shows up in the history; the gate cannot prevent it.
- **Nothing is applied to a cloud.** The CloudTrail delivery defect was found by reading the templates against AWS's documented requirements, not by an apply. `deployed/state.json` stands in for a provider refresh.
- **The ruleset was created with `gh api` as the repository owner**, not in the web settings page. No two-factor prompt appeared for that call.
