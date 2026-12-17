# Remediation diff: the change, and the reason for each element

The full unified diff from the starter (`c88334a`) to the final templates on `main` (`d7efbb1`) is in [`remediation.patch`](remediation.patch). The templates as they were and as they are now are in [`iac-before/`](iac-before/) and [`iac-after/`](iac-after/), and both match the `iac-snapshot` in the Run A and Run C3 artifacts byte for byte. Every element went through a pull request:

- **PR #1** made three changes: policy v1.0.0, then the infrastructure fixes plus policy v1.1.0, then the pipeline fixes.
- **PR #2** reconciled the drift.
- **PR #3** and **PR #5** fixed two defects in my own remediation that review found and the scanner did not.

The fixes are organised by control objective, not by check ID. A check ID says what one scanner rule looked for. The objective says what the system has to guarantee, and it is the same on both clouds.

## 1. No public exposure of student data (W1)

| Element | AWS | Google Cloud | Reason |
|---|---|---|---|
| Remove the public grant | `aws_s3_bucket_acl` with `public-read` deleted | `google_storage_bucket_iam_member.exports_public` (`allUsers`, objectViewer) deleted | Exports hold student advising records. Nothing in the system needs anonymous reads. |
| Make a public grant impossible later | `aws_s3_bucket_public_access_block` with all four flags `true`; `aws_s3_bucket_ownership_controls` set to `BucketOwnerEnforced` (ACLs disabled) | `public_access_prevention = "enforced"`; `uniform_bucket_level_access = true` | Deleting the grant fixes today's state only. The guard makes a future public ACL or binding fail when applied, so the next mistake gets refused, not merely reviewed. |
| Versioning | `aws_s3_bucket_versioning` Enabled | `versioning { enabled = true }` | Lets you recover from a bad pipeline write or a deletion. The new deploy identity can write here (section 2), so a bad write must be undoable. |

## 2. Least privilege for the pipeline (W2)

| Element | AWS | Google Cloud | Reason |
|---|---|---|---|
| Replace owner with the one task | `Action "*" / Resource "*"` became `s3:PutObject` and `s3:GetObject` on `exports/*` only | `roles/owner` on the project became `roles/storage.objectAdmin` on the exports bucket only | The pipeline publishes exports and does nothing else. A token stolen from a pipeline run was account owner, and is now one bucket's writer. |
| Separate the workload identity | New `aws_iam_role.app` + instance profile: `ssm:GetParameter` on one parameter ARN | New `google_service_account.app` + `secretAccessor` on one secret | The application server had no identity, so it could only have held stored keys (CKV2_AWS_41). Its identity is separate from the deploy identity, so neither can do the other's job. |

## 3. Only this pipeline may deploy (W3)

| Element | AWS | Google Cloud | Reason |
|---|---|---|---|
| Condition the federation on the subject | Trust policy adds `token.actions.githubusercontent.com:sub = repo:mejiaroo1/cps5981-lab11:ref:refs/heads/main` alongside the existing `aud` | `attribute_condition = "assertion.sub == 'repo:mejiaroo1/cps5981-lab11:ref:refs/heads/main'"` | Before, any repository on GitHub could mint a token that this account accepted. The subject names this repository *and* the branch, and the branch is protected (section 7). A pull request from a fork cannot get a token. |
| Narrow who may impersonate | n/a (the role is the boundary) | `principalSet://…/*` became `principal://…/subject/repo:mejiaroo1/cps5981-lab11:ref:refs/heads/main` | On GCP the pool condition and the impersonation binding are separate controls. Fixing only one leaves the other wide. |

## 4. Restricted administrative access (W4)

| Element | AWS | Google Cloud | Reason |
|---|---|---|---|
| Close SSH to the internet | Port 22 ingress deleted outright. Administration goes through SSM Session Manager, which is IAM-authorised and recorded in CloudTrail | `allow-ssh` from `0.0.0.0/0` became `allow-ssh-from-iap` from `35.235.240.0/20` (Identity-Aware Proxy only) | Every administrative session is now authenticated by the cloud's identity system and logged. The platforms differ: AWS needs no port at all, while GCP's IAP still arrives on 22 from Google's proxy range. |
| Make the replacement path work (PR #5) | `aws_iam_role_policy_attachment.app_session_manager`: `AmazonSSMManagedInstanceCore` on the app role | IAP needs no instance-side grant. Operators need `roles/iap.tunnelResourceAccessor`, which is granted to people outside this template | **Found by review while writing Memo 11, not by the scanner.** Port 22 was gone, but the role held only `ssm:GetParameter`, so the SSM agent could not register. There was no administrative path at all: a fix that leaves no way to administer the host gets reverted under pressure. Checkov reported 16 findings either way. |
| Close the other doors to the host | `metadata_options { http_tokens = "required" }` (IMDSv2) | `block-project-ssh-keys = true`; Shielded VM (secure boot, vTPM, integrity monitoring) | A project-wide SSH key, or a metadata request triggered by SSRF, would let someone bypass the closed port. |
| State the purpose of every rule | Descriptions on every ingress and egress rule | n/a | A rule with no stated purpose is how `temp-debug-ssh` (W8) lived for a month. |
| Narrow egress | `-1` to `0.0.0.0/0` became 443 out, plus 5432 to the VPC CIDR only | (GCP default egress unchanged; see control comparison) | The host needs package mirrors, the cloud APIs and its database, and nothing else. |

## 5. Audited change (W5)

| Element | AWS | Google Cloud | Reason |
|---|---|---|---|
| Turn the audit trail on | `enable_logging = true`, `is_multi_region_trail = true`, `enable_log_file_validation = true` | n/a (admin activity is always on) | The AWS trail existed but recorded nothing: it looked like a control while doing nothing. |
| Record reads and writes of student data | `event_selector` with `AWS::S3::Object` data events on `exports/` | `audit_log_config` adds `DATA_READ` and `DATA_WRITE` beside `ADMIN_READ` | Who read a student's export is the question an incident on this system raises. Both clouds leave data events off by default. |
| Give the trail its own bucket | New `aws_s3_bucket.audit`, private, versioned and encrypted. Before, the trail wrote into the exports bucket | n/a | Audit logs sat next to the data they audit, and the deploy identity could write to that bucket. |
| Let CloudTrail deliver (PR #3) | `aws_s3_bucket_policy.audit`: `GetBucketAcl` and `PutObject` under `AWSLogs/<account>/`, both restricted to this trail's ARN; `depends_on` on the trail | n/a | **Found by review, not by the scanner.** Checkov reported the same 16 findings with and without this policy, yet AWS will not create a trail whose bucket does not grant delivery. Without it, the audited-change control was green in the gate and absent in the account. |

## 6. Secrets not in templates (W6)

| Element | AWS | Google Cloud | Reason |
|---|---|---|---|
| Remove the password from the start-up script | `pass=Cougar-Advising-2026` deleted; `user_data` reads `/cougar-advising/db-password` with `aws ssm get-parameter --with-decryption` at boot | `metadata_startup_script` reads `cougar-advising-db-password` with `gcloud secrets versions access latest` | User data and instance metadata can be read by anyone who can describe the instance, and they are kept in Terraform state and version control. **Neither scanner reported this** (see control comparison). |
| Protect the rendered file | `chmod 600 /etc/advising/db.conf` | same | The secret still ends up on disk, so it is readable by its owner only. |

What this fix moved and did not remove: the secret now has to exist in the environment, outside any template, before the first boot. That requirement is the subject of Memo 11.

## 7. Protected pipeline (W7)

| Element | Change | Reason |
|---|---|---|
| Least privilege | `permissions: write-all` became `permissions: {}` at the top, with `contents: read` per job (`assure`, `drift`) | The gate only reads. A compromised step under `write-all` could push to the repository, approve or merge pull requests, or rewrite releases. zizmor's default persona did **not** report `write-all`, so this was found by review. |
| Pin actions by commit | `actions/checkout@v4` became `@11bd719… # v4.2.2`; `setup-python@v5` became `@a26af69… # v5.6.0`; `upload-artifact@v4` became `@ea165f8… # v4.6.2`; `hashicorp/setup-terraform@v3` became `@b9cd54a… # v3.1.2` | A tag can be moved to different code. A commit SHA cannot. These actions run with the job's token, so they belong to the supply chain (zizmor `unpinned-uses`, 6 findings). |
| Remove expression injection | `run: echo "Assuring change ${{ github.event.pull_request.title }}"` became `env: PR_TITLE: …` plus `printf '%s' "$PR_TITLE"` | A pull request title is text written by an attacker. Spliced into a script, a title such as `` `curl evil|sh` `` runs. Passed through the environment, it stays data (zizmor `template-injection`, high). |
| Don't leave the token on disk | `persist-credentials: false` on every checkout | `actions/checkout` otherwise writes the token into `.git/config`, where a later step, or the uploaded artifact, could pick it up (zizmor `artipacked`, 2 findings). |
| Own the gate | `.github/CODEOWNERS`: `*`, `/.github/`, `/gate/`, `/gate-policy.md`, `/iac/`, `/deployed/` all owned by `@mejiaroo1` | The pipeline cannot be edited in the commit it validates without a reviewer being asked. |
| Protect `main` | Ruleset `protect-main` (id 29766246): pull request required, status check `assure` required (strict), no deletion, no force push, no bypass actors | A direct push to `main` is refused (`branch-protection/direct-push-refused.txt`). Approvals are set to 0 because I am the only collaborator, and GitHub does not let an author approve their own pull request. With a second maintainer, this becomes 1 approval plus code-owner review. |

## 8. Declared equals deployed (W8)

| Element | Change | Reason |
|---|---|---|
| Remove `temp-debug-ssh` from the environment (PR #2) | The rule (22/tcp from `0.0.0.0/0`, "TEMPORARY: vendor debugging during the October pilot outage, remove after") was taken out of `deployed/state.json` | The rule's stated purpose had expired, and no template declared it. Reconciling meant changing the environment back to the declaration, not widening the declaration to match the environment. Run D1 FAILED (exit 2, one divergence). Run D2 PASSED. |

## 9. The policy (not a template, but the part that decides)

Version 0.1.0 had default `warn` and no rules, so all 55 findings passed (Run A). Version 1.0.0 changed the default to `block` and mapped every check to an objective (Run B blocked 45). Version 1.1.0 added three **exact-finding** exceptions: each names one check on one resource, with an approver and an expiry.

| Exception | Why accepted, not fixed |
|---|---|
| `CKV_AWS_18` on `aws_s3_bucket.exports` | CloudTrail data events already record object-level access to exports (section 5). Server access logs would duplicate them, less reliably. |
| `CKV_AWS_18` on `aws_s3_bucket.audit` | Access logs for the log bucket would need another bucket, which would itself need logs. The bucket is written only by CloudTrail. |
| `CKV_GCP_40` on `google_compute_instance.app` | Students reach the app directly on 443 until the load balancer is built. The exception expires on 2027-01-31, so it must be renewed or the server put behind the load balancer. |

`CKV_AWS_18` blocks on any other bucket, so a new bucket with no access logging still fails the gate. Six checks are `record`: they are conventional multi-tenant advice, the reason is written in the policy, and they account for 9 findings. Three are `warn` (wanted, not built), accounting for 4 findings. With the 3 accepted findings, that leaves Run C green with 16 findings, each traceable to a line in `gate-policy.md`.
