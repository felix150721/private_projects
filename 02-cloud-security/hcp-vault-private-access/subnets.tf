resource "aws_subnet" "ssm_private_subnet" {
  vpc_id                  = aws_vpc.ssm_vpc.id
  cidr_block              = cidrsubnet(aws_vpc.ssm_vpc.cidr_block, 8, 50)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "ssm-private-subnet"
    Zone = data.aws_availability_zones.available.names[0]
  }
}

resource "aws_route_table" "ssm_private_rtb01" {
  vpc_id = aws_vpc.ssm_vpc.id
  tags = {
    Name = "ssm-private-rtb01"
  }
}

resource "aws_route_table_association" "ssm_private_subnet01_association" {
  subnet_id      = aws_subnet.ssm_private_subnet.id
  route_table_id = aws_route_table.ssm_private_rtb01.id
}