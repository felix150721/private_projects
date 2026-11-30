#############################################################
# Security Group for Session Manager
#############################################################

resource "aws_security_group" "session_manager_sg" {
  name        = "${var.frontend_prefix}-session-manager-sg"
  description = "Security group for Session Manager access"
  vpc_id      = aws_vpc.frontend.id
  tags = {
    Name        = "${var.frontend_prefix}-session-manager-sg"
    environment = var.frontend_environment
  }
}

# Egress rule for HTTPS traffic to VPC endpoints (Session Manager)
resource "aws_vpc_security_group_egress_rule" "session_manager_https_egress" {
  security_group_id            = aws_security_group.session_manager_sg.id
  # The recommended practice is least privilege: restrict outbound traffic to only the necessary destination IPs or endpoint security group for SSM connectivity.
  referenced_security_group_id = aws_security_group.vpc_endpoint_sg.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  description                  = "HTTPS outbound for Session Manager to VPC endpoints"

  tags = {
    Name        = "${var.frontend_prefix}-session-manager-https-egress"
    environment = var.frontend_environment
  }
}

#############################################################
# VPC Endpoints for Session Manager
#############################################################

# VPC Endpoint for SSM
resource "aws_vpc_endpoint" "ssm" {
  vpc_id            = aws_vpc.frontend.id
  service_name      = "com.amazonaws.${var.region}.ssm" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.frontend_private_subnet01.id,
    aws_subnet.frontend_private_subnet02.id,
    aws_subnet.frontend_private_subnet03.id
  ]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "${var.frontend_prefix}-ssm-endpoint"
    environment = var.frontend_environment
  }
}

# VPC Endpoint for SSM Messages
resource "aws_vpc_endpoint" "ssm_messages" {
  vpc_id            = aws_vpc.frontend.id
  service_name      = "com.amazonaws.${var.region}.ssmmessages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.frontend_private_subnet01.id,
    aws_subnet.frontend_private_subnet02.id,
    aws_subnet.frontend_private_subnet03.id
  ]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "${var.frontend_prefix}-ssm-messages-endpoint"
    environment = var.frontend_environment
  }
}

# VPC Endpoint for EC2 Messages
resource "aws_vpc_endpoint" "ec2_messages" {
  vpc_id            = aws_vpc.frontend.id
  service_name      = "com.amazonaws.${var.region}.ec2messages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.frontend_private_subnet01.id,
    aws_subnet.frontend_private_subnet02.id,
    aws_subnet.frontend_private_subnet03.id
  ]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "${var.frontend_prefix}-ec2-messages-endpoint"
    environment = var.frontend_environment
  }
}

# Security group for VPC Endpoints
resource "aws_security_group" "vpc_endpoint_sg" {
  name        = "${var.frontend_prefix}-vpc-endpoint-sg"
  description = "Security group for VPC endpoints"
  vpc_id      = aws_vpc.frontend.id

  tags = {
    Name        = "${var.frontend_prefix}-vpc-endpoint-sg"
    environment = var.frontend_environment
  }
}

# Ingress rule for HTTPS traffic from VPC
resource "aws_vpc_security_group_ingress_rule" "vpc_endpoint_https_ingress" {
  security_group_id = aws_security_group.vpc_endpoint_sg.id
  cidr_ipv4         = var.frontend_vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from VPC for Session Manager"

  tags = {
    Name        = "${var.frontend_prefix}-vpc-endpoint-https-ingress"
    environment = var.frontend_environment
  }
}

# Egress rule for all outbound traffic (VPC endpoints need this for AWS service communication)
resource "aws_vpc_security_group_egress_rule" "vpc_endpoint_all_egress" {
  security_group_id = aws_security_group.vpc_endpoint_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "All outbound traffic for VPC endpoint functionality"

  tags = {
    Name        = "${var.frontend_prefix}-vpc-endpoint-all-egress"
    environment = var.frontend_environment
  }
}

