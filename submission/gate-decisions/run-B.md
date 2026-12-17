# Gate decision: BLOCKED

| Field | Value |
|---|---|
| Policy | gate-policy.md v1.0.0 (owner @mejiaroo1, default `block`) |
| Run | https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49963552803 |
| Commit | `2810be0de75adece1a219f709e007ba6151e5ba1` |
| Event | pull_request |
| Findings | 55: block 45, warn 3, record 7, accepted by exception 0 |

## Decisions

| Decision | Source | Check | Level | Resource | Why |
|---|---|---|---|---|---|
| block | checkov | CKV2_AWS_40 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | rule: checkov CKV2_AWS_40 |
| block | checkov | CKV2_AWS_41 | unrated | `iac/aws/main.tf:aws_instance.app` | rule: checkov CKV2_AWS_41 |
| block | checkov | CKV2_AWS_6 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV2_AWS_6 |
| block | checkov | CKV_AWS_126 | unrated | `iac/aws/main.tf:aws_instance.app` | rule: checkov CKV_AWS_126 |
| block | checkov | CKV_AWS_135 | unrated | `iac/aws/main.tf:aws_instance.app` | rule: checkov CKV_AWS_135 |
| block | checkov | CKV_AWS_20 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV_AWS_20 |
| block | checkov | CKV_AWS_21 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV_AWS_21 |
| block | checkov | CKV_AWS_23 | unrated | `iac/aws/main.tf:aws_security_group.app` | rule: checkov CKV_AWS_23 |
| block | checkov | CKV_AWS_24 | unrated | `iac/aws/main.tf:aws_security_group.app` | rule: checkov CKV_AWS_24 |
| block | checkov | CKV_AWS_251 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | rule: checkov CKV_AWS_251 |
| block | checkov | CKV_AWS_286 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | rule: checkov CKV_AWS_286 |
| block | checkov | CKV_AWS_287 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | rule: checkov CKV_AWS_287 |
| block | checkov | CKV_AWS_288 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | rule: checkov CKV_AWS_288 |
| block | checkov | CKV_AWS_289 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | rule: checkov CKV_AWS_289 |
| block | checkov | CKV_AWS_290 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | rule: checkov CKV_AWS_290 |
| block | checkov | CKV_AWS_355 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | rule: checkov CKV_AWS_355 |
| block | checkov | CKV_AWS_36 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | rule: checkov CKV_AWS_36 |
| block | checkov | CKV_AWS_382 | unrated | `iac/aws/main.tf:aws_security_group.app` | rule: checkov CKV_AWS_382 |
| block | checkov | CKV_AWS_393 | unrated | `iac/aws/main.tf:aws_iam_role.deploy` | rule: checkov CKV_AWS_393 |
| block | checkov | CKV_AWS_62 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | rule: checkov CKV_AWS_62 |
| block | checkov | CKV_AWS_63 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | rule: checkov CKV_AWS_63 |
| block | checkov | CKV_AWS_67 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | rule: checkov CKV_AWS_67 |
| block | checkov | CKV_AWS_79 | unrated | `iac/aws/main.tf:aws_instance.app` | rule: checkov CKV_AWS_79 |
| block | checkov | CKV_AWS_8 | unrated | `iac/aws/main.tf:aws_instance.app` | rule: checkov CKV_AWS_8 |
| block | checkov | CKV_GCP_114 | unrated | `iac/gcp/main.tf:google_storage_bucket.exports` | rule: checkov CKV_GCP_114 |
| block | checkov | CKV_GCP_117 | unrated | `iac/gcp/main.tf:google_project_iam_member.deploy_owner` | rule: checkov CKV_GCP_117 |
| block | checkov | CKV_GCP_118 | unrated | `iac/gcp/main.tf:google_iam_workload_identity_pool_provider.github` | rule: checkov CKV_GCP_118 |
| block | checkov | CKV_GCP_125 | unrated | `iac/gcp/main.tf:google_iam_workload_identity_pool_provider.github` | rule: checkov CKV_GCP_125 |
| block | checkov | CKV_GCP_2 | unrated | `iac/gcp/main.tf:google_compute_firewall.ssh` | rule: checkov CKV_GCP_2 |
| block | checkov | CKV_GCP_28 | unrated | `iac/gcp/main.tf:google_storage_bucket_iam_member.exports_public` | rule: checkov CKV_GCP_28 |
| block | checkov | CKV_GCP_29 | unrated | `iac/gcp/main.tf:google_storage_bucket.exports` | rule: checkov CKV_GCP_29 |
| block | checkov | CKV_GCP_32 | unrated | `iac/gcp/main.tf:google_compute_instance.app` | rule: checkov CKV_GCP_32 |
| block | checkov | CKV_GCP_39 | unrated | `iac/gcp/main.tf:google_compute_instance.app` | rule: checkov CKV_GCP_39 |
| block | checkov | CKV_GCP_40 | unrated | `iac/gcp/main.tf:google_compute_instance.app` | rule: checkov CKV_GCP_40 |
| block | checkov | CKV_GCP_49 | unrated | `iac/gcp/main.tf:google_project_iam_member.deploy_owner` | rule: checkov CKV_GCP_49 |
| block | checkov | CKV_GCP_78 | unrated | `iac/gcp/main.tf:google_storage_bucket.exports` | rule: checkov CKV_GCP_78 |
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
| warn | checkov | CKV2_AWS_61 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV2_AWS_61 |
| warn | checkov | CKV_AWS_252 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | rule: checkov CKV_AWS_252 |
| record | checkov | CKV2_AWS_62 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV2_AWS_62 |
| record | checkov | CKV_AWS_144 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV_AWS_144 |
| record | checkov | CKV_AWS_145 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV_AWS_145 |
| record | checkov | CKV_AWS_18 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | rule: checkov CKV_AWS_18 |
| record | checkov | CKV_AWS_35 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | rule: checkov CKV_AWS_35 |
| record | checkov | CKV_GCP_38 | unrated | `iac/gcp/main.tf:google_compute_instance.app` | rule: checkov CKV_GCP_38 |
| record | checkov | CKV_GCP_62 | unrated | `iac/gcp/main.tf:google_storage_bucket.exports` | rule: checkov CKV_GCP_62 |
