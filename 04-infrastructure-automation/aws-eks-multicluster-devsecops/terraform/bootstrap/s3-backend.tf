# Create a globally unique S3 bucket for Terraform state
resource "aws_s3_bucket" "tfstate-bucket" {
  bucket = "${var.project_name}-tfstate-${var.aws_account_id}-${var.aws_region}"

  force_destroy = false

  tags = {
    Name    = "${var.project_name}-tfstate"
    Purpose = "Terraform Remote State"
  }
}


# Enable versioning to recover previous state files
resource "aws_s3_bucket_versioning" "tfstate-versioning" {
  bucket = aws_s3_bucket.tfstate-bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}


# Enable server-side encryption using AES-256
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate-bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


# Block all public access to the state bucket
resource "aws_s3_bucket_public_access_block" "tfstate-access" {
  bucket = aws_s3_bucket.tfstate-bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# Disable ACLs and enforce bucket ownership
resource "aws_s3_bucket_ownership_controls" "tfstate-ownership" {
  bucket = aws_s3_bucket.tfstate-bucket.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}


# Deny requests that do not use HTTPS
resource "aws_s3_bucket_policy" "tfstate-policy" {
  bucket = aws_s3_bucket.tfstate-bucket.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"

        Resource = [
          aws_s3_bucket.tfstate-bucket.arn,
          "${aws_s3_bucket.tfstate-bucket.arn}/*"
        ]

        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}