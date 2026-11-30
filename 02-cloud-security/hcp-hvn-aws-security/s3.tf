resource "aws_s3_bucket" "zinmoe_ssm_session_logs_001" {
  provider      = aws.hub_aws
  bucket        = "zinmoe-ssm-sessions-logs-001"
  force_destroy = true
  tags = {
    Name        = "zinmoe-ssm-sessions-logs-001"
    environment = "Monitoring Dev"
  }
}

# Cross-Account S3 Bucket Policy - Allow Ec2 to access HUB bucket
resource "aws_s3_bucket_policy" "cross_account_access" {
  provider = aws.hub_aws
  bucket   = aws_s3_bucket.zinmoe_ssm_session_logs_001.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CrossAccountReadWrite"
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_role.session_manager_role.arn
        }
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:ListBucket",
          "s3:GetEncryptionConfiguration"
        ]
        Resource = [
          "${aws_s3_bucket.zinmoe_ssm_session_logs_001.arn}",
          "${aws_s3_bucket.zinmoe_ssm_session_logs_001.arn}/*"
        ]
      },
      {
        Sid    = "SSMSessionManagerLogging"
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_role.session_manager_role.arn
        }
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl"
        ]
        Resource = "${aws_s3_bucket.zinmoe_ssm_session_logs_001.arn}/ssm-logs/*"
      },
    ]
  })
}

# S3 Public Access Block
resource "aws_s3_bucket_public_access_block" "ssm_logs_public_access" {
  provider = aws.hub_aws
  bucket   = aws_s3_bucket.zinmoe_ssm_session_logs_001.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_ssm_document" "session_manager_prefs" {
  provider      = aws.spoke01_aws
  name          = "SSM-SessionManagerRunShell"
  document_type = "Session"

  content = jsonencode({
    schemaVersion = "1.0"
    description   = "Session Manager Preferences with S3 Logging"
    sessionType   = "Standard_Stream"
    inputs = {
      s3BucketName                = aws_s3_bucket.zinmoe_ssm_session_logs_001.bucket
      s3KeyPrefix                 = "ssm-logs/"
      s3EncryptionEnabled         = true
      kmsKeyId                    = aws_kms_key.ssm_logs_key.arn #encrypt ssm session with key
      cloudWatchLogGroupName      = "/aws/ec2/my-log-viewer"
      cloudWatchEncryptionEnabled = false
      cloudWatchStreamingEnabled  = true
      idleSessionTimeout          = "20"
      maxSessionDuration          = "60"
      runAsEnabled                = false
      runAsDefaultUser            = ""
    }
  })
  lifecycle {
    prevent_destroy = false
  }
}


# S3 Bucket Server-Side Encryption with AWS-managed KMS Key
resource "aws_s3_bucket_server_side_encryption_configuration" "ssm_logs_encryption" {
  provider      = aws.hub_aws
  bucket        = aws_s3_bucket.zinmoe_ssm_session_logs_001.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.ssm_logs_key.arn
    }
    bucket_key_enabled = true  # Reduces KMS costs by using bucket-level keys
  }
}

# S3 Bucket Ownership Controls
resource "aws_s3_bucket_ownership_controls" "ssm_logs_ownership" {
  provider = aws.hub_aws
  bucket   = aws_s3_bucket.zinmoe_ssm_session_logs_001.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}



#terraform import aws_ssm_document.session_manager_prefs SSM-SessionManagerRunShell
