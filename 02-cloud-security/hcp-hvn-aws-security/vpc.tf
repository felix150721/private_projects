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

# resource "aws_vpc" "hub-vpc" {
#   provider             = aws.hub_aws
#   cidr_block           = var.hub-vpc-cidr
#   instance_tenancy     = "default"
#   enable_dns_hostnames = true
#   enable_dns_support   = true

#   tags = {
#     Name = "hub-vpc"
#   }
# }
