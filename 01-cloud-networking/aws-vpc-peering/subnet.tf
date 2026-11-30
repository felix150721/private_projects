#------------------------------------------------------------------------------
# FrontEnd_Public Subnet
#------------------------------------------------------------------------------
resource "aws_subnet" "frontend_public_subnet" {
  vpc_id                  = aws_vpc.frontend.id
  cidr_block              = cidrsubnet(aws_vpc.frontend.cidr_block, 8, 1)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "frontend-public-subnet-1"
    Zone = data.aws_availability_zones.available.names[0]
  }
}

#------------------------------------------------------------------------------
# FrontEnd_Private Subnet
#------------------------------------------------------------------------------
resource "aws_subnet" "frontend_private_subnet" {
  vpc_id                  = aws_vpc.frontend.id
  cidr_block              = cidrsubnet(aws_vpc.frontend.cidr_block, 8, 100)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "frontend-private-subnet-1"
    Zone = data.aws_availability_zones.available.names[0]
  }
}

#------------------------------------------------------------------------------#

#------------------------------------------------------------------------------
# BackEnd_Public Subnet
#------------------------------------------------------------------------------
resource "aws_subnet" "backend_public_subnet" {
  vpc_id                  = aws_vpc.backend.id
  cidr_block              = cidrsubnet(aws_vpc.backend.cidr_block, 8, 1)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "backend-public-subnet-1"
    Zone = data.aws_availability_zones.available.names[0]
  }
}

#------------------------------------------------------------------------------
# FrontEnd_Private Subnet
#------------------------------------------------------------------------------
resource "aws_subnet" "backend_private_subnet" {
  vpc_id                  = aws_vpc.backend.id
  cidr_block              = cidrsubnet(aws_vpc.backend.cidr_block, 8, 100)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "baackend-private-subnet-1"
    Zone = data.aws_availability_zones.available.names[0]
  }
}

