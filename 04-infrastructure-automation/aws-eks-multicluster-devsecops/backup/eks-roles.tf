
# ----------------------------------------
# 1. EKS Cluster IAM Role
# ----------------------------------------

data "aws_iam_policy_document" "eks_cluster_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_cluster" {
  name = "ecommerce-dev-eks-cluster-role"

  assume_role_policy = (
    data.aws_iam_policy_document.eks_cluster_trust.json
  )
}

resource "aws_iam_role_policy_attachment" "eks_cluster" {
  role = aws_iam_role.eks_cluster.name

  policy_arn = (
    "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  )
}

# ----------------------------------------
# 2. EKS Worker Node IAM Role
# ----------------------------------------

data "aws_iam_policy_document" "eks_node_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_node" {
  name = "ecommerce-dev-eks-node-role"

  assume_role_policy = (
    data.aws_iam_policy_document.eks_node_trust.json
  )
}

resource "aws_iam_role_policy_attachment" "node_worker" {
  role = aws_iam_role.eks_node.name

  policy_arn = (
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  )
}

resource "aws_iam_role_policy_attachment" "node_ecr" {
  role = aws_iam_role.eks_node.name

  policy_arn = (
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
  )
}


# Allow the Amazon VPC CNI plugin to manage pod networking.
# This is a temporary development configuration.
# In production, we will use a dedicated CNI IAM role.
resource "aws_iam_role_policy_attachment" "eks_node_cni" {
  role = aws_iam_role.eks_node.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}
