resource "aws_s3_bucket" "phz-ssm_session_logs" {
  provider      = aws.log_center
  bucket        = "phz-ssm-sessions-logs"
  force_destroy = true
  tags = {
    Name        = "zinmoe-ssm-sessions-logs"
    environment = "Monitoring Dev"
  }
}

#S3 bucket versioning
resource "aws_s3_bucket_versioning" "log_s3_versioning" {
    provider = aws.log_center
  bucket = aws_s3_bucket.phz-ssm_session_logs.bucket
    versioning_configuration {
      status = "Enabled" #Enabled or Disabled
    }
  
}

# S3 Public Access Block
resource "aws_s3_bucket_public_access_block" "ssm_logs_public_access" {
  provider = aws.log_center
  bucket = aws_s3_bucket.phz-ssm_session_logs.bucket

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

#############################################################
# IAM Role for SSM to write Session Manager logs to S3
#############################################################

# Role assumed by the SSM service (ssm.amazonaws.com)
resource "aws_iam_role" "ssm_session_logs_role" {
  provider = aws.log_center
  name     = "ssm-session-logs-writer"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ssm.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
  tags = {
    Name        = "ssm-session-logs-writer"
    environment = "log-center"
  }
}

# Inline policy granting least-privileged S3 permissions for writing session logs
resource "aws_iam_role_policy" "ssm_session_logs_policy" {
  provider = aws.log_center
  name     = "ssmSessionLogsToS3"
  role     = aws_iam_role.ssm_session_logs_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid = "AllowS3PutForSessionLogs",
        Effect = "Allow",
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:ListBucket"
        ],
        Resource = [
          aws_s3_bucket.phz-ssm_session_logs.arn,
          "${aws_s3_bucket.phz-ssm_session_logs.arn}/*"
        ]
      }
    ]
  })
}

#############################################################
# S3 Bucket Policy to allow the SSM role to PutObject
#############################################################

resource "aws_s3_bucket_policy" "ssm_session_logs_bucket_policy" {
  provider = aws.log_center
  bucket   = aws_s3_bucket.phz-ssm_session_logs.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid = "AllowSSMToPutSessionLogs",
        Effect = "Allow",
        Principal = {
          AWS = [
            aws_iam_role.ssm_session_logs_role.arn,
            # allow the spoke instance roles (cross-account) to PutObject
            "arn:aws:iam::${data.aws_caller_identity.spoke1_account_id.account_id}:role/spoke1-session-manager-role",
            "arn:aws:iam::${data.aws_caller_identity.spoke2_account_id.account_id}:role/spoke2-session-manager-role"
          ]
        },
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl"
        ],
        Resource = "${aws_s3_bucket.phz-ssm_session_logs.arn}/*",
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.log_account_id.account_id
          }
        }
      }
    ]
  })
}
