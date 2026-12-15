# Create an IAM role for Kubernetes application deployment
resource "aws_iam_role" "eks-deploy-role" {

  name        = "github-eks-deploy-${var.environment}"
  description = "Allows GitHub Actions to deploy applications to Amazon EKS"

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
    Name    = "github-eks-deploy-${var.environment}"
    Purpose = "Kubernetes Application Deployment"
  }
}


# Attach the EKS deployment policy to the IAM role
resource "aws_iam_role_policy_attachment" "eks-deploy-policy-attachment" {

  role       = aws_iam_role.eks-deploy-role.name
  policy_arn = aws_iam_policy.eks-deploy-policy.arn
}