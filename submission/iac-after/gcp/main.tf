# Cougar Advising on Google Cloud. Scanned and reviewed only; never applied.
# Remediated by control objective (Lab 11). [W#] marks where each seeded weakness was, and what replaced it.

terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = { source = "hashicorp/google", version = "~> 6.10" }
  }
}

provider "google" {
  project = var.project
  region  = var.region
}

variable "project" {
  type    = string
  default = "cougar-advising-prod"
}

variable "region" {
  type    = string
  default = "us-east1"
}

# ---------- Student data exports ----------
# [W1] no allUsers binding; public access prevention enforced; uniform access (no object ACLs)
resource "google_storage_bucket" "exports" {
  name                        = "cougar-advising-exports"
  location                    = "US"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }
}

# ---------- Deploy identity for the pipeline ----------
resource "google_service_account" "deploy" {
  account_id   = "cougar-advising-deploy"
  display_name = "Cougar Advising deploy"
}

# [W2] the pipeline may write exports to this one bucket, nothing else (was roles/owner on the project)
resource "google_storage_bucket_iam_member" "deploy_exports" {
  bucket = google_storage_bucket.exports.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.deploy.email}"
}

resource "google_iam_workload_identity_pool" "github" {
  workload_identity_pool_id = "github"
}

# [W3] trust only this repository's main branch: conditioned on the subject, not only the repository
resource "google_iam_workload_identity_pool_provider" "github" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }
  attribute_condition = "assertion.sub == 'repo:mejiaroo1/cps5981-lab11:ref:refs/heads/main'"
  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account_iam_member" "deploy_wif" {
  service_account_id = google_service_account.deploy.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/subject/repo:mejiaroo1/cps5981-lab11:ref:refs/heads/main"
}

# ---------- Application server ----------
resource "google_compute_network" "advising" {
  name                    = "cougar-advising"
  auto_create_subnetworks = false
}

resource "google_compute_firewall" "https" {
  name          = "allow-https"
  network       = google_compute_network.advising.name
  source_ranges = ["0.0.0.0/0"]
  allow {
    protocol = "tcp"
    ports    = ["443"]
  }
}

# [W4] SSH only through Identity-Aware Proxy (IAM-authorised, logged), never from the internet
resource "google_compute_firewall" "ssh_via_iap" {
  name          = "allow-ssh-from-iap"
  network       = google_compute_network.advising.name
  source_ranges = ["35.235.240.0/20"]
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_service_account" "app" {
  account_id   = "cougar-advising-app"
  display_name = "Cougar Advising application server"
}

resource "google_secret_manager_secret_iam_member" "app_db_password" {
  secret_id = "cougar-advising-db-password"
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.app.email}"
}

resource "google_compute_instance" "app" {
  name         = "cougar-advising-app"
  machine_type = "e2-small"
  zone         = "us-east1-b"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    network = google_compute_network.advising.name
    access_config {}
  }

  service_account {
    email  = google_service_account.app.email
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  metadata = {
    block-project-ssh-keys = true
  }

  # [W6] no secret in the template: the password is read from Secret Manager at boot
  metadata_startup_script = <<-EOT
    #!/bin/bash
    pass=$(gcloud secrets versions access latest --secret=cougar-advising-db-password)
    printf 'host=advising-db.internal\nuser=advising\npass=%s\n' "$pass" > /etc/advising/db.conf
    chmod 600 /etc/advising/db.conf
    systemctl restart advising
  EOT
}

# ---------- Audit trail ----------
# [W5] reads and writes of student data are logged, not only admin activity
resource "google_project_iam_audit_config" "audit" {
  project = var.project
  service = "storage.googleapis.com"
  audit_log_config {
    log_type = "ADMIN_READ"
  }
  audit_log_config {
    log_type = "DATA_READ"
  }
  audit_log_config {
    log_type = "DATA_WRITE"
  }
}
