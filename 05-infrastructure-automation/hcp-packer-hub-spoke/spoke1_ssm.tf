#############################################################
# Spoke1 Security Group for Session Manager
#############################################################

resource "aws_security_group" "spoke1_session_manager_sg" {
  provider    = aws.spoke1
  name        = "spoke1-session-manager-sg"
  description = "Security group for Spoke1 Session Manager access"
  vpc_id      = aws_vpc.spoke1_vpc.id
  tags = {
    Name        = "spoke1-session-manager-sg"
    environment = "spoke1 ssm sgp"
  }
}

# Egress rule for HTTPS traffic to VPC endpoints (Session Manager)
resource "aws_vpc_security_group_egress_rule" "spoke1_session_manager_https_egress" {
  provider          = aws.spoke1
  security_group_id = aws_security_group.spoke1_session_manager_sg.id
  # The recommended practice is least privilege: restrict outbound traffic to only the necessary destination IPs or endpoint security group for SSM connectivity.
  referenced_security_group_id = aws_security_group.spoke1_vpc_endpoint_sg.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  description                  = "HTTPS outbound for Session Manager to VPC endpoints"

  tags = {
    Name        = "spoke1-session-manager-https-egress"
    environment = "spoke1 sgp"
  }
}

#############################################################
# VPC Endpoints for Session Manager
#############################################################

# VPC Endpoint for SSM
resource "aws_vpc_endpoint" "spoke1_ssm" {
  provider          = aws.spoke1
  vpc_id            = aws_vpc.spoke1_vpc.id
  service_name      = "com.amazonaws.${var.spoke1_region}.ssm" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.spoke1_private_subnet01.id
  ]
  security_group_ids  = [aws_security_group.spoke1_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke1-ssm-endpoint"
    environment = "spoke1-ssm"
  }
}

# VPC Endpoint for SSM Messages
resource "aws_vpc_endpoint" "spoke1_ssm_messages" {
  provider          = aws.spoke1
  vpc_id            = aws_vpc.spoke1_vpc.id
  service_name      = "com.amazonaws.${var.spoke1_region}.ssmmessages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.spoke1_private_subnet01.id
  ]
  security_group_ids  = [aws_security_group.spoke1_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke1-ssm-messages-endpoint"
    environment = "spoke1-ssm-message"
  }
}

# VPC Endpoint for EC2 Messages
resource "aws_vpc_endpoint" "spoke1_ec2_messages" {
  provider          = aws.spoke1
  vpc_id            = aws_vpc.spoke1_vpc.id
  service_name      = "com.amazonaws.${var.spoke1_region}.ec2messages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.spoke1_private_subnet01.id
  ]
  security_group_ids  = [aws_security_group.spoke1_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke1-ec2-messages-endpoint"
    environment = "spoke1-ec2-messages"
  }
}

# Security group for VPC Endpoints
resource "aws_security_group" "spoke1_vpc_endpoint_sg" {
  provider    = aws.spoke1
  name        = "spoke1-vpc-endpoint-sg"
  description = "Security group for Spoke1 VPC endpoints"
  vpc_id      = aws_vpc.spoke1_vpc.id

  tags = {
    Name        = "spoke1-vpc-endpoint-sg"
    environment = "spoke1-endpoint"
  }
}

# Ingress rule for HTTPS traffic from VPC
resource "aws_vpc_security_group_ingress_rule" "spoke1_vpc_endpoint_https_ingress" {
  provider          = aws.spoke1
  security_group_id = aws_security_group.spoke1_vpc_endpoint_sg.id
  cidr_ipv4         = var.spoke1_vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from VPC for Session Manager"

  tags = {
    Name        = "spoke1-vpc-endpoint-https-ingress"
    environment = "spoke1-egress"
  }
}

# Egress rule for all outbound traffic (VPC endpoints need this for AWS service communication)
resource "aws_vpc_security_group_egress_rule" "spoke1_vpc_endpoint_all_egress" {
  provider          = aws.spoke1
  security_group_id = aws_security_group.spoke1_vpc_endpoint_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "All outbound traffic for VPC endpoint functionality"

  tags = {
    Name        = "spoke1-vpc-endpoint-all-egress"
    environment = "spoke1-sgp"
  }
}
