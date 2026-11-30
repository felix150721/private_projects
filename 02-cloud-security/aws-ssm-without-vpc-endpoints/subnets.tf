########################################################################################
# Frontend Public Subnet
########################################################################################
resource "aws_subnet" "frontend_public_subnet01" {
  vpc_id                  = aws_vpc.frontend.id
  cidr_block              = cidrsubnet(aws_vpc.frontend.cidr_block, 8, 7)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "frontend-pub-subnet-01"
    Zone = data.aws_availability_zones.available.names[0]
  }
}

#############################################################
#  Public Route Tables
#############################################################

# resource "aws_route_table" "frontend_private_rtb01" {
#   vpc_id = aws_vpc.frontend.id


#   tags = {
#     Name = "${var.frontend_prefix}-private-rtb01"
#   }
# }

# resource "aws_route_table_association" "frontend_private_subnet01_association" {
#   subnet_id      = aws_subnet.frontend_private_subnet01.id
#   route_table_id = aws_route_table.frontend_private_rtb01.id
# }

########################################################################################
# Frontend Private Subnet
########################################################################################
resource "aws_subnet" "frontend_private_subnet01" {
  vpc_id                  = aws_vpc.frontend.id
  cidr_block              = cidrsubnet(aws_vpc.frontend.cidr_block, 8, 50)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "frontend-private-subnet-01"
    Zone = data.aws_availability_zones.available.names[0]
  }
}

resource "aws_subnet" "frontend_private_subnet02" {
  vpc_id                  = aws_vpc.frontend.id
  cidr_block              = cidrsubnet(aws_vpc.frontend.cidr_block, 8, 51)
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = false

  tags = {
    Name = "frontend-private-subnet-02"
    Zone = data.aws_availability_zones.available.names[1]
  }
}

resource "aws_subnet" "frontend_private_subnet03" {
  vpc_id                  = aws_vpc.frontend.id
  cidr_block              = cidrsubnet(aws_vpc.frontend.cidr_block, 8, 52)
  availability_zone       = data.aws_availability_zones.available.names[2]
  map_public_ip_on_launch = false

  tags = {
    Name = "frontend-private-subnet-03"
    Zone = data.aws_availability_zones.available.names[2]
  }
}

#############################################################
#  Private Route Tables
#############################################################

# resource "aws_route_table" "frontend_private_rtb01" {
#   vpc_id = aws_vpc.frontend.id


#   tags = {
#     Name = "${var.frontend_prefix}-private-rtb01"
#   }
# }

# resource "aws_route_table_association" "frontend_private_subnet01_association" {
#   subnet_id      = aws_subnet.frontend_private_subnet01.id
#   route_table_id = aws_route_table.frontend_private_rtb01.id
# }

# resource "aws_route_table" "frontend_private_rtb02" {
#   vpc_id = aws_vpc.frontend.id


#   tags = {
#     Name = "${var.frontend_prefix}-private-rtb02"
#   }
# }

# resource "aws_route_table_association" "frontend_private_subnet02_association" {
#   subnet_id      = aws_subnet.frontend_private_subnet02.id
#   route_table_id = aws_route_table.frontend_private_rtb02.id
# }

# resource "aws_route_table" "frontend_private_rtb03" {
#   vpc_id = aws_vpc.frontend.id


#   tags = {
#     Name = "${var.frontend_prefix}-private-rtb03"
#   }
# }

# resource "aws_route_table_association" "frontend_private_subnet03_association" {
#   subnet_id      = aws_subnet.frontend_private_subnet03.id
#   route_table_id = aws_route_table.frontend_private_rtb03.id
# }
