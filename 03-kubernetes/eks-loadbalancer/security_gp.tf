# Security Group - Control Plane
resource "aws_security_group" "eks_cluster_sg" {
  name        = "${var.stack_name}-ControlPlaneSecurityGroup"
  description = "Communication between the control plane and worker nodegroups"
  vpc_id      = aws_vpc.eks_vpc.id 

  tags = {
    Name = "${var.stack_name}/ControlPlaneSecurityGroup"
  }
}

# Security Group Rules
resource "aws_security_group_rule" "cluster_all_egress" {
  type                     = "egress"
  description              = "Allow nodes to communicate with each other (all ports)"
  cidr_blocks              = ["0.0.0.0/0"]
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.eks_cluster_sg.id
}

# Security Group - Cluster Shared Node
resource "aws_security_group" "cluster_shared_node_sg" {
  name        = "${var.stack_name}-ClusterSharedNodeSecurityGroup"
  description = "Communication between all nodes in the cluster"
  vpc_id      = aws_vpc.eks_vpc.id

  tags = {
    Name = "${var.stack_name}/ClusterSharedNodeSecurityGroup"
  }
}

# Security Group Rules
resource "aws_security_group_rule" "ingress_inter_node_group_sg" {
  type                     = "ingress"
  description              = "Allow nodes to communicate with each other (all ports)"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  security_group_id        = aws_security_group.cluster_shared_node_sg.id
  # source_security_group_id = aws_security_group.cluster_shared_node_sg.id
  self                     = true
}

resource "aws_security_group_rule" "ingress_default_cluster_to_node_sg" {
  type                     = "ingress"
  description              = "Allow managed and unmanaged nodes to communicate with each other (all ports)"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  security_group_id        = aws_security_group.cluster_shared_node_sg.id
  source_security_group_id = aws_security_group.eks_cluster_sg.id
}

resource "aws_security_group_rule" "node_group_all_egress" {
  type                     = "egress"
  description              = "Allow nodes to communicate with each other (all ports)"
  cidr_blocks              = ["0.0.0.0/0"]
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.cluster_shared_node_sg.id
}