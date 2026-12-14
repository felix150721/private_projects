#############################################################
# Security Group for Instance
#############################################################

resource "aws_security_group" "spoke01_session_manager_sg" {
  provider    = aws.spoke01_aws
  name        = "session-manager-sg-for-spoke01_instance"
  description = "Spoke01 Security group for Session Manager access"
  vpc_id      = aws_vpc.spoke01-vpc.id
  tags = {
    Name        = "SGP for private instance"
    environment = "Spoke01 private access"
  }
}

# Egress rule for HTTPS traffic to VPC endpoints (Session Manager)
resource "aws_vpc_security_group_egress_rule" "spoke01_session_manager_https_egress" {
  provider          = aws.spoke01_aws
  security_group_id = aws_security_group.spoke01_session_manager_sg.id
  # The recommended practice is least privilege: restrict outbound traffic to only the necessary destination IPs or endpoint security group for SSM connectivity.
  referenced_security_group_id = aws_security_group.spoke01_vpc_endpoint_sg.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  description                  = "HTTPS outbound for Session Manager to VPC endpoints"

  tags = {
    Name        = "spoke01_ec2-session-manager-https-egress"
    environment = "Private Access"
  }
}

# Security group for VPC Endpoints
resource "aws_security_group" "spoke01_vpc_endpoint_sg" {
  provider    = aws.spoke01_aws
  name        = "spoke01_ssm-vpc-endpoint-sg"
  description = "Spoke01 Security group for VPC endpoints"
  vpc_id      = aws_vpc.spoke01-vpc.id

  tags = {
    Name        = "spoke01_ssm-vpc-endpoint-sg"
    environment = "vpc_endpoint env"
  }
}

# Ingress rule for HTTPS traffic from spoke01 vpc to smm
resource "aws_vpc_security_group_ingress_rule" "spoker01_vpc_endpoint_https_ingress" {
  provider          = aws.spoke01_aws
  security_group_id = aws_security_group.spoke01_vpc_endpoint_sg.id
  cidr_ipv4         = aws_vpc.spoke01-vpc.cidr_block
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from VPC for Session Manager"

  tags = {
    Name        = "ssm-vpc-endpoint-https-ingress"
    environment = "ssm_access_env"
  }
}

# Egress rule for outbound traffic to hcp_vault access
resource "aws_vpc_security_group_egress_rule" "spoke01_hvn_peering_vault_sg" {
  provider    = aws.spoke01_aws
  security_group_id = aws_security_group.spoke01_session_manager_sg.id
  cidr_ipv4         = "172.25.16.0/20"
  from_port         = 8200
  to_port           = 8200
  ip_protocol       = "tcp"
  description       = "Allow outbound to Vault cluster"

  tags = {
    Name        = "https_over_vpc_peering"
    environment = "vault-cluster-access-https"
  }
}

# Egress rule for all internet access
resource "aws_vpc_security_group_egress_rule" "spoke01_all_internet_egress" {
  provider          = aws.spoke01_aws
  security_group_id = aws_security_group.spoke01_session_manager_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Allow all outbound traffic to internet"

  tags = {
    Name        = "spoke01-all-internet-egress"
    environment = "Internet Access"
  }
}

# # Egress rule for HTTPS traffic to S3 Gateway Endpoint (for session logs)
# resource "aws_vpc_security_group_egress_rule" "session_manager_s3_egress" {
#   provider          = aws.spoke01_aws
#   security_group_id = aws_security_group.session_manager_sg.id
#   prefix_list_id    = data.aws_prefix_list.hub_s3.id
#   from_port         = 443
#   to_port           = 443
#   ip_protocol       = "tcp"
#   description       = "HTTPS outbound for S3 access via Gateway Endpoint"

#   tags = {
#     Name        = "ec2-s3-https-egress"
#     environment = "S3 Access"
#   }
# }


resource "aws_security_group" "spoke02_session_manager_sg" {
  provider    = aws.spoke02_aws
  name        = "spoke02 session-manager-sg-for-instance"
  description = "spoke02 Security group for Session Manager access"
  vpc_id      = aws_vpc.spoke02-vpc.id
  tags = {
    Name        = "spoke02 SGP for private instance"
    environment = "spoke02 private access"
  }
}

# Egress rule for HTTPS traffic to VPC endpoints (Session Manager)
resource "aws_vpc_security_group_egress_rule" "spoke02_session_manager_https_egress" {
  provider          = aws.spoke02_aws
  security_group_id = aws_security_group.spoke02_session_manager_sg.id
  # The recommended practice is least privilege: restrict outbound traffic to only the necessary destination IPs or endpoint security group for SSM connectivity.
  referenced_security_group_id = aws_security_group.spoke02_vpc_endpoint_sg.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  description                  = "HTTPS outbound for Session Manager to VPC endpoints"

  tags = {
    Name        = "spoke02 ec2-session-manager-https-egress"
    environment = "Private Access"
  }
}

# Security group for VPC Endpoints
resource "aws_security_group" "spoke02_vpc_endpoint_sg" {
  provider    = aws.spoke02_aws
  name        = "spoke02 ssm-vpc-endpoint-sg"
  description = "spoke02 Security group for VPC endpoints"
  vpc_id      = aws_vpc.spoke02-vpc.id

  tags = {
    Name        = "spoke02 ssm-vpc-endpoint-sg"
    environment = "spoke02 vpc_endpoint env"
  }
}

# Ingress rule for HTTPS traffic from spoke02 vpc to smm
resource "aws_vpc_security_group_ingress_rule" "spoke02_vpc_endpoint_https_ingress" {
  provider          = aws.spoke02_aws
  security_group_id = aws_security_group.spoke02_vpc_endpoint_sg.id
  cidr_ipv4         = aws_vpc.spoke02-vpc.cidr_block
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from VPC for Session Manager"

  tags = {
    Name        = "spoke02-sm-vpc-endpoint-https-ingress"
    environment = "ssm_access_env"
  }
}

# Egress rule for outbound traffic to hcp_vault access
resource "aws_vpc_security_group_egress_rule" "spoke02_hvn_peering_vault_sg" {
  provider    = aws.spoke02_aws
  security_group_id = aws_security_group.spoke02_session_manager_sg.id
  cidr_ipv4         = "172.25.16.0/20"
  from_port         = 8200
  to_port           = 8200
  ip_protocol       = "tcp"
  description       = "Allow outbound to Vault cluster"

  tags = {
    Name        = "spoke02_https_over_vpc_peering"
    environment = "vault-cluster-access-https"
  }
}

# Egress rule for all internet access
resource "aws_vpc_security_group_egress_rule" "spoke02_all_internet_egress" {
  provider          = aws.spoke02_aws
  security_group_id = aws_security_group.spoke02_session_manager_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Allow all outbound traffic to internet"

  tags = {
    Name        = "spoke02-all-internet-egress"
    environment = "Internet Access"
  }
}
