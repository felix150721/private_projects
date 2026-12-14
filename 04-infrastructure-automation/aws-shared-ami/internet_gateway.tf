########################################################################################
# spoke01 Internet Gateway
########################################################################################
resource "aws_internet_gateway" "spoke01_igw" {
  provider = aws.spoke01_aws
  vpc_id   = aws_vpc.spoke01-vpc.id

  tags = {
    Name = "spoke01-igw"
  }
}

# spoke01 public route table
resource "aws_route_table" "spoke01_public_rtb" {
  provider = aws.spoke01_aws
  vpc_id   = aws_vpc.spoke01-vpc.id

  tags = {
    Name = "spoke01-public-rtb"
  }
}

# Route for internet access via IGW
resource "aws_route" "spoke01_public_internet_route" {
  provider               = aws.spoke01_aws
  route_table_id         = aws_route_table.spoke01_public_rtb.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.spoke01_igw.id
}

# Associate public subnet with public route table
resource "aws_route_table_association" "spoke01_public_route_association" {
  provider       = aws.spoke01_aws
  subnet_id      = aws_subnet.spoke01_public_subnet.id
  route_table_id = aws_route_table.spoke01_public_rtb.id
}

########################################################################################
# spoke02 Internet Gateway
########################################################################################
resource "aws_internet_gateway" "spoke02_igw" {
  provider = aws.spoke02_aws
  vpc_id   = aws_vpc.spoke02-vpc.id

  tags = {
    Name = "spoke02-igw"
  }
}

# spoke02 public route table
resource "aws_route_table" "spoke02_public_rtb" {
  provider = aws.spoke02_aws
  vpc_id   = aws_vpc.spoke02-vpc.id

  tags = {
    Name = "spoke02-public-rtb"
  }
}

# Route for internet access via IGW
resource "aws_route" "spoke02_public_internet_route" {
  provider               = aws.spoke02_aws
  route_table_id         = aws_route_table.spoke02_public_rtb.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.spoke02_igw.id
}

# Associate public subnet with public route table
resource "aws_route_table_association" "spoke02_public_route_association" {
  provider       = aws.spoke02_aws
  subnet_id      = aws_subnet.spoke02_public_subnet.id
  route_table_id = aws_route_table.spoke02_public_rtb.id
}
