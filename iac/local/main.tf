# Declared network posture of Cougar Advising, rendered to a file with the local provider.
# Rendering stands in for a real deployment: nothing is sent to a cloud.
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    local = { source = "hashicorp/local", version = "2.5.2" }
  }
}

locals {
  ingress = [
    { name = "allow-https", port = 443, protocol = "tcp", source = "0.0.0.0/0", purpose = "advising web application" },
    { name = "allow-db-from-app", port = 5432, protocol = "tcp", source = "10.20.1.0/24", purpose = "database from the app subnet only" },
  ]
}

resource "local_file" "declared" {
  filename = "${path.module}/../../rendered/declared-state.json"
  content  = jsonencode({ system = "cougar-advising", ingress = local.ingress })
}
