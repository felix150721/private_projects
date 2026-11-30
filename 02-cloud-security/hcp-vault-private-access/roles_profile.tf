#############################################################
# IAM Role for Session Manager
#############################################################

# IAM Role for EC2 instances to access Session Manager
resource "aws_iam_role" "session_manager_role" {
  name = "session-manager-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "session-manager-role"
    environment = "private access"
  }
}

# Attach AWS managed policy for Session Manager
resource "aws_iam_role_policy_attachment" "session_manager_policy_01" {
  role       = aws_iam_role.session_manager_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Custom IAM policy for S3 Session Manager logs - Least Privilege
resource "aws_iam_role_policy" "ssm_s3_logs_policy" {
  name = "ssm-s3-logs-least-privilege"
  role = aws_iam_role.session_manager_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "SSMSessionManagerS3Write"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl"
        ]
        Resource = "${aws_s3_bucket.zinmoe-ssm_session_logs.arn}/ssm-logs/*"
      },
      {
        Sid    = "SSMSessionManagerS3BucketAccess"
        Effect = "Allow"
        Action = [
          "s3:GetEncryptionConfiguration"
        ]
        Resource = aws_s3_bucket.zinmoe-ssm_session_logs.arn
      },
      {
        Sid    = "SSMSessionManagerKMSAccess"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = data.aws_kms_key.s3_default.arn
      }
    ]
  })
}

# Instance profile for EC2 instances
resource "aws_iam_instance_profile" "session_manager_profile" {
  name = "session-manager-profile"
  role = aws_iam_role.session_manager_role.name

  tags = {
    Name        = "session-manager-profile"
    environment = "Vault Access EC2"
  }
}

