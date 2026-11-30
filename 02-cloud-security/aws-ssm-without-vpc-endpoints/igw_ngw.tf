#############################################################
# Internet Gateway and Public Route Tables
#############################################################

resource "aws_internet_gateway" "frontend_igw" {
  vpc_id = aws_vpc.frontend.id

  tags = {
    Name = "${var.frontend_prefix}-internet-gateway"
  }
}

resource "aws_route_table" "frontend_public_rtb" {
  vpc_id = aws_vpc.frontend.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.frontend_igw.id
  }

  tags = {
    Name = "${var.frontend_prefix}-public-rtb"
  }
}

resource "aws_route_table_association" "frontend_public_subnet01_association" {
  subnet_id      = aws_subnet.frontend_public_subnet01.id
  route_table_id = aws_route_table.frontend_public_rtb.id
}


#############################################################
# NAT Gateway and Private Route Tables
#############################################################

resource "aws_eip" "frontend_natgw_eip" {

  tags = {
    name        = "${var.frontend_prefix}-natgw-eip-${var.region}"
    environment = "${var.frontend_environment}"
  }
}

resource "aws_nat_gateway" "frontend_ngw" {

  allocation_id = aws_eip.frontend_natgw_eip.id
  subnet_id     = aws_subnet.frontend_public_subnet01.id

  depends_on = [
    aws_eip.frontend_natgw_eip
  ]

  tags = {
    name        = "${var.frontend_prefix}-natgw-${var.region}"
    environment = "${var.frontend_environment}"
  }
}

#############################################################
#  Private Route Tables
#############################################################

resource "aws_route_table" "frontend_private_rtb01" {
  vpc_id = aws_vpc.frontend.id


  tags = {
    Name = "${var.frontend_prefix}-private-rtb01"
  }
}

resource "aws_route" "route_for_private_rtb01" {
  route_table_id         = aws_route_table.frontend_private_rtb01.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.frontend_ngw.id
}


resource "aws_route_table_association" "frontend_private_subnet01_association" {
  subnet_id      = aws_subnet.frontend_private_subnet01.id
  route_table_id = aws_route_table.frontend_private_rtb01.id
}

resource "aws_route_table" "frontend_private_rtb02" {
  vpc_id = aws_vpc.frontend.id

  tags = {
    Name = "${var.frontend_prefix}-private-rtb02"
  }
}

resource "aws_route" "route_for_private_rtb02" {
  route_table_id         = aws_route_table.frontend_private_rtb02.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.frontend_ngw.id
}

resource "aws_route_table_association" "frontend_private_subnet02_association" {
  subnet_id      = aws_subnet.frontend_private_subnet02.id
  route_table_id = aws_route_table.frontend_private_rtb02.id
}

resource "aws_route_table" "frontend_private_rtb03" {
  vpc_id = aws_vpc.frontend.id

  tags = {
    Name = "${var.frontend_prefix}-private-rtb03"
  }
}

resource "aws_route" "route_for_private_rtb03" {
  route_table_id         = aws_route_table.frontend_private_rtb03.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.frontend_ngw.id
}

resource "aws_route_table_association" "frontend_private_subnet03_association" {
  subnet_id      = aws_subnet.frontend_private_subnet03.id
  route_table_id = aws_route_table.frontend_private_rtb03.id
}
