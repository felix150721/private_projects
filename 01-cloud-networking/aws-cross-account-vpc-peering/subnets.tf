########################################################################################
# Frontend Public Subnet
########################################################################################
resource "aws_subnet" "frontend_public_subnet" {
  provider                = aws.fe_aws
  # count                   = length(data.aws_availability_zones.available_frontend.names)
  vpc_id                  = aws_vpc.frontend[0].id
  cidr_block              = cidrsubnet(aws_vpc.frontend[0].cidr_block, 8, 7)
  availability_zone       = data.aws_availability_zones.available_frontend.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "frontend-public-subnet-01"
    Zone = data.aws_availability_zones.available_frontend.names[0]
  }
}


########################################################################################
# Frontend Private Subnet
########################################################################################
resource "aws_subnet" "frontend_private_subnet" {
  provider                = aws.fe_aws
  count                   = length(data.aws_availability_zones.available_frontend.names)
  vpc_id                  = aws_vpc.frontend[0].id
  cidr_block              = cidrsubnet(aws_vpc.frontend[0].cidr_block, 8, 253 + count.index)
  availability_zone       = data.aws_availability_zones.available_frontend.names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "frontend-private-subnet-${count.index + 1}"
    Zone = data.aws_availability_zones.available_frontend.names[count.index]
  }
}

########################################################################################
# Backend Public Subnet
########################################################################################
resource "aws_subnet" "backend_public_subnet" {
  provider                = aws.be_aws
  # count                   = length(data.aws_availability_zones.available_backend.names)
  vpc_id                  = aws_vpc.backend[0].id
  cidr_block              = cidrsubnet(aws_vpc.backend[0].cidr_block, 8, 7)
  availability_zone       = data.aws_availability_zones.available_backend.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "backend-public-subnet-01"
    Zone = data.aws_availability_zones.available_backend.names[0]
  }
}

########################################################################################
# Backend Private Subnet
########################################################################################
resource "aws_subnet" "backend_private_subnet" {
  provider                = aws.be_aws
  count                   = length(data.aws_availability_zones.available_backend.names)
  vpc_id                  = aws_vpc.backend[0].id
  cidr_block              = cidrsubnet(aws_vpc.backend[0].cidr_block, 8, 253 + count.index)
  availability_zone       = data.aws_availability_zones.available_backend.names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "backend-private-subnet-${count.index + 1}"
    Zone = data.aws_availability_zones.available_backend.names[count.index]
  }
}