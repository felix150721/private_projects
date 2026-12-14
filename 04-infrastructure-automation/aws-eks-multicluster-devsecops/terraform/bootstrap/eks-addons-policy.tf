
# ============================================================
# GitLab Terraform - Amazon EKS Add-on IAM Permissions
# Region: us-east-1
# Cluster: ecommerce-dev-eks
# ============================================================

data "aws_caller_identity" "eks_addons" {}

data "aws_region" "eks_addons" {}

locals {
  eks_addons_cluster_arn = format(
    "arn:aws:eks:%s:%s:cluster/ecommerce-dev-eks",
    data.aws_region.eks_addons.region,
    data.aws_caller_identity.eks_addons.account_id
  )

  eks_addons_resource_arn = format(
    "arn:aws:eks:%s:%s:addon/ecommerce-dev-eks/*/*",
    data.aws_region.eks_addons.region,
    data.aws_caller_identity.eks_addons.account_id
  )
}

data "aws_iam_policy_document" "eks_addons" {

  # Create EKS-managed add-ons
  statement {
    sid    = "CreateEKSAddons"
    effect = "Allow"

    actions = [
      "eks:CreateAddon"
    ]

    resources = [
      local.eks_addons_cluster_arn
    ]
  }

  # Read, update, and delete EKS-managed add-ons
  statement {
    sid    = "ManageEKSAddons"
    effect = "Allow"

    actions = [
      "eks:DescribeAddon",
      "eks:UpdateAddon",
      "eks:DeleteAddon"
    ]

    resources = [
      local.eks_addons_resource_arn
    ]
  }

  # List add-ons for our EKS cluster
  statement {
    sid    = "ListEKSAddons"
    effect = "Allow"

    actions = [
      "eks:ListAddons"
    ]

    resources = [
      local.eks_addons_cluster_arn
    ]
  }

  # Read the status of asynchronous EKS updates
  statement {
    sid    = "ReadEKSAddonUpdates"
    effect = "Allow"

    actions = [
      "eks:DescribeUpdate"
    ]

    resources = [
      local.eks_addons_cluster_arn,
      local.eks_addons_resource_arn
    ]
  }

  # Tag, untag, and read add-on tags
  statement {
    sid    = "ManageEKSAddonTags"
    effect = "Allow"

    actions = [
      "eks:TagResource",
      "eks:UntagResource",
      "eks:ListTagsForResource"
    ]

    resources = [
      local.eks_addons_resource_arn
    ]
  }
}

# Create a customer-managed IAM policy
resource "aws_iam_policy" "eks_addons" {
  name        = "ecommerce-terraform-eks-addons-dev"
  description = "Manage EKS add-ons for the ecommerce development cluster"

  policy = data.aws_iam_policy_document.eks_addons.json

  tags = {
    Project     = "ecommerce-devsecops"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

# Attach the policy to our existing GitLab Terraform role
resource "aws_iam_role_policy_attachment" "eks_addons" {
  role       = aws_iam_role.gitlab_terraform.name
  policy_arn = aws_iam_policy.eks_addons.arn
}
