# ==========================================
# STEP 6: Security Group Rules
# ==========================================
# This creates security group rules for ALB to EKS communication
#
# What it does:
# - Allows ALB to access EKS nodes on NodePort 30000
# - Required for ALB health checks and traffic routing
# - Ensures ALB can forward traffic to your pods
#
# Prerequisites:
# - STEP 1 complete (Route53 zone)
# - STEP 2 complete (ACM certificate validated)
# - STEP 3 complete (ALB and security groups created)
# - STEP 4 complete (Listeners configured)
# - STEP 5 complete (DNS record created)
#
# After applying this:
# - ALB can communicate with EKS nodes
# - Health checks will pass (targets become healthy)
# - Application will be accessible via HTTPS
# - SETUP COMPLETE! 🎉
# ==========================================

# Security Group Rule - Allow ALB to access EKS nodes on NodePort (Custom SG)
resource "aws_security_group_rule" "alb_to_nodes" {
  type                     = "ingress"
  description              = "Allow ALB to access NodePort 30000"
  from_port                = 30000
  to_port                  = 30000
  protocol                 = "tcp"
  security_group_id        = aws_security_group.cluster_shared_node_sg.id
  source_security_group_id = aws_security_group.alb_sg.id
}

# Security Group Rule - Allow ALB to access EKS nodes on NodePort (EKS-managed SG)
resource "aws_security_group_rule" "alb_to_eks_managed_nodes" {
  type                     = "ingress"
  description              = "Allow ALB to access NodePort 30000 on EKS-managed security group"
  from_port                = 30000
  to_port                  = 30000
  protocol                 = "tcp"
  security_group_id        = aws_eks_cluster.team_7_cluster.vpc_config[0].cluster_security_group_id
  source_security_group_id = aws_security_group.alb_sg.id
}
