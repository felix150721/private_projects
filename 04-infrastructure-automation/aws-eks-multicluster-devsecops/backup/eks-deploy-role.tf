
# GitLab OIDC trust for EKS deployment
data "aws_iam_policy_document" "gitlab_eks_deploy_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"
      identifiers = [
        "arn:aws:iam::122610519603:oidc-provider/gitlab.com"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "gitlab.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "gitlab.com:sub"
      values = [
        "project_path:zinmoe-tech/aws-eks-ecommerce-devsecops:ref_type:branch:ref:main"
      ]
    }
  }
}

# Dedicated deployment role
resource "aws_iam_role" "gitlab_eks_deploy" {
  name = "gitlab-ecommerce-eks-deploy-dev"

  assume_role_policy = data.aws_iam_policy_document.gitlab_eks_deploy_trust.json
}

# Permission to discover the EKS API endpoint
resource "aws_iam_role_policy" "gitlab_eks_describe" {
  name = "ecommerce-eks-deploy-describe-dev"
  role = aws_iam_role.gitlab_eks_deploy.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["eks:DescribeCluster"]
      Resource = "arn:aws:eks:us-east-1:122610519603:cluster/ecommerce-dev-eks"
    }]
  })
}

# Read-only ECR access so the deploy job can check which image tags exist
resource "aws_iam_role_policy" "gitlab_eks_deploy_ecr_read" {
  name = "ecommerce-eks-deploy-ecr-read-dev"
  role = aws_iam_role.gitlab_eks_deploy.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["ecr:DescribeImages"]
      Resource = [
        "arn:aws:ecr:us-east-1:122610519603:repository/ecommerce-dev/product-service",
        "arn:aws:ecr:us-east-1:122610519603:repository/ecommerce-dev/cart-service",
        "arn:aws:ecr:us-east-1:122610519603:repository/ecommerce-dev/user-service",
        "arn:aws:ecr:us-east-1:122610519603:repository/ecommerce-dev/order-service",
        "arn:aws:ecr:us-east-1:122610519603:repository/ecommerce-dev/frontend",
        "arn:aws:ecr:us-east-1:122610519603:repository/ecommerce-dev/payment-service"
      ]
    }]
  })
}

# Register GitLab role with EKS
resource "aws_eks_access_entry" "gitlab_eks_deploy" {
  cluster_name  = "ecommerce-dev-eks"
  principal_arn = aws_iam_role.gitlab_eks_deploy.arn
  type          = "STANDARD"
}

# Grant namespace-scoped Kubernetes access
resource "aws_eks_access_policy_association" "gitlab_eks_deploy" {
  cluster_name  = "ecommerce-dev-eks"
  principal_arn = aws_eks_access_entry.gitlab_eks_deploy.principal_arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"

  access_scope {
    type       = "namespace"
    namespaces = ["ecommerce-product", "ecommerce-cart", "ecommerce-user", "ecommerce-order", "ecommerce-payment", "ecommerce-frontend"]
  }
}
