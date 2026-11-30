########################################################################################
# spoke01 private subnet
########################################################################################
resource "aws_subnet" "spoke01_private_subnet" {
  provider = aws.spoke01_aws
  # count                   = length(data.aws_availability_zones.available_frontend.names)
  vpc_id                  = aws_vpc.spoke01-vpc.id
  cidr_block              = cidrsubnet(aws_vpc.spoke01-vpc.cidr_block, 8, 7)
  availability_zone       = data.aws_availability_zones.spoke01_available_zones.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "spoke01-private-subnet"
    Zone = data.aws_availability_zones.spoke01_available_zones.names[0]
  }
}

#hub private route table
resource "aws_route_table" "spoke01_rtb_01" {
  provider = aws.spoke01_aws
  vpc_id   = aws_vpc.spoke01-vpc.id
}

resource "aws_route_table_association" "spoke01_private_route_association" {
  provider       = aws.spoke01_aws
  subnet_id      = aws_subnet.spoke01_private_subnet.id
  route_table_id = aws_route_table.spoke01_rtb_01.id
}
