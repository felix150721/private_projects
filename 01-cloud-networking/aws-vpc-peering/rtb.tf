#------------------------------------------------------------------------------
# FrontEnd_VPC Route Table
#------------------------------------------------------------------------------

#Public Route Table

resource "aws_route_table" "frontend_public_rtb" {
  vpc_id = aws_vpc.frontend.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.forntend_vpc_igw.id
  }

  tags = {
    Name = "${var.frontend_vpc_prefix}-public-rtb"
  }
}

resource "aws_route_table_association" "frontend_public_rtb-ass" {
  subnet_id      = aws_subnet.frontend_public_subnet.id
  route_table_id = aws_route_table.frontend_public_rtb.id
}

#Private Route Table

resource "aws_route_table" "frontend_private_rtb" {
  vpc_id = aws_vpc.frontend.id

  tags = {
    Name = "${var.frontend_vpc_prefix}-private-rtb"
  }
}

resource "aws_route_table_association" "frotend_private_rtb_ass" {
  subnet_id      = aws_subnet.frontend_private_subnet.id
  route_table_id = aws_route_table.frontend_private_rtb.id
}

#------------------------------------------------------------------------------
# Backend_VPC Route Table
#------------------------------------------------------------------------------

# Public Route Table

resource "aws_route_table" "backend_public_rtb" {
  vpc_id = aws_vpc.backend.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.backend_vpc_igw.id
  }

  tags = {
    Name = "${var.backend_vpc_prefix}-public-rtb"
  }
}

resource "aws_route_table_association" "backend_public_rtb-ass" {
  subnet_id      = aws_subnet.backend_public_subnet.id
  route_table_id = aws_route_table.backend_public_rtb.id
}

# Private Route Table

resource "aws_route_table" "backend_private_rtb" {
  vpc_id = aws_vpc.backend.id

  tags = {
    Name = "${var.backend_vpc_prefix}-private-rtb"
  }
}

resource "aws_route_table_association" "backend_private_rtb_ass" {
  subnet_id      = aws_subnet.backend_private_subnet.id
  route_table_id = aws_route_table.backend_private_rtb.id
}