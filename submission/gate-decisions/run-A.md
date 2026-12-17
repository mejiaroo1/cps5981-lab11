# Gate decision: PASSED

| Field | Value |
|---|---|
| Policy | gate-policy.md v0.1.0 (owner @mejiaroo1, default `warn`) |
| Run | https://github.com/mejiaroo1/cps5981-lab11/actions/runs/49963249290 |
| Commit | `c88334afb6d878a297bc75a5bddb3c1e2c0861dc` |
| Event | push |
| Findings | 55: block 0, warn 55, record 0, accepted by exception 0 |

## Decisions

| Decision | Source | Check | Level | Resource | Why |
|---|---|---|---|---|---|
| warn | checkov | CKV2_AWS_10 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | policy default |
| warn | checkov | CKV2_AWS_40 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | policy default |
| warn | checkov | CKV2_AWS_41 | unrated | `iac/aws/main.tf:aws_instance.app` | policy default |
| warn | checkov | CKV2_AWS_6 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | policy default |
| warn | checkov | CKV2_AWS_61 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | policy default |
| warn | checkov | CKV2_AWS_62 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | policy default |
| warn | checkov | CKV_AWS_126 | unrated | `iac/aws/main.tf:aws_instance.app` | policy default |
| warn | checkov | CKV_AWS_135 | unrated | `iac/aws/main.tf:aws_instance.app` | policy default |
| warn | checkov | CKV_AWS_144 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | policy default |
| warn | checkov | CKV_AWS_145 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | policy default |
| warn | checkov | CKV_AWS_18 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | policy default |
| warn | checkov | CKV_AWS_20 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | policy default |
| warn | checkov | CKV_AWS_21 | unrated | `iac/aws/main.tf:aws_s3_bucket.exports` | policy default |
| warn | checkov | CKV_AWS_23 | unrated | `iac/aws/main.tf:aws_security_group.app` | policy default |
| warn | checkov | CKV_AWS_24 | unrated | `iac/aws/main.tf:aws_security_group.app` | policy default |
| warn | checkov | CKV_AWS_251 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | policy default |
| warn | checkov | CKV_AWS_252 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | policy default |
| warn | checkov | CKV_AWS_286 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | policy default |
| warn | checkov | CKV_AWS_287 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | policy default |
| warn | checkov | CKV_AWS_288 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | policy default |
| warn | checkov | CKV_AWS_289 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | policy default |
| warn | checkov | CKV_AWS_290 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | policy default |
| warn | checkov | CKV_AWS_35 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | policy default |
| warn | checkov | CKV_AWS_355 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | policy default |
| warn | checkov | CKV_AWS_36 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | policy default |
| warn | checkov | CKV_AWS_382 | unrated | `iac/aws/main.tf:aws_security_group.app` | policy default |
| warn | checkov | CKV_AWS_393 | unrated | `iac/aws/main.tf:aws_iam_role.deploy` | policy default |
| warn | checkov | CKV_AWS_62 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | policy default |
| warn | checkov | CKV_AWS_63 | unrated | `iac/aws/main.tf:aws_iam_role_policy.deploy` | policy default |
| warn | checkov | CKV_AWS_67 | unrated | `iac/aws/main.tf:aws_cloudtrail.audit` | policy default |
| warn | checkov | CKV_AWS_79 | unrated | `iac/aws/main.tf:aws_instance.app` | policy default |
| warn | checkov | CKV_AWS_8 | unrated | `iac/aws/main.tf:aws_instance.app` | policy default |
| warn | checkov | CKV_GCP_114 | unrated | `iac/gcp/main.tf:google_storage_bucket.exports` | policy default |
| warn | checkov | CKV_GCP_117 | unrated | `iac/gcp/main.tf:google_project_iam_member.deploy_owner` | policy default |
| warn | checkov | CKV_GCP_118 | unrated | `iac/gcp/main.tf:google_iam_workload_identity_pool_provider.github` | policy default |
| warn | checkov | CKV_GCP_125 | unrated | `iac/gcp/main.tf:google_iam_workload_identity_pool_provider.github` | policy default |
| warn | checkov | CKV_GCP_2 | unrated | `iac/gcp/main.tf:google_compute_firewall.ssh` | policy default |
| warn | checkov | CKV_GCP_28 | unrated | `iac/gcp/main.tf:google_storage_bucket_iam_member.exports_public` | policy default |
| warn | checkov | CKV_GCP_29 | unrated | `iac/gcp/main.tf:google_storage_bucket.exports` | policy default |
| warn | checkov | CKV_GCP_32 | unrated | `iac/gcp/main.tf:google_compute_instance.app` | policy default |
| warn | checkov | CKV_GCP_38 | unrated | `iac/gcp/main.tf:google_compute_instance.app` | policy default |
| warn | checkov | CKV_GCP_39 | unrated | `iac/gcp/main.tf:google_compute_instance.app` | policy default |
| warn | checkov | CKV_GCP_40 | unrated | `iac/gcp/main.tf:google_compute_instance.app` | policy default |
| warn | checkov | CKV_GCP_49 | unrated | `iac/gcp/main.tf:google_project_iam_member.deploy_owner` | policy default |
| warn | checkov | CKV_GCP_62 | unrated | `iac/gcp/main.tf:google_storage_bucket.exports` | policy default |
| warn | checkov | CKV_GCP_78 | unrated | `iac/gcp/main.tf:google_storage_bucket.exports` | policy default |
| warn | zizmor | artipacked | medium | `.github/workflows/assure.yml:jobs.assure.steps.0@L15` | policy default |
| warn | zizmor | artipacked | medium | `.github/workflows/drift-check.yml:jobs.drift.steps.0@L15` | policy default |
| warn | zizmor | template-injection | high | `.github/workflows/assure.yml:jobs.assure.steps.2@L19` | policy default |
| warn | zizmor | unpinned-uses | high | `.github/workflows/assure.yml:jobs.assure.steps.0@L15` | policy default |
| warn | zizmor | unpinned-uses | high | `.github/workflows/assure.yml:jobs.assure.steps.1@L16` | policy default |
| warn | zizmor | unpinned-uses | high | `.github/workflows/assure.yml:jobs.assure.steps.8@L34` | policy default |
| warn | zizmor | unpinned-uses | high | `.github/workflows/drift-check.yml:jobs.drift.steps.0@L15` | policy default |
| warn | zizmor | unpinned-uses | high | `.github/workflows/drift-check.yml:jobs.drift.steps.1@L16` | policy default |
| warn | zizmor | unpinned-uses | high | `.github/workflows/drift-check.yml:jobs.drift.steps.4@L32` | policy default |
