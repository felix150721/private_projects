#############################################################
# Security Group for Instance
#############################################################

resource "aws_security_group" "session_manager_sg" {
  name        = "session-manager-sg-for-instance"
  description = "Security group for Session Manager access"
  vpc_id      = aws_vpc.ssm_vpc.id
  tags = {
    Name        = "Instance SGP"
    environment = "Private Access"
  }
}

# Egress rule for HTTPS traffic to VPC endpoints (Session Manager)
resource "aws_vpc_security_group_egress_rule" "session_manager_https_egress" {
  security_group_id = aws_security_group.session_manager_sg.id
  # The recommended practice is least privilege: restrict outbound traffic to only the necessary destination IPs or endpoint security group for SSM connectivity.
  referenced_security_group_id = aws_security_group.vpc_endpoint_sg.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  description                  = "HTTPS outbound for Session Manager to VPC endpoints"

  tags = {
    Name        = "ec2-session-manager-https-egress"
    environment = "Private Access"
  }
}

# Security group for VPC Endpoints
resource "aws_security_group" "vpc_endpoint_sg" {
  name        = "ssm-vpc-endpoint-sg"
  description = "Security group for VPC endpoints"
  vpc_id      = aws_vpc.ssm_vpc.id

  tags = {
    Name        = "ssm-vpc-endpoint-sg"
    environment = "SSM ACCESS SGP"
  }
}

# Ingress rule for HTTPS traffic from VPC
resource "aws_vpc_security_group_ingress_rule" "vpc_endpoint_https_ingress" {
  security_group_id = aws_security_group.vpc_endpoint_sg.id
  cidr_ipv4         = aws_vpc.ssm_vpc.cidr_block
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from VPC for Session Manager"

  tags = {
    Name        = "ssm-vpc-endpoint-https-ingress"
    environment = "SSM ACCESS SGP"
  }
}

#S3 security group for instance
resource "aws_security_group" "s3_sgp" {
  name        = "session-logs-s3-bucket-sgp"
  description = "Security group for Session Manager access"
  vpc_id      = aws_vpc.ssm_vpc.id

  
  # Egress for S3 via prefix list
  egress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    prefix_list_ids = [data.aws_prefix_list.s3.id]
    description     = "HTTPS outbound for S3 logging"
  }

  tags = {
    Name        = "session-logs-s3-bucket-sgp"
    environment = "Session Logs"
  }
}
