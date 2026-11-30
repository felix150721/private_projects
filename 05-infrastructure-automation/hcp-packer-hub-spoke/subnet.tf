########################################################################################
#Private Subnet
########################################################################################
#spoke1 private subnet
resource "aws_subnet" "spoke1_private_subnet01" {
  provider                = aws.spoke1
  vpc_id                  = aws_vpc.spoke1_vpc.id
  cidr_block              = cidrsubnet(aws_vpc.spoke1_vpc.cidr_block, 8, 253)
  availability_zone       = data.aws_availability_zones.spoke1_available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "spoke1-private-subnet-01"
    Zone = data.aws_availability_zones.spoke1_available.names[0]
  }
}

#spoke2 private subnet
resource "aws_subnet" "spoke2_private_subnet01" {
  provider                = aws.spoke2
  vpc_id                  = aws_vpc.spoke2_vpc.id
  cidr_block              = cidrsubnet(aws_vpc.spoke2_vpc.cidr_block, 8, 253)
  availability_zone       = data.aws_availability_zones.spoke2_available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "spoke2-private-subnet-01"
    Zone = data.aws_availability_zones.spoke2_available.names[0]
  }
}

#log private subnet
resource "aws_subnet" "log_private_subnet01" {
  provider                = aws.log_center
  vpc_id                  = aws_vpc.log_vpc.id
  cidr_block              = cidrsubnet(aws_vpc.log_vpc.cidr_block, 8, 253)
  availability_zone       = data.aws_availability_zones.log_available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "log-private-subnet-01"
    Zone = data.aws_availability_zones.log_available.names[0]
  }
}
#############################################################
# Spoke1 Private Route Tables
#############################################################

resource "aws_route_table" "spoke1_private_rtb01" {
  provider = aws.spoke1
  vpc_id   = aws_vpc.spoke1_vpc.id


  tags = {
    Name = "spoke1-private-rtb01"
  }
}

resource "aws_route_table_association" "spoke1_private_subnet01_association" {
  provider       = aws.spoke1
  subnet_id      = aws_subnet.spoke1_private_subnet01.id
  route_table_id = aws_route_table.spoke1_private_rtb01.id
}


#############################################################
# Spoke2 Private Route Tables
#############################################################

resource "aws_route_table" "spoke2_private_rtb01" {
  provider = aws.spoke2
  vpc_id   = aws_vpc.spoke2_vpc.id


  tags = {
    Name = "spoke2-private-rtb01"
  }
}

resource "aws_route_table_association" "spoke2_private_subnet01_association" {
  provider       = aws.spoke2
  subnet_id      = aws_subnet.spoke2_private_subnet01.id
  route_table_id = aws_route_table.spoke2_private_rtb01.id
}

#############################################################
# Log Private Route Tables
#############################################################

resource "aws_route_table" "log_private_rtb01" {
  provider = aws.log_center
  vpc_id   = aws_vpc.log_vpc.id


  tags = {
    Name = "log-private-rtb01"
  }
}

resource "aws_route_table_association" "log_private_subnet01_association" {
  provider       = aws.log_center
  subnet_id      = aws_subnet.log_private_subnet01.id
  route_table_id = aws_route_table.log_private_rtb01.id
}