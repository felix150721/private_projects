# Launch Template for Node Group
resource "aws_launch_template" "eks_node_group" {
  name = "${var.cluster_name}-${var.node_group_name}"

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      iops        = 3000
      throughput  = 125
      volume_size = var.node_volume_size
      volume_type = "gp3"
    }
  }

  metadata_options {
    http_put_response_hop_limit = 2
    http_tokens                 = "required"
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name                              = "${var.cluster_name}-${var.node_group_name}-Node"
      "alpha.eksctl.io/nodegroup-name"  = var.node_group_name
      "alpha.eksctl.io/nodegroup-type"  = "managed"
    }
  }

  tag_specifications {
    resource_type = "volume"
    tags = {
      Name                              = "${var.cluster_name}-${var.node_group_name}-Node"
      "alpha.eksctl.io/nodegroup-name"  = var.node_group_name
      "alpha.eksctl.io/nodegroup-type"  = "managed"
    }
  }

  tag_specifications {
    resource_type = "network-interface"
    tags = {
      Name                              = "${var.cluster_name}-${var.node_group_name}-Node"
      "alpha.eksctl.io/nodegroup-name"  = var.node_group_name
      "alpha.eksctl.io/nodegroup-type"  = "managed"
    }
  }
}

# EKS Node Group
resource "aws_eks_node_group" "main_controller" {
  cluster_name    = aws_eks_cluster.team_7_cluster.name
  node_group_name = var.node_group_name
  node_role_arn   = aws_iam_role.node_instance_role.arn
  subnet_ids      = aws_subnet.private[*].id

  scaling_config {
    desired_size = var.node_desired_size
    max_size     = var.node_max_size
    min_size     = var.node_min_size
  }

  update_config {
    max_unavailable = 1
  }

  ami_type       = var.node_ami_type
  instance_types = var.node_instance_types
  capacity_type  = "ON_DEMAND"

  launch_template {
    id      = aws_launch_template.eks_node_group.id
    version = "$Latest"
  }

  # Fixed: removed invalid label prefix "kubernetes.io/"
  labels = {
    "alpha.eksctl.io/cluster-name"   = var.cluster_name
    "alpha.eksctl.io/nodegroup-name" = var.node_group_name
    # "custom.role/internal-elb" = "true"   # optional custom version if needed
  }

  depends_on = [
    aws_iam_role_policy_attachment.node_amazon_eks_worker_node_policy,
    aws_iam_role_policy_attachment.node_amazon_eks_cni_policy,
    aws_iam_role_policy_attachment.node_amazon_ec2_container_registry_pull_only,
    aws_iam_role_policy_attachment.node_amazon_ssm_managed_instance_core,
  ]

  tags = {
    "alpha.eksctl.io/nodegroup-name" = var.node_group_name
    "alpha.eksctl.io/nodegroup-type" = "managed"
  }
}
