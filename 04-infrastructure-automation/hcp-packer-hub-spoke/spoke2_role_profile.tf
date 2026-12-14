#############################################################
# Spoke2 IAM Role for Session Manager
#############################################################

# IAM Role for EC2 instances to access Session Manager
resource "aws_iam_role" "spoke2_session_manager_role" {
  provider = aws.spoke2
  name     = "spoke2-session-manager-role"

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
    Name        = "spoke2-session-manager-role"
    environment = "spoke2-role"
  }
}

# Attach AWS managed policy for Session Manager
resource "aws_iam_role_policy_attachment" "spoke2_session_manager_policy" {
  provider   = aws.spoke2
  role       = aws_iam_role.spoke2_session_manager_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance profile for EC2 instances
resource "aws_iam_instance_profile" "spoke2_session_manager_profile" {
  provider = aws.spoke2
  name     = "spoke2-session-manager-profile"
  role     = aws_iam_role.spoke2_session_manager_role.name

  tags = {
    Name        = "spoke2-session-manager-profile"
    environment = "spoke2-role"
  }
}

# Inline policy to allow the instance role to write SSM session logs to the central S3 bucket
resource "aws_iam_role_policy" "spoke2_ssm_write_logs_to_s3" {
  provider = aws.spoke2
  name     = "spoke2-ssm-write-logs-to-s3"
  role     = aws_iam_role.spoke2_session_manager_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:ListBucket"
        ],
        Resource = [
          "${aws_s3_bucket.phz-ssm_session_logs.arn}",
          "${aws_s3_bucket.phz-ssm_session_logs.arn}/*"
        ]
      }
    ]
  })
}

