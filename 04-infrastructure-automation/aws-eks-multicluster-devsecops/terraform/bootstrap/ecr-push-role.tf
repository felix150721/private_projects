# Create an IAM role for pushing container images to Amazon ECR
resource "aws_iam_role" "ecr-push-role" {

  name        = "github-ecr-push-${var.environment}"
  description = "Allows GitHub Actions to push container images to Amazon ECR"

  # Define GitHub OIDC trust policy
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
    Name    = "github-ecr-push-${var.environment}"
    Purpose = "Container Image Push"
  }
}


# Attach the ECR permission policy to the IAM role
resource "aws_iam_role_policy_attachment" "ecr-push-policy-attachment" {

  role       = aws_iam_role.ecr-push-role.name
  policy_arn = aws_iam_policy.ecr-push-policy.arn
}