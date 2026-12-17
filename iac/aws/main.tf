# Cougar Advising on AWS. Scanned and reviewed only; never applied.
# Remediated by control objective (Lab 11). [W#] marks where each seeded weakness was, and what replaced it.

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

variable "vpc_cidr" {
  type    = string
  default = "10.20.0.0/16"
}

# ---------- Student data exports ----------
resource "aws_s3_bucket" "exports" {
  bucket = "cougar-advising-exports"
}

# [W1] no public ACL: ownership enforced (ACLs disabled) and every form of public access blocked
resource "aws_s3_bucket_ownership_controls" "exports" {
  bucket = aws_s3_bucket.exports.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "exports" {
  bucket                  = aws_s3_bucket.exports.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "exports" {
  bucket = aws_s3_bucket.exports.id
  versioning_configuration {
    status = "Enabled"
  }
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
# [W3] trust only this repository's main branch, with the audience pinned
resource "aws_iam_role" "deploy" {
  name = "cougar-advising-deploy"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = "arn:aws:iam::${var.account_id}:oidc-provider/token.actions.githubusercontent.com" }
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:mejiaroo1/cps5981-lab11:ref:refs/heads/main"
        }
      }
    }]
  })
}

# [W2] the pipeline may publish exports, and nothing else
resource "aws_iam_role_policy" "deploy" {
  name = "deploy-exports-only"
  role = aws_iam_role.deploy.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject", "s3:GetObject"]
      Resource = "${aws_s3_bucket.exports.arn}/*"
    }]
  })
}

# ---------- Application server ----------
resource "aws_security_group" "app" {
  name        = "cougar-advising-app"
  description = "Advising application server"

  ingress {
    description = "HTTPS from anywhere: the advising web application"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # [W4] no SSH ingress at all: administration is through SSM Session Manager (IAM-authorised, logged)

  egress {
    description = "HTTPS out: package mirrors and AWS APIs"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "PostgreSQL to the database inside the VPC"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }
}

# Instance identity: reads its own database secret, nothing more
resource "aws_iam_role" "app" {
  name = "cougar-advising-app"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { Service = "ec2.amazonaws.com" } }]
  })
}

resource "aws_iam_role_policy" "app" {
  name = "read-db-secret"
  role = aws_iam_role.app.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["ssm:GetParameter"]
      Resource = "arn:aws:ssm:${var.region}:${var.account_id}:parameter/cougar-advising/db-password"
    }]
  })
}

# [W4] the administrative path that replaced SSH: Session Manager needs the agent to register and open
# channels (found by review: with port 22 gone and only ssm:GetParameter, there was no way in at all)
resource "aws_iam_role_policy_attachment" "app_session_manager" {
  role       = aws_iam_role.app.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "app" {
  name = "cougar-advising-app"
  role = aws_iam_role.app.name
}

resource "aws_instance" "app" {
  ami                    = "ami-0abcdef1234567890"
  instance_type          = "t3.small"
  vpc_security_group_ids = [aws_security_group.app.id]
  iam_instance_profile   = aws_iam_instance_profile.app.name
  ebs_optimized          = true
  monitoring             = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  # [W6] no secret in the template: the password is a SecureString in SSM Parameter Store,
  #      read at boot by the instance role
  user_data = <<-EOT
    #!/bin/bash
    pass=$(aws ssm get-parameter --with-decryption --name /cougar-advising/db-password --query Parameter.Value --output text)
    printf 'host=advising-db.internal\nuser=advising\npass=%s\n' "$pass" > /etc/advising/db.conf
    chmod 600 /etc/advising/db.conf
    systemctl restart advising
  EOT
}

# ---------- Audit trail ----------
resource "aws_s3_bucket" "audit" {
  bucket = "cougar-advising-audit"
}

resource "aws_s3_bucket_public_access_block" "audit" {
  bucket                  = aws_s3_bucket.audit.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "audit" {
  bucket = aws_s3_bucket.audit.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "audit" {
  bucket = aws_s3_bucket.audit.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# CloudTrail can write only its own prefix, and only for this trail (found by review: Checkov passed the
# trail without this policy, but AWS refuses to create a trail whose bucket does not grant delivery)
resource "aws_s3_bucket_policy" "audit" {
  bucket = aws_s3_bucket.audit.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "CloudTrailAclCheck"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = aws_s3_bucket.audit.arn
        Condition = { StringEquals = { "aws:SourceArn" = "arn:aws:cloudtrail:${var.region}:${var.account_id}:trail/cougar-advising-audit" } }
      },
      {
        Sid       = "CloudTrailWrite"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.audit.arn}/AWSLogs/${var.account_id}/*"
        Condition = { StringEquals = {
          "s3:x-amz-acl"  = "bucket-owner-full-control"
          "aws:SourceArn" = "arn:aws:cloudtrail:${var.region}:${var.account_id}:trail/cougar-advising-audit"
        } }
      }
    ]
  })
}

# [W5] the trail records, in every region, into its own bucket (not the exports bucket),
#      with tamper-evident log files and object-level events for student exports
resource "aws_cloudtrail" "audit" {
  name                       = "cougar-advising-audit"
  s3_bucket_name             = aws_s3_bucket.audit.id
  enable_logging             = true
  is_multi_region_trail      = true
  enable_log_file_validation = true
  depends_on                 = [aws_s3_bucket_policy.audit]

  event_selector {
    read_write_type           = "All"
    include_management_events = true
    data_resource {
      type   = "AWS::S3::Object"
      values = ["${aws_s3_bucket.exports.arn}/"]
    }
  }
}
