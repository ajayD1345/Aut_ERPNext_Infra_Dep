# ==========================================
# 🪣 AWS S3 Bucket Module (Demo/Test Setup)
# ==========================================
# This module creates an S3 bucket with optional versioning, encryption, and logging.
#
# 👉 To make it production-ready:
# - Set `prevent_destroy` to true (protects the bucket from deletion)
# - Set `versioning_status` to "Enabled"
# - Use a different bucket for logging (set `log_target_bucket`)
# ==========================================

resource "aws_s3_bucket" "central" {
  bucket = var.bucket_name

  tags = {
    Name        = var.bucket_name
    Environment = var.environment
  }

  lifecycle {
    prevent_destroy = var.prevent_destroy
  }
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.central.id
  versioning_configuration {
    status = var.versioning_status
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
  bucket = aws_s3_bucket.central.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = var.encryption_algorithm
    }
  }
}

resource "aws_s3_bucket_logging" "logging" {
  count         = var.enable_logging ? 1 : 0
  bucket        = aws_s3_bucket.central.id
  target_bucket = var.log_target_bucket
  target_prefix = var.log_target_prefix
}

locals {
  prefixes = var.prefixes
}
