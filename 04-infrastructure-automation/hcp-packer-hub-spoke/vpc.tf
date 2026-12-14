#------------------------------------------------------------------------------
# Spoke1 VPC
#------------------------------------------------------------------------------
resource "aws_vpc" "spoke1_vpc" {
  provider             = aws.spoke1
  cidr_block           = var.spoke1_vpc_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "spoke1-vpc"
  }
}

#------------------------------------------------------------------------------
# Spoke2 VPC
#------------------------------------------------------------------------------
resource "aws_vpc" "spoke2_vpc" {
  provider             = aws.spoke2
  cidr_block           = var.spoke2_vpc_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "spoke2-vpc"
  }
}

# log_center VPC
#------------------------------------------------------------------------------
resource "aws_vpc" "log_vpc" {
  provider             = aws.log_center
  cidr_block           = var.log_vpc_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "log-vpc"
  }
}