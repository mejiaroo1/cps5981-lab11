# Drift report

Declared: `rendered/declared-state.json` (2 rules)  
Deployed: `deployed/state.json` (3 rules)

**1 divergence(s).**

| Where | Rule | Port | Source | Stated purpose |
|---|---|---|---|---|
| deployed only (not in any template) | temp-debug-ssh | 22/tcp | 0.0.0.0/0 | TEMPORARY: vendor debugging during the October pilot outage, remove after |

Every divergence has a story. Reconcile it through review: change the template, or remove the deployed change.
