# Gate policy

The only file the assurance gate reads. Changes to it are changes to what reaches production, so it is owned (CODEOWNERS) and changed only by pull request.

**Decisions:** `block` fails the pull request. `warn` passes, but the finding is listed for follow-up. `record` passes, with the reason recorded: the advice is conventional for multi-tenant production and does not fit this deployment. `accept` comes only from an exception that names one exact finding, with an approver and an expiry.

## Policy

| Field | Value |
|---|---|
| Version | 1.1.0 |
| Owner | @mejiaroo1 |
| Default | block |

Anything not decided below blocks. A new check that nobody has thought about yet is not a pass.

## Rules

| Source | Match | Decision | Objective / reason |
|---|---|---|---|
| checkov | CKV_AWS_20 | block | No public exposure of student data |
| checkov | CKV2_AWS_6 | block | No public exposure of student data |
| checkov | CKV_GCP_28 | block | No public exposure of student data |
| checkov | CKV_GCP_29 | block | No public exposure of student data (uniform access, no per-object ACLs) |
| checkov | CKV_GCP_114 | block | No public exposure of student data |
| checkov | CKV_AWS_62 | block | Least privilege for the pipeline |
| checkov | CKV_AWS_63 | block | Least privilege for the pipeline |
| checkov | CKV_AWS_286 | block | Least privilege for the pipeline |
| checkov | CKV_AWS_287 | block | Least privilege for the pipeline |
| checkov | CKV_AWS_288 | block | Least privilege for the pipeline |
| checkov | CKV_AWS_289 | block | Least privilege for the pipeline |
| checkov | CKV_AWS_290 | block | Least privilege for the pipeline |
| checkov | CKV_AWS_355 | block | Least privilege for the pipeline |
| checkov | CKV2_AWS_40 | block | Least privilege for the pipeline |
| checkov | CKV_GCP_117 | block | Least privilege for the pipeline |
| checkov | CKV_GCP_49 | block | Least privilege for the pipeline |
| checkov | CKV_AWS_393 | block | Only this pipeline may deploy |
| checkov | CKV_GCP_118 | block | Only this pipeline may deploy |
| checkov | CKV_GCP_125 | block | Only this pipeline may deploy |
| checkov | CKV_AWS_24 | block | Restricted administrative access |
| checkov | CKV_GCP_2 | block | Restricted administrative access |
| checkov | CKV_GCP_32 | block | Restricted administrative access |
| checkov | CKV_AWS_79 | block | Restricted administrative access (instance credentials) |
| checkov | CKV_AWS_23 | block | Reviewable network rules: every rule states its purpose |
| checkov | CKV_AWS_382 | block | Restricted network egress |
| checkov | CKV_AWS_251 | block | Audited change |
| checkov | CKV_AWS_67 | block | Audited change |
| checkov | CKV_AWS_36 | block | Audited change (tamper-evident logs) |
| checkov | CKV_AWS_18 | block | Audited change: every bucket of student data logs access (exceptions below name the two buckets audited another way) |
| checkov | CKV_AWS_21 | block | Recoverable student data |
| checkov | CKV_GCP_78 | block | Recoverable student data |
| checkov | CKV_AWS_8 | block | Data at rest encrypted |
| checkov | CKV2_AWS_41 | block | Workload identity, not stored keys |
| checkov | CKV_GCP_39 | block | Trusted boot of the application server |
| checkov | CKV_GCP_40 | block | No unplanned public exposure of servers |
| checkov | CKV_AWS_126 | block | Operational visibility |
| checkov | CKV_AWS_135 | block | Platform baseline |
| checkov | CKV2_AWS_61 | warn | Wanted, not built: retention schedule for exports awaits the registrar's records-retention decision |
| checkov | CKV_AWS_252 | warn | Wanted, not built: alerting on trail delivery failures |
| checkov | CKV2_AWS_10 | warn | Wanted, not built: CloudWatch alerting on audit events |
| checkov | CKV_AWS_144 | record | Replication: exports are rebuildable from the student information system; a second copy adds exposure, not resilience |
| checkov | CKV_AWS_145 | record | Customer-managed KMS keys: single-tenant system, no key-separation requirement; SSE-S3 is in place |
| checkov | CKV_AWS_35 | record | Customer-managed KMS keys for trail logs: same reasoning as CKV_AWS_145 |
| checkov | CKV_GCP_38 | record | Customer-supplied disk keys: single tenant; Google-managed encryption is in place |
| checkov | CKV2_AWS_62 | record | Bucket event notifications: nothing consumes them |
| checkov | CKV_GCP_62 | record | Bucket usage logs: object access is audited by Data Access audit logs instead |
| zizmor | level:high | block | Protected pipeline |
| zizmor | level:medium | block | Protected pipeline |
| zizmor | level:low | warn | Protected pipeline: reviewed, not blocking |
| zizmor | level:informational | record | Protected pipeline: informational |

## Exceptions

Exceptions name one exact finding (source, check, resource), with a reason, an approver and an expiry. Expired exceptions stop applying automatically.

| Source | Check | Resource | Reason | Approver | Expires |
|---|---|---|---|---|---|
| checkov | CKV_AWS_18 | iac/aws/main.tf:aws_s3_bucket.exports | Object-level reads and writes on exports are audited by CloudTrail data events (aws_cloudtrail.audit, event_selector); server access logs would duplicate them less reliably | @mejiaroo1 | 2027-06-30 |
| checkov | CKV_AWS_18 | iac/aws/main.tf:aws_s3_bucket.audit | Access logs for the audit-log bucket would have to go to another bucket that itself needs logging; the bucket is written only by CloudTrail, versioned and private | @mejiaroo1 | 2027-06-30 |
| checkov | CKV_GCP_40 | iac/gcp/main.tf:google_compute_instance.app | Students reach the app directly on 443 until the HTTPS load balancer is built; SSH is closed to the internet (IAP only) | @mejiaroo1 | 2027-01-31 |

## Change log

| Version | Change |
|---|---|
| 0.1.0 | Starter: no rules, default warn (everything passes) |
| 1.0.0 | Default block; every check mapped to a control objective; conventional multi-tenant advice recorded with reasons |
| 1.1.0 | S3 access logging blocks by default; three exact-finding exceptions with approver and expiry, added with the infrastructure fixes |
