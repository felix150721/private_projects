#------------------------------------------------------------------------------
# KMS IAM Policy for Spoke01 EC2 Role
#------------------------------------------------------------------------------

# IAM Policy for EC2 instances to use KMS key for S3 encryption
resource "aws_iam_role_policy" "kms_s3_access" {
  provider = aws.spoke01_aws
  name     = "kms-s3-encryption-access"
  role     = aws_iam_role.session_manager_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowKMSForS3Encryption"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:DescribeKey"
        ]
        Resource = aws_kms_key.ssm_logs_key.arn
      }
    ]
  })
}
