# Create an IAM role for infrastructure provisioning
resource "aws_iam_role" "runner-role" {

  name        = "github-runner-${var.environment}"
  description = "Allows GitHub Actions to provision AWS infrastructure using runner"

  # Define which GitHub repository can assume this role
  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "GitHubActionsOIDCTrust"
        Effect = "Allow"

        Principal = {
          Federated = aws_iam_openid_connect_provider.github-oidc.arn
        }

        Action = "sts:AssumeRoleWithWebIdentity"

        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"

            "token.actions.githubusercontent.com:sub" = "repo:${var.github_owner}@${var.github_owner_id}/${var.github_repository}@${var.github_repository_id}:ref:refs/heads/${var.github_branch}"
          }
        }
      }
    ]
  })

  max_session_duration = 3600

  tags = {
    Name    = "github-runner-${var.environment}"
    Purpose = "Infrastructure Provisioning"
  }
}

# Attach the provisioning policy to the runner IAM role
resource "aws_iam_role_policy_attachment" "runner-policy-attachment" {

  role       = aws_iam_role.runner-role.name
  policy_arn = aws_iam_policy.runner-policy.arn
}