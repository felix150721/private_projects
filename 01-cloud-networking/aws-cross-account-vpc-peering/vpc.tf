#------------------------------------------------------------------------------
# VPC
#------------------------------------------------------------------------------
resource "aws_vpc" "frontend" {
  provider             = aws.fe_aws
  count                = var.create_vpc ? 1 : 0
  cidr_block           = var.frontend_vpc_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "frontend-vpc"
  }
}

resource "aws_vpc" "backend" {
  provider             = aws.be_aws
  count                = var.create_vpc ? 1 : 0
  cidr_block           = var.backend_vpc_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "backend-vpc"
  }
}
