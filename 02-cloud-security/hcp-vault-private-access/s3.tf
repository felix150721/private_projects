resource "aws_s3_bucket" "zinmoe-ssm_session_logs" {
  bucket        = "zinmoe-ssm-sessions-logs"
  force_destroy = true
  tags = {
    Name        = "zinmoe-ssm-sessions-logs"
    environment = "Monitoring Dev"
  }
}

# S3 Bucket Server-Side Encryption with AWS-managed KMS Key
resource "aws_s3_bucket_server_side_encryption_configuration" "ssm_logs_encryption" {
  bucket = aws_s3_bucket.zinmoe-ssm_session_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = data.aws_kms_key.s3_default.arn
    }
    bucket_key_enabled = true  # Reduces KMS costs by using bucket-level keys
  }
}

# #S3 itself needs to allow EC2 to access its resource
# # S3 Bucket Policy - Least Privilege for Session Manager Logs
# resource "aws_s3_bucket_policy" "ssm_logs_policy" {
#   bucket = aws_s3_bucket.zinmoe-ssm_session_logs.id

#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Sid    = "SSMSessionManagerWrite"
#         Effect = "Allow"
#         Principal = {
#           AWS = aws_iam_role.session_manager_role.arn
#         }
#         Action = [
#           "s3:PutObject",
#           "s3:PutObjectAcl"
#         ]
#         Resource = "${aws_s3_bucket.zinmoe-ssm_session_logs.arn}/ssm-logs/*"
#       },
#       {
#         Sid    = "SSMSessionManagerGetBucket"
#         Effect = "Allow"
#         Principal = {
#           AWS = aws_iam_role.session_manager_role.arn
#         }
#         Action = "s3:GetEncryptionConfiguration"
#         Resource = aws_s3_bucket.zinmoe-ssm_session_logs.arn
#       }
#     ]
#   })
# }

# # S3 Bucket Ownership Controls
# resource "aws_s3_bucket_ownership_controls" "ssm_logs_ownership" {
#   bucket = aws_s3_bucket.zinmoe-ssm_session_logs.id

#   rule {
#     object_ownership = "BucketOwnerPreferred"
#   }
# }

# S3 Public Access Block
resource "aws_s3_bucket_public_access_block" "ssm_logs_public_access" {
  bucket = aws_s3_bucket.zinmoe-ssm_session_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_ssm_document" "session_manager_prefs" {
  name          = "SSM-SessionManagerRunShell"
  document_type = "Session"

  content = jsonencode({
    schemaVersion = "1.0"
    description   = "Session Manager Preferences"
    sessionType   = "Standard_Stream"
    inputs = {
      s3BucketName       = aws_s3_bucket.zinmoe-ssm_session_logs.bucket
      s3KeyPrefix        = "ssm-logs"
      idleSessionTimeout = "20"
      maxSessionDuration = "60"
    }
  })
  lifecycle {
    prevent_destroy = false
  }
}


#terraform import aws_ssm_document.session_manager_prefs SSM-SessionManagerRunShell
