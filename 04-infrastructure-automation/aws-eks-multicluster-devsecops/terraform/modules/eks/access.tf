# access entry for admin to eks
resource "aws_eks_access_entry" "cluster-01-admin" {
  cluster_name  = aws_eks_cluster.cluster-01-eks.name
  principal_arn = var.admin_principal_arn
  type          = "STANDARD"
}

# association policy
resource "aws_eks_access_policy_association" "cluster-01-admin-policy" {
  cluster_name  = aws_eks_cluster.cluster-01-eks.name
  principal_arn = aws_eks_access_entry.cluster-01-admin.principal_arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}

# GitHub deployment access entry
resource "aws_eks_access_entry" "cluster-01-deploy" {
  cluster_name  = aws_eks_cluster.cluster-01-eks.name
  principal_arn = var.deploy_role_arn
  type          = "STANDARD"
}

# Github depolyment policy association
resource "aws_eks_access_policy_association" "cluster-01-deploy-policy" {
  cluster_name  = aws_eks_cluster.cluster-01-eks.name
  principal_arn = aws_eks_access_entry.cluster-01-deploy.principal_arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"

  access_scope {
    type = "namespace"

    namespaces = [
      "productpage",
      "details",
      "reviews"
    ]
  }
}

