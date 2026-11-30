# Create WC Log Group
resource "aws_cloudwatch_log_group" "log_viewer" {
  provider          = aws.spoke01_aws
  name              = "/aws/ec2/my-log-viewer"
  retention_in_days = 7
  
  tags = {
    Environment = "production"
    Application = "vault"
  }
}

# # Attach AWS managed policy for Session Manager
# resource "aws_iam_role_policy_attachment" "session_manager_policy" {
#   role       = aws_iam_role.session_manager_role.name
#   policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
# }

resource "aws_iam_role_policy" "session_manager_cloudwatch_policy" {
  provider          = aws.spoke01_aws
  name = "vault-ssm-cloudwatch-policy"
  role = aws_iam_role.session_manager_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid = "CloudWatchLogsAccess",
        Effect = "Allow",
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ],
        Resource = "*"
      }
    ]
  })
}

