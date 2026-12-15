# Define permissions for EKS application deployment
resource "aws_iam_policy" "eks-deploy-policy" {

  name        = "github-eks-deploy-policy-${var.environment}"
  description = "Allows GitHub Actions to retrieve EKS cluster information"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [

      # Allow access to the target EKS cluster information
      {
        Sid    = "EKSDescribeCluster"
        Effect = "Allow"

        Action = [
          "eks:DescribeCluster"
        ]

        Resource = "arn:${data.aws_partition.current.partition}:eks:${var.aws_region}:${var.aws_account_id}:cluster/${var.eks_cluster_name}"
      }
    ]
  })

  tags = {
    Name    = "github-eks-deploy-policy-${var.environment}"
    Purpose = "Kubernetes Application Deployment Permissions"
  }
}