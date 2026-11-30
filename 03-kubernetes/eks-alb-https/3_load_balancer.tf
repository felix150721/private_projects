# ==========================================
# STEP 3: Application Load Balancer
# ==========================================
# This creates an Application Load Balancer with HTTPS
#
# What it does:
# - Creates security group for ALB
# - Creates Application Load Balancer
# - Creates target group pointing to EKS nodes
# - Attaches your EKS worker nodes to target group
# - Configures health checks
#
# Prerequisites:
# - STEP 1 complete (Route53 zone)
# - STEP 2 complete (SSL certificate)
# - EKS cluster running with nodes
#
# After applying this:
# - ALB will be created with a DNS name
# - Ready for STEP 4 (Listeners)
# ==========================================

# Security Group for ALB
resource "aws_security_group" "alb_sg" {
  name_prefix = "${var.stack_name}-alb"
  description = "Security group for Application Load Balancer"
  vpc_id      = aws_vpc.eks_vpc.id

  # Allow HTTP from internet
  ingress {
    description = "HTTP from Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTPS from internet
  ingress {
    description = "HTTPS from Internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic
  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.stack_name}-alb-sg"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Application Load Balancer
resource "aws_lb" "bookinfo_alb" {
  name               = "${var.stack_name}-bookinfo-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = aws_subnet.public[*].id

  enable_deletion_protection       = false
  enable_http2                     = true
  enable_cross_zone_load_balancing = true

  tags = {
    Name        = "${var.stack_name}-bookinfo-alb"
    Environment = "Production"
    Application = "Bookinfo"
    ManagedBy   = "Terraform"
  }
}

# Target Group for Productpage Service
resource "aws_lb_target_group" "bookinfo_target_group" {
  name     = "${var.stack_name}-bookinfo-tg"
  port     = 30000 # NodePort - will be created by Kubernetes service
  protocol = "HTTP"
  vpc_id   = aws_vpc.eks_vpc.id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 15
    path                = "/productpage"
    protocol            = "HTTP"
    matcher             = "200"
  }

  deregistration_delay = 30

  tags = {
    Name        = "${var.stack_name}-bookinfo-tg"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Get EKS node instances
data "aws_instances" "eks_nodes" {
  filter {
    name   = "tag:kubernetes.io/cluster/${var.cluster_name}"
    values = ["owned"]
  }

  filter {
    name   = "instance-state-name"
    values = ["running"]
  }
}

# Attach EKS nodes to target group
resource "aws_lb_target_group_attachment" "bookinfo_attachments" {
  count = length(data.aws_instances.eks_nodes.ids)

  target_group_arn = aws_lb_target_group.bookinfo_target_group.arn
  target_id        = data.aws_instances.eks_nodes.ids[count.index]
  port             = 30000 # NodePort - must match Kubernetes service
}