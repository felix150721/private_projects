#############################################################
# Security Group for Session Manager
#############################################################

resource "aws_security_group" "session_manager_sg" {
  name        = "session-manager-sg"
  description = "Security group for Session Manager access"
  vpc_id      = aws_vpc.peering-vpc.id
  tags = {
    Name = "session-manager-sg"
  }
}

# Egress rule for HTTPS traffic to VPC endpoints (Session Manager)
resource "aws_vpc_security_group_ingress_rule" "session_manager_https_egress" {
  security_group_id = aws_security_group.session_manager_sg.id
  # The recommended practice is least privilege: restrict outbound traffic to only the necessary destination IPs or endpoint security group for SSM connectivity.
  referenced_security_group_id = aws_security_group.vpc_endpoint_sg.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  description                  = "HTTPS outbound for Session Manager to VPC endpoints"

  tags = {
    Name = "session-manager-https-egress"
  }
}

#############################################################
# VPC Endpoints for Session Manager
#############################################################

# VPC Endpoint for SSM
resource "aws_vpc_endpoint" "ssm" {
  vpc_id            = aws_vpc.peering-vpc.id
  service_name      = "com.amazonaws.${var.region}.ssm"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.private-subnet.id
    # aws_subnet.frontend_private_subnet02.id,
    # aws_subnet.frontend_private_subnet03.id
  ]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name = "ssm-endpoint"
  }
}

# VPC Endpoint for SSM Messages
resource "aws_vpc_endpoint" "ssm_messages" {
  vpc_id            = aws_vpc.peering-vpc.id
  service_name      = "com.amazonaws.${var.region}.ssmmessages"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.private-subnet.id
    # aws_subnet.frontend_private_subnet02.id,
    # aws_subnet.frontend_private_subnet03.id
  ]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name = "ssm-messages-endpoint"
  }
}

# VPC Endpoint for EC2 Messages
resource "aws_vpc_endpoint" "ec2_messages" {
  vpc_id            = aws_vpc.peering-vpc.id
  service_name      = "com.amazonaws.${var.region}.ec2messages"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.private-subnet.id
    # aws_subnet.frontend_private_subnet02.id,
    # aws_subnet.frontend_private_subnet03.id
  ]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name = "ec2-messages-endpoint"
  }
}

# Security group for VPC Endpoints
resource "aws_security_group" "vpc_endpoint_sg" {
  name        = "vpc-endpoint-sg"
  description = "Security group for VPC endpoints"
  vpc_id      = aws_vpc.peering-vpc.id

  tags = {
    Name = "vpc-endpoint-sg"
  }
}

# Ingress rule for HTTPS traffic from VPC
resource "aws_vpc_security_group_ingress_rule" "vpc_endpoint_https_ingress" {
  security_group_id = aws_security_group.vpc_endpoint_sg.id
  cidr_ipv4         = var.peering-cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from VPC for Session Manager"

  tags = {
    Name = "vpc-endpoint-https-ingress"
  }
}

# # Egress rule for all outbound traffic (VPC endpoints need this for AWS service communication)
# resource "aws_vpc_security_group_egress_rule" "vpc_endpoint_all_egress" {
#   security_group_id = aws_security_group.vpc_endpoint_sg.id
#   cidr_ipv4         = "0.0.0.0/0"
#   ip_protocol       = "-1"
#   description       = "All outbound traffic for VPC endpoint functionality"

#   tags = {
#     Name        = "${var.frontend_prefix}-vpc-endpoint-all-egress"
#     environment = var.frontend_environment
#   }
# }
