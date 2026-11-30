#############################################################
# VPC Endpoints for Session Manager
#############################################################

# VPC Endpoint for SSM
resource "aws_vpc_endpoint" "ssm" {
  vpc_id            = aws_vpc.ssm_vpc.id
  service_name      = "com.amazonaws.${var.region}.ssm" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    aws_subnet.ssm_private_subnet.id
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
  vpc_id            = aws_vpc.ssm_vpc.id
  service_name      = "com.amazonaws.${var.region}.ssmmessages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [

    aws_subnet.ssm_private_subnet.id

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
  vpc_id            = aws_vpc.ssm_vpc.id
  service_name      = "com.amazonaws.${var.region}.ec2messages" #need to follow this format (This is regional resource)
  vpc_endpoint_type = "Interface"
  subnet_ids = [

    aws_subnet.ssm_private_subnet.id

  ]
  security_group_ids  = [aws_security_group.vpc_endpoint_sg.id]
  private_dns_enabled = true

  tags = {
    Name        = "ec2-messages-vpc-endpoint"
    environment = "VPC Interface EC2 Messages Endpoint"
  }
}

#############################################################
# S3 Gateway Endpoint
#############################################################
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.ssm_vpc.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    aws_route_table.ssm_private_rtb01.id
  ]

  tags = {
    Name        = "s3-gateway-endpoint"
    environment = "S3 GW Endpoint For Access Logs"
  }
}
