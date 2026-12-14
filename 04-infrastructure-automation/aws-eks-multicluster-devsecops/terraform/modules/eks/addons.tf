
# ============================================================
# Amazon EKS Managed Add-ons
# Cluster: ecommerce-dev-eks
#
# Migration order:
# 1. CoreDNS
# 2. kube-proxy
# 3. VPC CNI
#
# Enable each add-on separately after verification.
# ============================================================

# ------------------------------------------------------------
# 1. CoreDNS
# Provides DNS resolution for Kubernetes services and pods.
# ------------------------------------------------------------
resource "aws_eks_addon" "coredns" {
  count = var.enable_coredns_addon ? 1 : 0

  cluster_name  = aws_eks_cluster.main.name
  addon_name    = "coredns"
  addon_version = "v1.14.7-eksbuild.28"

  resolve_conflicts_on_create = "NONE" #When Terraform creates the managed EKS add-on, EKS does not overwrite conflicting settings in existing Kubernetes resources.
  resolve_conflicts_on_update = "PRESERVE" #During an add-on update, EKS keeps existing customized configuration values when they conflict with EKS defaults.

  preserve = true

  tags = var.tags
}

# ------------------------------------------------------------
# 2. kube-proxy
# Supports Kubernetes Service network routing on nodes.
# ------------------------------------------------------------
resource "aws_eks_addon" "kube_proxy" {
  count = var.enable_kube_proxy_addon ? 1 : 0

  cluster_name  = aws_eks_cluster.main.name
  addon_name    = "kube-proxy"
  addon_version = "v1.36.0-eksbuild.60"

  resolve_conflicts_on_create = "NONE"
  resolve_conflicts_on_update = "PRESERVE"

  preserve = true

  tags = var.tags
}

# ------------------------------------------------------------
# 3. Amazon VPC CNI
# Manages VPC networking for Kubernetes pods.
#
# Keep the existing node-role CNI permissions until we
# migrate to a dedicated CNI IAM identity.
# ------------------------------------------------------------
resource "aws_eks_addon" "vpc_cni" {
  count = var.enable_vpc_cni_addon ? 1 : 0

  cluster_name  = aws_eks_cluster.main.name
  addon_name    = "vpc-cni"
  addon_version = "v1.22.4-eksbuild.10"

  resolve_conflicts_on_create = "NONE"
  resolve_conflicts_on_update = "PRESERVE"

  preserve = true

  tags = var.tags
}
