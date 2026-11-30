#############################################################
# VPC Endpoints for Session Manager
#############################################################

# VPC Endpoint for SSM
resource "aws_vpc_endpoint" "ssm" {
  provider          = aws.spoke01_aws
  vpc_id            = aws_vpc.spoke01-vpc.id
  service_name      = "com.amazonaws.${var.spoke01_region}.ssm" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.spoke01_private_subnet.id
  ]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "ssm-vpc-endpoint"
    environment = "VPC Interface SSM Endpoint"
  }
}

# VPC Endpoint for SSM Messages
resource "aws_vpc_endpoint" "ssm_messages" {
  provider          = aws.spoke01_aws
  vpc_id            = aws_vpc.spoke01-vpc.id
  service_name      = "com.amazonaws.${var.spoke01_region}.ssmmessages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [

    aws_subnet.spoke01_private_subnet.id

  ]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "ssm-messages-vpc-endpoint"
    environment = "VPC Interface SSM Messages Endpoint"
  }
}

# VPC Endpoint for EC2 Messages
resource "aws_vpc_endpoint" "ec2_messages" {
  provider          = aws.spoke01_aws
  vpc_id            = aws_vpc.spoke01-vpc.id
  service_name      = "com.amazonaws.${var.spoke01_region}.ec2messages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [

    aws_subnet.spoke01_private_subnet.id

  ]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "ec2-messages-vpc-endpoint"
    environment = "VPC Interface EC2 Messages Endpoint"
  }
}

# VPC Endpoint for KMS (Required for cross-account KMS encryption)
resource "aws_vpc_endpoint" "kms" {
  provider            = aws.spoke01_aws
  vpc_id              = aws_vpc.spoke01-vpc.id
  service_name        = "com.amazonaws.${var.spoke01_region}.kms"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.spoke01_private_subnet.id]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "kms-vpc-endpoint"
    environment = "VPC Interface KMS Endpoint"
  }
}

# VPC Endpoint for CloudWatch Logs (Required for CloudWatch logging from private subnet)
resource "aws_vpc_endpoint" "cloudwatch_logs" {
  provider            = aws.spoke01_aws
  vpc_id              = aws_vpc.spoke01-vpc.id
  service_name        = "com.amazonaws.${var.spoke01_region}.logs"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.spoke01_private_subnet.id]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "cloudwatch-logs-vpc-endpoint"
    environment = "VPC Interface CloudWatch Logs Endpoint"
  }
}
