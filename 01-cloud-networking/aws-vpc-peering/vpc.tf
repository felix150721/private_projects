#------------------------------------------------------------------------------
# FrontEnd_VPC
#------------------------------------------------------------------------------

resource "aws_vpc" "frontend" {
  cidr_block           = var.frontend_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "Frontend"
  }
}


#------------------------------------------------------------------------------
# BackEnd_VPC
#------------------------------------------------------------------------------

resource "aws_vpc" "backend" {
  cidr_block           = var.backend_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "Backend"
  }
}

