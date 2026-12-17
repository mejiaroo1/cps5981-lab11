# Cougar Advising on AWS. Scanned and reviewed only; never applied.
# STARTER: seeded weaknesses are marked [W#] (see README).

terraform {
  required_version = ">= 1.9.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.80" }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "account_id" {
  type    = string
  default = "111122223333"
}

# ---------- Student data exports ----------
resource "aws_s3_bucket" "exports" {
  bucket = "cougar-advising-exports"
}

# [W1] exports readable by anyone; no public access block
resource "aws_s3_bucket_acl" "exports" {
  bucket = aws_s3_bucket.exports.id
  acl    = "public-read"
}

resource "aws_s3_bucket_server_side_encryption_configuration" "exports" {
  bucket = aws_s3_bucket.exports.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# ---------- Deploy identity for the pipeline ----------
# [W3] GitHub OIDC trust with an audience condition but no repository condition:
#      any repository on GitHub can assume this role.
resource "aws_iam_role" "deploy" {
  name = "cougar-advising-deploy"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = "arn:aws:iam::${var.account_id}:oidc-provider/token.actions.githubusercontent.com" }
      Condition = {
        StringEquals = { "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com" }
      }
    }]
  })
}

# [W2] the deploy identity is effectively account owner
resource "aws_iam_role_policy" "deploy" {
  name = "deploy-everything"
  role = aws_iam_role.deploy.id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "*", Resource = "*" }]
  })
}

# ---------- Application server ----------
resource "aws_security_group" "app" {
  name        = "cougar-advising-app"
  description = "Advising application server"

  ingress {
    description = "HTTPS from anywhere"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # [W4] administrative access open to the internet
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app" {
  ami                    = "ami-0abcdef1234567890"
  instance_type          = "t3.small"
  vpc_security_group_ids = [aws_security_group.app.id]

  # [W6] database password in plain text in the start-up script
  user_data = <<-EOT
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
# [W5] the trail exists but records nothing
resource "aws_cloudtrail" "audit" {
  name           = "cougar-advising-audit"
  s3_bucket_name = aws_s3_bucket.exports.id
  enable_logging = false
}
