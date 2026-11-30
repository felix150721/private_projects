# EKS Cluster
resource "aws_eks_cluster" "team_7_cluster" {
  name     = "team-7"
  role_arn = aws_iam_role.cluster_role.arn
  version  = "1.33"

  vpc_config {
    endpoint_private_access = false
    endpoint_public_access  = true
    security_group_ids      = [aws_security_group.eks_cluster_sg.id]
    subnet_ids              = concat(aws_subnet.public[*].id, aws_subnet.private[*].id)
  }

  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }

  bootstrap_self_managed_addons = true   #need to explore this more

  kubernetes_network_config {
    ip_family = "ipv4"
  }

  tags = {
    Name = "${var.stack_name}/ControlPlane"
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy,
    aws_iam_role_policy_attachment.eks_vpc_resource_controller
  ]
}