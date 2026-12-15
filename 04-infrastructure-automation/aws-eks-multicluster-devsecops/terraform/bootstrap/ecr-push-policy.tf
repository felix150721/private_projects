# Define permissions for pushing container images to Amazon ECR
resource "aws_iam_policy" "ecr-push-policy" {

  name        = "github-ecr-push-policy-${var.environment}"
  description = "Allows GitHub Actions to authenticate and push images to approved ECR repositories"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [

      # Allow authentication to Amazon ECR
      {
        Sid    = "ECRAuthentication"
        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      },

      # Allow image push to approved ECR repositories
      {
        Sid    = "ECRImagePush"
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage",
          "ecr:BatchGetImage",
          "ecr:DescribeImages"
        ]
        # Look up to terraform.tfvars
        Resource = [
          for repository in var.ecr_repositories :
          "arn:${data.aws_partition.current.partition}:ecr:${var.aws_region}:${var.aws_account_id}:repository/${var.ecr_prefix}/${repository}"
        ]
      }
    ]
  })

  tags = {
    Name    = "github-ecr-push-policy-${var.environment}"
    Purpose = "Container Image Push Permissions"
  }
}