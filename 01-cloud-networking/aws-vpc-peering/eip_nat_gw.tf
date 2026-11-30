#------------------------------------------------------------------------------
# FrontEnd VPC EIP
#------------------------------------------------------------------------------

# Allocate Elastic IP for NAT (frontend VPC)
resource "aws_eip" "frontend_eip" {
  domain = "vpc"

  tags = {
    Name = "${var.frontend_vpc_prefix}-nat-eip"
  }
}

#------------------------------------------------------------------------------
# FrontEnd NAT GW
#------------------------------------------------------------------------------

resource "aws_nat_gateway" "frontend_nat" {
  allocation_id = aws_eip.frontend_eip.id
  subnet_id     = aws_subnet.frontend_public_subnet.id

  tags = {
    Name = "${var.frontend_vpc_prefix}-nat"
  }

#   depends_on = [aws_internet_gateway.frontend_vpc_igw] #
}

#  Frontend Private Nat Route (frontend VPC)

resource "aws_route" "frontend_private_nat_route" {
  route_table_id            = aws_route_table.frontend_private_rtb.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.frontend_nat.id
  
}


#------------------------------------------------------------------------------
# BackEnd_VPC
#------------------------------------------------------------------------------

# Allocate Elastic IP for NAT (backend VPC)

resource "aws_eip" "backend_nat_eip" {
  domain = "vpc"

  tags = {
    Name = "${var.backend_vpc_prefix}-nat-eip"
  }
}

# Create NAT Gateway in a public subnet (backend VPC)
resource "aws_nat_gateway" "backend_nat" {
  allocation_id = aws_eip.backend_nat_eip.id
  subnet_id     = aws_subnet.backend_public_subnet.id

  tags = {
    Name = "${var.backend_vpc_prefix}-nat"
  }

#   depends_on = [aws_internet_gateway.backend_vpc_igw]
}


#  backend Private Nat Route (backend VPC)

resource "aws_route" "backend_private_nat_route" {
  route_table_id            = aws_route_table.backend_private_rtb.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.backend_nat.id
  
}
