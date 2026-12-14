#------------------------------------------------------------------------------
# VPC
#------------------------------------------------------------------------------
resource "aws_vpc" "spoke01-vpc" {
  provider             = aws.spoke01_aws
  cidr_block           = var.spoke01-vpc-cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "spoke01-vpc"
  }
}

resource "aws_vpc" "spoke02-vpc" {
  provider             = aws.spoke02_aws
  cidr_block           = var.spoke02-vpc-cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "spoke02-vpc"
  }
}
