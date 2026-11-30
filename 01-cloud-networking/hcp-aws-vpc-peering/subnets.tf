# Private Subnet
resource "aws_subnet" "private-subnet" {
  vpc_id            = aws_vpc.peering-vpc.id
  cidr_block        = var.peering-cidr
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "private-subnet"
  }
}

# Route Table for Private Subnet (no internet route)
resource "aws_route_table" "private-rtb" {
  vpc_id = aws_vpc.peering-vpc.id

  tags = {
    Name = "private-rtb"
  }
}

# Route Table Association
resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private-subnet.id
  route_table_id = aws_route_table.private-rtb.id
}