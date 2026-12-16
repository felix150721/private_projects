output "cluster_name" {
  value = aws_eks_cluster.cluster-01-eks.name
}

output "cluster_arn" {
  value = aws_eks_cluster.cluster-01-eks.arn
}

output "cluster_endpoint" {
  value = aws_eks_cluster.cluster-01-eks.endpoint
}

output "cluster_version" {
  value = aws_eks_cluster.cluster-01-eks.version
}

output "node_group_name" {
  value = aws_eks_node_group.cluster-01-nodegroup.node_group_name
}

output "addon_names" {
  value = [
    for addon in aws_eks_addon.cluster-01-addons :
    addon.addon_name
  ]
}