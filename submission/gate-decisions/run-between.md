# Gate decision: BLOCKED

| Field | Value |
|---|---|
| Policy | gate-policy.md v1.1.0 (owner @mejiaroo1, default `block`) |
| Run | https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49963984834 |
| Commit | `f2a9d7783062c0f945a311fcbf939d04469e9cbe` |
| Event | pull_request |
| Findings | 25: block 9, warn 4, record 9, accepted by exception 3 |

## Decisions

| Decision | Source | Check | Level | Resource | Why |
|---|---|---|---|---|---|
| block | zizmor | artipacked | medium | `.github/workflows/assure.yml:jobs.assure.steps.0@L15` | rule: zizmor level medium |
| block | zizmor | artipacked | medium | `.github/workflows/drift-check.yml:jobs.drift.steps.0@L15` | rule: zizmor level medium |
| block | zizmor | template-injection | high | `.github/workflows/assure.yml:jobs.assure.steps.2@L19` | rule: zizmor level high |
| block | zizmor | unpinned-uses | high | `.github/workflows/assure.yml:jobs.assure.steps.0@L15` | rule: zizmor level high |
| block | zizmor | unpinned-uses | high | `.github/workflows/assure.yml:jobs.assure.steps.1@L16` | rule: zizmor level high |
| block | zizmor | unpinned-uses | high | `.github/workflows/assure.yml:jobs.assure.steps.8@L34` | rule: zizmor level high |
| block | zizmor | unpinned-uses | high | `.github/workflows/drift-check.yml:jobs.drift.steps.0@L15` | rule: zizmor level high |
| block | zizmor | unpinned-uses | high | `.github/workflows/drift-check.yml:jobs.drift.steps.1@L16` | rule: zizmor level high |
| block | zizmor | unpinned-uses | high | `.github/workflows/drift-check.yml:jobs.drift.steps.4@L32` | rule: zizmor level high |
| warn | checkov | CKV2_AWS_10 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | rule: checkov CKV2_AWS_10 |
| warn | checkov | CKV2_AWS_61 | unrated | `iac/aws/main.tf:aws_s3_bucket.audit` | rule: checkov CKV2_AWS_61 |
| warn | checkov | CKV2_AWS_61 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV2_AWS_61 |
| warn | checkov | CKV_AWS_252 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | rule: checkov CKV_AWS_252 |
| record | checkov | CKV2_AWS_62 | unrated | `iac/aws/main.tf:aws_s3_bucket.audit` | rule: checkov CKV2_AWS_62 |
| record | checkov | CKV2_AWS_62 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV2_AWS_62 |
| record | checkov | CKV_AWS_144 | unrated | `iac/aws/main.tf:aws_s3_bucket.audit` | rule: checkov CKV_AWS_144 |
| record | checkov | CKV_AWS_144 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV_AWS_144 |
| record | checkov | CKV_AWS_145 | unrated | `iac/aws/main.tf:aws_s3_bucket.audit` | rule: checkov CKV_AWS_145 |
| record | checkov | CKV_AWS_145 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV_AWS_145 |
| record | checkov | CKV_AWS_35 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | rule: checkov CKV_AWS_35 |
| record | checkov | CKV_GCP_38 | unrated | `iac/gcp/main.tf:google_compute_instance.app` | rule: checkov CKV_GCP_38 |
| record | checkov | CKV_GCP_62 | unrated | `iac/gcp/main.tf:google_storage_bucket.exports` | rule: checkov CKV_GCP_62 |
| accept | checkov | CKV_AWS_18 | unrated | `iac/aws/main.tf:aws_s3_bucket.audit` | exception: Access logs for the audit-log bucket would have to go to another bucket that itself needs logging; the bucket is written only by CloudTrail, versioned and private (approver @mejiaroo1, expires 2027-06-30) |
| accept | checkov | CKV_AWS_18 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | exception: Object-level reads and writes on exports are audited by CloudTrail data events (aws_cloudtrail.audit, event_selector); server access logs would duplicate them less reliably (approver @mejiaroo1, expires 2027-06-30) |
| accept | checkov | CKV_GCP_40 | unrated | `iac/gcp/main.tf:google_compute_instance.app` | exception: Students reach the app directly on 443 until the HTTPS load balancer is built; SSH is closed to the internet (IAP only) (approver @mejiaroo1, expires 2027-01-31) |
