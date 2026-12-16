resource "aws_eks_addon" "cluster-01-addons" {
  for_each = toset([
    "vpc-cni",    # Pod Networking and IP Address Management
    "kube-proxy", # Kubernetes Service Networking
    "coredns"     # Kubernetes DNS and Service Discovery
  ])

  cluster_name = aws_eks_cluster.cluster-01-eks.name
  addon_name   = each.value

  resolve_conflicts_on_create = "OVERWRITE" # to overwrite conflict add-ons with aws default-settings
  resolve_conflicts_on_update = "PRESERVE"  # to maintain custom setting while updating add-ons

  depends_on = [
    aws_eks_node_group.cluster-01-nodegroup
  ]
}