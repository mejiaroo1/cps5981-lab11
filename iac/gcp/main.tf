# Cougar Advising on Google Cloud. Scanned and reviewed only; never applied.
# STARTER: seeded weaknesses are marked [W#] (see README).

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
resource "google_storage_bucket" "exports" {
  name     = "cougar-advising-exports"
  location = "US"
}

# [W1] exports readable by anyone on the internet
resource "google_storage_bucket_iam_member" "exports_public" {
  bucket = google_storage_bucket.exports.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

# ---------- Deploy identity for the pipeline ----------
resource "google_service_account" "deploy" {
  account_id   = "cougar-advising-deploy"
  display_name = "Cougar Advising deploy"
}

# [W2] the deploy identity is project owner
resource "google_project_iam_member" "deploy_owner" {
  project = var.project
  role    = "roles/owner"
  member  = "serviceAccount:${google_service_account.deploy.email}"
}

resource "google_iam_workload_identity_pool" "github" {
  workload_identity_pool_id = "github"
}

# [W3] GitHub OIDC trust with no condition on repository or subject
resource "google_iam_workload_identity_pool_provider" "github" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }
  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account_iam_member" "deploy_wif" {
  service_account_id = google_service_account.deploy.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/*"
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

# [W4] administrative access open to the internet
resource "google_compute_firewall" "ssh" {
  name          = "allow-ssh"
  network       = google_compute_network.advising.name
  source_ranges = ["0.0.0.0/0"]
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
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

  # [W6] database password in plain text in the start-up script
  metadata_startup_script = <<-EOT
    #!/bin/bash
    cat > /etc/advising/db.conf <<CONF
    host=advising-db.internal
    user=advising
    pass=Cougar-Advising-2026
    CONF
    systemctl restart advising
  EOT
}

# ---------- Audit trail ----------
# [W5] admin activity only: reads and writes of student data are not logged
resource "google_project_iam_audit_config" "audit" {
  project = var.project
  service = "storage.googleapis.com"
  audit_log_config {
    log_type = "ADMIN_READ"
  }
}
