#==========================================================
# KMS key Creation
#==========================================================

resource "aws_kms_key" "ssm_logs_key" {
  provider                = aws.hub_aws
  description             = "Custom created key"
  enable_key_rotation     = true
  rotation_period_in_days = 90

  # KMS Key Policy - Allow cross-account access
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.hub_caller.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow Spoke01 Account Root"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.spoke01_caller.account_id}:root"
        }
        Action = [
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey"
        ]
        Resource = "*"
      },
      {
        Sid    = "Allow S3 to use the key"
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = "*"
      },
      {
        Sid    = "Allow SSM Service to use the key"
        Effect = "Allow"
        Principal = {
          Service = "ssm.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:CreateGrant",
          "kms:DescribeKey"
        ]
        Resource = "*"
      },
      {
        Sid    = "Allow Spoke01 EC2 Role to use the key"
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_role.session_manager_role.arn
        }
        Action = [
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name        = "ssm-logs-kms-key"
    Environment = "Monitoring Dev"
  }
}

# KMS Key Alias
resource "aws_kms_alias" "ssm_logs_key_alias" {
  provider      = aws.hub_aws
  name          = "alias/ssm-logs-encryption"
  target_key_id = aws_kms_key.ssm_logs_key.key_id
}


