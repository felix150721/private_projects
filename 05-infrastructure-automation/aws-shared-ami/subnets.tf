########################################################################################
# spoke01 public subnet
########################################################################################
resource "aws_subnet" "spoke01_public_subnet" {
  provider                = aws.spoke01_aws
  vpc_id                  = aws_vpc.spoke01-vpc.id
  cidr_block              = cidrsubnet(aws_vpc.spoke01-vpc.cidr_block, 8, 1)
  availability_zone       = data.aws_availability_zones.spoke01_available_zones.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "spoke01-public-subnet"
    Zone = data.aws_availability_zones.spoke01_available_zones.names[0]
  }
}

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

#spoke01 private route table
resource "aws_route_table" "spoke01_rtb_01" {
  provider = aws.spoke01_aws
  vpc_id   = aws_vpc.spoke01-vpc.id

  tags = {
    Name = "spoke01-private-rtb"
  }
}

# Route for internet access via NAT Gateway
resource "aws_route" "spoke01_private_nat_route" {
  provider               = aws.spoke01_aws
  route_table_id         = aws_route_table.spoke01_rtb_01.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.spoke01_nat_gw.id
}

resource "aws_route_table_association" "spoke01_private_route_association" {
  provider       = aws.spoke01_aws
  subnet_id      = aws_subnet.spoke01_private_subnet.id
  route_table_id = aws_route_table.spoke01_rtb_01.id
}

########################################################################################
# spoke02 public subnet
########################################################################################
resource "aws_subnet" "spoke02_public_subnet" {
  provider                = aws.spoke02_aws
  vpc_id                  = aws_vpc.spoke02-vpc.id
  cidr_block              = cidrsubnet(aws_vpc.spoke02-vpc.cidr_block, 8, 1)
  availability_zone       = data.aws_availability_zones.spoke02_available_zones.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "spoke02-public-subnet"
    Zone = data.aws_availability_zones.spoke02_available_zones.names[0]
  }
}

########################################################################################
# spoke02 private subnet
########################################################################################
resource "aws_subnet" "spoke02_private_subnet" {
  provider = aws.spoke02_aws
  # count                   = length(data.aws_availability_zones.available_frontend.names)
  vpc_id                  = aws_vpc.spoke02-vpc.id
  cidr_block              = cidrsubnet(aws_vpc.spoke02-vpc.cidr_block, 8, 7)
  availability_zone       = data.aws_availability_zones.spoke02_available_zones.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "spoke02-private-subnet"
    Zone = data.aws_availability_zones.spoke02_available_zones.names[0]
  }
}

#spoke02 private route table
resource "aws_route_table" "spoke02_rtb_01" {
  provider = aws.spoke02_aws
  vpc_id   = aws_vpc.spoke02-vpc.id

  tags = {
    Name = "spoke02-private-rtb"
  }
}

# Route for internet access via NAT Gateway
resource "aws_route" "spoke02_private_nat_route" {
  provider               = aws.spoke02_aws
  route_table_id         = aws_route_table.spoke02_rtb_01.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.spoke02_nat_gw.id
}

resource "aws_route_table_association" "spoke02_private_route_association" {
  provider       = aws.spoke02_aws
  subnet_id      = aws_subnet.spoke02_private_subnet.id
  route_table_id = aws_route_table.spoke02_rtb_01.id
}
