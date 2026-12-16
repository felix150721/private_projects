# Cluster-01 VPC
resource "aws_vpc" "cluster-01-vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = var.vpc_name
  }
}

# Internet GW
resource "aws_internet_gateway" "cluster-01-igw" {
  vpc_id = aws_vpc.cluster-01-vpc.id

  tags = {
    Name = "cluster-01-igw"
  }
}

# public subnet
resource "aws_subnet" "cluster-01-public" {
  count = 2

  vpc_id            = aws_vpc.cluster-01-vpc.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 1) # Fmt - cidrsubnet(prefix, newbits, netnum) 10.10.0.0/16+8, netnum= from 0 - 1 / cidr_block = cidrsubnet(var.vpc_cidr, 8, count.index + 1) start from 1 - 2
  availability_zone = var.availability_zones[count.index]

  map_public_ip_on_launch = false

  tags = {
    Name = "cluster-01-public-${count.index + 1}"

    "kubernetes.io/role/elb" = "1"
  }
}

# private subnet
resource "aws_subnet" "cluster-01-private" {
  count = 2

  vpc_id            = aws_vpc.cluster-01-vpc.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 11)
  availability_zone = var.availability_zones[count.index]

  map_public_ip_on_launch = false

  tags = {
    Name = "cluster-01-private-${count.index + 1}"

    "kubernetes.io/role/internal-elb" = "1"
  }
}

# elastic ip
resource "aws_eip" "cluster-01-eip" {
  domain = "vpc"

  tags = {
    Name = "cluster-01-eip"
  }
}

# nat gateway
resource "aws_nat_gateway" "cluster-01-nat" {
  allocation_id = aws_eip.cluster-01-eip.id
  subnet_id     = aws_subnet.cluster-01-public[0].id

  connectivity_type = "public"

  depends_on = [aws_internet_gateway.cluster-01-igw]

  tags = {
    Name = "cluster-01-nat"
  }
}

# public route table and route and association
resource "aws_route_table" "cluster-01-public-rt" {
  vpc_id = aws_vpc.cluster-01-vpc.id

  tags = {
    Name = "cluster-01-public-rt"
  }
}

resource "aws_route" "cluster-01-public-route" {
  route_table_id         = aws_route_table.cluster-01-public-rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.cluster-01-igw.id
}

resource "aws_route_table_association" "cluster-01-public-rta" {
  count = 2

  subnet_id      = aws_subnet.cluster-01-public[count.index].id
  route_table_id = aws_route_table.cluster-01-public-rt.id
}

###

# private route table and route and association
resource "aws_route_table" "cluster-01-private-rt" {
  vpc_id = aws_vpc.cluster-01-vpc.id

  tags = {
    Name = "cluster-01-private-rt"
  }
}

resource "aws_route" "cluster-01-private-route" {
  route_table_id         = aws_route_table.cluster-01-private-rt.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.cluster-01-nat.id
}

resource "aws_route_table_association" "cluster-01-private-rta" {
  count = 2

  subnet_id      = aws_subnet.cluster-01-private[count.index].id
  route_table_id = aws_route_table.cluster-01-private-rt.id
}
