########################################################################################
# spoke01 NAT Gateway
########################################################################################

# Elastic IP for spoke01 NAT Gateway
resource "aws_eip" "spoke01_nat_eip" {
  provider = aws.spoke01_aws
  domain   = "vpc"

  tags = {
    Name = "spoke01-nat-eip"
  }

  depends_on = [aws_internet_gateway.spoke01_igw]
}

# NAT Gateway in public subnet
resource "aws_nat_gateway" "spoke01_nat_gw" {
  provider      = aws.spoke01_aws
  allocation_id = aws_eip.spoke01_nat_eip.id
  subnet_id     = aws_subnet.spoke01_public_subnet.id

  tags = {
    Name = "spoke01-nat-gw"
  }

  depends_on = [aws_internet_gateway.spoke01_igw]
}

########################################################################################
# spoke02 NAT Gateway
########################################################################################

# Elastic IP for spoke02 NAT Gateway
resource "aws_eip" "spoke02_nat_eip" {
  provider = aws.spoke02_aws
  domain   = "vpc"

  tags = {
    Name = "spoke02-nat-eip"
  }

  depends_on = [aws_internet_gateway.spoke02_igw]
}

# NAT Gateway in public subnet
resource "aws_nat_gateway" "spoke02_nat_gw" {
  provider      = aws.spoke02_aws
  allocation_id = aws_eip.spoke02_nat_eip.id
  subnet_id     = aws_subnet.spoke02_public_subnet.id

  tags = {
    Name = "spoke02-nat-gw"
  }

  depends_on = [aws_internet_gateway.spoke02_igw]
}
