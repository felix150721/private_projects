#############################################################
# VPC Endpoints for Session Manager
#############################################################

# VPC Endpoint for SSM
resource "aws_vpc_endpoint" "spoke01_ssm" {
  provider          = aws.spoke01_aws
  vpc_id            = aws_vpc.spoke01-vpc.id
  service_name      = "com.amazonaws.${var.spoke01_region}.ssm" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.spoke01_private_subnet.id
  ]
  security_group_ids  = [aws_security_group.spoke01_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke01_ssm-vpc-endpoint"
    environment = "VPC Interface SSM Endpoint"
  }
}

# VPC Endpoint for SSM Messages
resource "aws_vpc_endpoint" "spoke01_ssm_messages" {
  provider          = aws.spoke01_aws
  vpc_id            = aws_vpc.spoke01-vpc.id
  service_name      = "com.amazonaws.${var.spoke01_region}.ssmmessages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [

    aws_subnet.spoke01_private_subnet.id

  ]
  security_group_ids  = [aws_security_group.spoke01_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "ssm-messages-vpc-endpoint"
    environment = "VPC Interface SSM Messages Endpoint"
  }
}

# VPC Endpoint for EC2 Messages
resource "aws_vpc_endpoint" "spoke01_ec2_messages" {
  provider          = aws.spoke01_aws
  vpc_id            = aws_vpc.spoke01-vpc.id
  service_name      = "com.amazonaws.${var.spoke01_region}.ec2messages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [

    aws_subnet.spoke01_private_subnet.id

  ]
  security_group_ids  = [aws_security_group.spoke01_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke01-ec2-messages-vpc-endpoint"
    environment = "VPC Interface EC2 Messages Endpoint"
  }
}

#############################################################
# VPC Endpoints for Session Manager
#############################################################

# VPC Endpoint for SSM
resource "aws_vpc_endpoint" "spoke02_ssm" {
  provider          = aws.spoke02_aws
  vpc_id            = aws_vpc.spoke02-vpc.id
  service_name      = "com.amazonaws.${var.spoke02_region}.ssm" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.spoke02_private_subnet.id
  ]
  security_group_ids  = [aws_security_group.spoke02_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke02_ssm-vpc-endpoint"
    environment = "VPC Interface SSM Endpoint"
  }
}

# VPC Endpoint for SSM Messages
resource "aws_vpc_endpoint" "spoke02_ssm_messages" {
  provider          = aws.spoke02_aws
  vpc_id            = aws_vpc.spoke02-vpc.id
  service_name      = "com.amazonaws.${var.spoke02_region}.ssmmessages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [

    aws_subnet.spoke02_private_subnet.id

  ]
  security_group_ids  = [aws_security_group.spoke02_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke02-ssm-messages-vpc-endpoint"
    environment = "VPC Interface SSM Messages Endpoint"
  }
}

# VPC Endpoint for EC2 Messages
resource "aws_vpc_endpoint" "spoke02_ec2_messages" {
  provider          = aws.spoke02_aws
  vpc_id            = aws_vpc.spoke02-vpc.id
  service_name      = "com.amazonaws.${var.spoke02_region}.ec2messages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [

    aws_subnet.spoke02_private_subnet.id

  ]
  security_group_ids  = [aws_security_group.spoke02_vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "spoke02-ec2-messages-vpc-endpoint"
    environment = "VPC Interface EC2 Messages Endpoint"
  }
}

