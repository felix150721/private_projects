#############################################################
# Spoke2 Security Group for Session Manager
#############################################################

resource "aws_security_group" "spoke2_session_manager_sg" {
  provider    = aws.spoke2
  name        = "spoke2-session-manager-sg"
  description = "Security group for Spoke1 Session Manager access"
  vpc_id      = aws_vpc.spoke2_vpc.id
  tags = {
    Name        = "spoke2-session-manager-sg"
    environment = "spoke2 ssm sgp"
  }
}

# Egress rule for HTTPS traffic to VPC endpoints (Session Manager)
resource "aws_vpc_security_group_egress_rule" "spoke2_session_manager_https_egress" {
  provider          = aws.spoke2
  security_group_id = aws_security_group.spoke2_session_manager_sg.id
  # The recommended practice is least privilege: restrict outbound traffic to only the necessary destination IPs or endpoint security group for SSM connectivity.
  referenced_security_group_id = aws_security_group.spoke2_vpc_endpoint_sg.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  description                  = "HTTPS outbound for Session Manager to VPC endpoints"

  tags = {
    Name        = "spoke2-session-manager-https-egress"
    environment = "spoke2 sgp"
  }
}

#############################################################
# VPC Endpoints for Session Manager
#############################################################

# VPC Endpoint for SSM
resource "aws_vpc_endpoint" "spoke2_ssm" {
  provider          = aws.spoke2
  vpc_id            = aws_vpc.spoke2_vpc.id
  service_name      = "com.amazonaws.${var.spoke2_region}.ssm" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.spoke2_private_subnet01.id
  ]
  security_group_ids  = [aws_security_group.spoke2_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke2-ssm-endpoint"
    environment = "spoke2-ssm"
  }
}

# VPC Endpoint for SSM Messages
resource "aws_vpc_endpoint" "spoke2_ssm_messages" {
  provider          = aws.spoke2
  vpc_id            = aws_vpc.spoke2_vpc.id
  service_name      = "com.amazonaws.${var.spoke2_region}.ssmmessages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.spoke2_private_subnet01.id
  ]
  security_group_ids  = [aws_security_group.spoke2_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke2-ssm-messages-endpoint"
    environment = "spoke2-ssm-message"
  }
}

# VPC Endpoint for EC2 Messages
resource "aws_vpc_endpoint" "spoke2_ec2_messages" {
  provider          = aws.spoke2
  vpc_id            = aws_vpc.spoke2_vpc.id
  service_name      = "com.amazonaws.${var.spoke2_region}.ec2messages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.spoke2_private_subnet01.id
  ]
  security_group_ids  = [aws_security_group.spoke2_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke2-ec2-messages-endpoint"
    environment = "spoke2-ec2-messages"
  }
}

# Security group for VPC Endpoints
resource "aws_security_group" "spoke2_vpc_endpoint_sg" {
  provider    = aws.spoke2
  name        = "spoke2-vpc-endpoint-sg"
  description = "Security group for Spoke1 VPC endpoints"
  vpc_id      = aws_vpc.spoke2_vpc.id

  tags = {
    Name        = "spoke2-vpc-endpoint-sg"
    environment = "spoke2-endpoint"
  }
}

# Ingress rule for HTTPS traffic from VPC
resource "aws_vpc_security_group_ingress_rule" "spoke2_vpc_endpoint_https_ingress" {
  provider          = aws.spoke2
  security_group_id = aws_security_group.spoke2_vpc_endpoint_sg.id
  cidr_ipv4         = var.spoke2_vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from VPC for Session Manager"

  tags = {
    Name        = "spoke2-vpc-endpoint-https-ingress"
    environment = "spoke2-egress"
  }
}

# Egress rule for all outbound traffic (VPC endpoints need this for AWS service communication)
resource "aws_vpc_security_group_egress_rule" "spoke2_vpc_endpoint_all_egress" {
  provider          = aws.spoke2
  security_group_id = aws_security_group.spoke2_vpc_endpoint_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "All outbound traffic for VPC endpoint functionality"

  tags = {
    Name        = "spoke2-vpc-endpoint-all-egress"
    environment = "spoke2-sgp"
  }
}
