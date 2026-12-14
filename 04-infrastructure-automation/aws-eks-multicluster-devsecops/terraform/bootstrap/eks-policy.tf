
# ============================================================
# AMAZON EKS IAM POLICY FOR GITLAB TERRAFORM
# Project: AWS EKS E-Commerce DevSecOps
#
# This policy allows our GitLab Terraform IAM role to:
# 1. Create and manage the EKS cluster
# 2. Create and manage EKS worker node groups
# 3. Manage EKS administrator access entries
# 4. Read AWS networking information
# 5. Read and pass EKS service IAM roles
# 6. Create required EKS service-linked roles
# ============================================================

data "aws_iam_policy_document" "eks_management" {

  # Allow GitLab Terraform to create an EKS cluster.
  # CreateCluster requires Resource = "*".
  statement {
    sid    = "CreateDevelopmentEKSCluster"
    effect = "Allow"

    actions = [
      "eks:CreateCluster"
    ]

    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = ["us-east-1"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:RequestTag/Environment"
      values   = ["dev"]
    }
  }

  # Allow GitLab Terraform to manage our EKS cluster.
  statement {
    sid    = "ManageDevelopmentEKSCluster"
    effect = "Allow"

    actions = [
      "eks:DeleteCluster",
      "eks:DescribeCluster",
      "eks:UpdateClusterConfig",
      "eks:UpdateClusterVersion",
      "eks:CreateNodegroup",
      "eks:CreateAccessEntry",
      "eks:ListAccessEntries",
      "eks:ListNodegroups",
      "eks:ListUpdates",
      "eks:DescribeUpdate"
    ]

    resources = [
      "arn:aws:eks:us-east-1:122610519603:cluster/ecommerce-dev-eks"
    ]
  }

  # Allow GitLab Terraform to manage EKS worker node groups.
  statement {
    sid    = "ManageDevelopmentEKSNodeGroups"
    effect = "Allow"

    actions = [
      "eks:DeleteNodegroup",
      "eks:DescribeNodegroup",
      "eks:UpdateNodegroupConfig",
      "eks:UpdateNodegroupVersion",
      "eks:DescribeUpdate"
    ]

    resources = [
      "arn:aws:eks:us-east-1:122610519603:nodegroup/ecommerce-dev-eks/*/*"
    ]
  }

  # Allow GitLab Terraform to manage EKS access entries.
  statement {
    sid    = "ManageDevelopmentEKSAccessEntries"
    effect = "Allow"

    actions = [
      "eks:DeleteAccessEntry",
      "eks:DescribeAccessEntry",
      "eks:UpdateAccessEntry",
      "eks:AssociateAccessPolicy",
      "eks:DisassociateAccessPolicy",
      "eks:ListAssociatedAccessPolicies"
    ]

    resources = [
      "arn:aws:eks:us-east-1:122610519603:access-entry/ecommerce-dev-eks/*"
    ]
  }

  # Allow tagging and reading tags on EKS resources.
  statement {
    sid    = "ManageDevelopmentEKSTags"
    effect = "Allow"

    actions = [
      "eks:TagResource",
      "eks:UntagResource",
      "eks:ListTagsForResource"
    ]

    resources = [
      "arn:aws:eks:us-east-1:122610519603:cluster/ecommerce-dev-eks",
      "arn:aws:eks:us-east-1:122610519603:nodegroup/ecommerce-dev-eks/*/*",
      "arn:aws:eks:us-east-1:122610519603:access-entry/ecommerce-dev-eks/*",
      "arn:aws:eks:us-east-1:122610519603:addon/ecommerce-dev-eks/*/*"
    ]
  }

  # Allow GitLab Terraform to read AWS networking information.
  statement {
    sid    = "ReadNetworkAndEKS"
    effect = "Allow"

    actions = [
      "ec2:DescribeSubnets",
      "ec2:DescribeVpcs",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DescribeRouteTables",
      "ec2:DescribeAvailabilityZones",
      "eks:ListClusters",
      "eks:ListAccessPolicies"
    ]

    resources = ["*"]
  }

  # Allow GitLab Terraform to inspect the EKS service roles.
  # These permissions fix the node group creation errors.
  statement {
    sid    = "ReadEKSServiceRoles"
    effect = "Allow"

    actions = [
      "iam:GetRole",
      "iam:ListAttachedRolePolicies"
    ]

    resources = [
      "arn:aws:iam::122610519603:role/ecommerce-dev-eks-cluster-role",
      "arn:aws:iam::122610519603:role/ecommerce-dev-eks-node-role",
      "arn:aws:iam::122610519603:role/ecommerce-istio-admin-dev",
      "arn:aws:iam::122610519603:role/aws-service-role/eks-nodegroup.amazonaws.com/AWSServiceRoleForAmazonEKSNodegroup"
    ]
  }


  # Allow GitLab Terraform to pass IAM roles to AWS services.
  statement {
    sid    = "PassOnlyEKSServiceRoles"
    effect = "Allow"

    actions = [
      "iam:PassRole"
    ]

    resources = [
      aws_iam_role.eks_cluster.arn,
      aws_iam_role.eks_node.arn
    ]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"

      values = [
        "eks.amazonaws.com",
        "ec2.amazonaws.com"
      ]
    }
  }

  # Allow creation of EKS service-linked IAM roles.
  statement {
    sid    = "CreateEKSServiceLinkedRoles"
    effect = "Allow"

    actions = [
      "iam:CreateServiceLinkedRole"
    ]

    resources = [
      "arn:aws:iam::122610519603:role/aws-service-role/eks.amazonaws.com/*",
      "arn:aws:iam::122610519603:role/aws-service-role/eks-nodegroup.amazonaws.com/*"
    ]
  }

  # =====================================================
  # EKS Managed Add-ons: Create, Read, Update and Delete
  # =====================================================
  statement {
    sid    = "ManageEKSAddons"
    effect = "Allow"

    actions = [
      "eks:CreateAddon",
      "eks:DescribeAddon",
      "eks:UpdateAddon",
      "eks:DeleteAddon"
    ]

    resources = [
      "arn:aws:eks:us-east-1:122610519603:cluster/ecommerce-dev-eks",
      "arn:aws:eks:us-east-1:122610519603:addon/ecommerce-dev-eks/*/*"
    ]
  }

  # =====================================================
  # EKS Managed Add-ons: List
  # =====================================================
  statement {
    sid    = "ListEKSAddons"
    effect = "Allow"

    actions = [
      "eks:ListAddons"
    ]

    resources = [
      "arn:aws:eks:us-east-1:122610519603:cluster/ecommerce-dev-eks"
    ]
  }
}

# Create the IAM policy for GitLab Terraform.
resource "aws_iam_policy" "eks_management" {
  name   = "ecommerce-terraform-eks-dev"
  policy = data.aws_iam_policy_document.eks_management.json
}

# Attach the EKS policy to our GitLab Terraform IAM role.
resource "aws_iam_role_policy_attachment" "eks_management" {
  role       = aws_iam_role.gitlab_terraform.name
  policy_arn = aws_iam_policy.eks_management.arn
}
