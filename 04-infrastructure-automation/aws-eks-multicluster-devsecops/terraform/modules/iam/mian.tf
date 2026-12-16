# for eks-cluster control plane
resource "aws_iam_role" "cluster-01-eks-role" {
  name = "${var.cluster_name}-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "eks.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })
}

# policy attachment 
resource "aws_iam_role_policy_attachment" "cluster-01-eks-policy" {
  role       = aws_iam_role.cluster-01-eks-role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

###########

# for eks worker nodes
resource "aws_iam_role" "cluster-01-node-role" {
  name = "${var.cluster_name}-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "ec2.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })
}

# policy attachment
resource "aws_iam_role_policy_attachment" "cluster-01-node-policy" {
  for_each = toset([
    "AmazonEKSWorkerNodePolicy",
    "AmazonEC2ContainerRegistryPullOnly",
    "AmazonEKS_CNI_Policy"
  ])

  role       = aws_iam_role.cluster-01-node-role.name
  policy_arn = "arn:aws:iam::aws:policy/${each.value}"
}