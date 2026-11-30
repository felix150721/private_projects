#############################################################
# IAM Role for Session Manager
#############################################################

# IAM Role for EC2 instances to access Session Manager
resource "aws_iam_role" "session_manager_role" {
  provider = aws.spoke01_aws
  name     = "session-manager-role"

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
  provider   = aws.spoke01_aws
  role       = aws_iam_role.session_manager_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Cross-Account S3 Access Policy for Spoke 01 EC2 instance
resource "aws_iam_role_policy" "cross_account_s3_access" {
  provider = aws.spoke01_aws
  name     = "cross-account-s3-access"
  role     = aws_iam_role.session_manager_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CrossAccountS3Access"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:ListBucket"
        ]
        Resource = [
          "${aws_s3_bucket.zinmoe_ssm_session_logs_001.arn}",
          "${aws_s3_bucket.zinmoe_ssm_session_logs_001.arn}/*"
        ]
      },
      {
        Sid    = "SSMSessionLogging"
        Effect = "Allow"
        Action = [
          "s3:GetEncryptionConfiguration"
        ]
        Resource = "${aws_s3_bucket.zinmoe_ssm_session_logs_001.arn}"
      }
    ]
  })
}

# Instance profile for EC2 instances
resource "aws_iam_instance_profile" "session_manager_profile" {
  provider = aws.spoke01_aws
  name     = "session-manager-profile"
  role     = aws_iam_role.session_manager_role.name

  tags = {
    Name        = "session-manager-profile"
    environment = "Vault Access EC2"
  }
}