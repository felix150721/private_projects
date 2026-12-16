output "cluster_role_arn" {
  value = aws_iam_role.cluster-01-eks-role.arn

  depends_on = [
    aws_iam_role_policy_attachment.cluster-01-eks-policy
  ]
}

output "node_role_arn" {
  value = aws_iam_role.cluster-01-node-role.arn

  depends_on = [
    aws_iam_role_policy_attachment.cluster-01-node-policy
  ]
}