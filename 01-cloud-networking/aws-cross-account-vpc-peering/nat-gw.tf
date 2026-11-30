#------------------------------------------------------------------------------
# FrontEnd VPC EIP and NAT GW
#------------------------------------------------------------------------------

# Allocate Elastic IP for NAT (frontend VPC)

resource "aws_eip" "frontend_eip" {
  provider = aws.fe_aws
  domain   = "vpc"

  tags = {
    Name = "frontend-nat-eip"
  }
}

# Create NAT Gateway in a public subnet (Frontend VPC)

resource "aws_nat_gateway" "frontend_nat" {
  provider      = aws.fe_aws
  allocation_id = aws_eip.frontend_eip.id
  subnet_id     = aws_subnet.frontend_public_subnet.id
  depends_on    = [aws_internet_gateway.frontend_vpc_igw]

  tags = {
    Name = "fe_nat_gw"
  }
}


#------------------------------------------------------------------------------
# FrontEnd VPC EIP and NAT GW
#------------------------------------------------------------------------------

# Allocate Elastic IP for NAT (backend VPC)

resource "aws_eip" "backend_nat_eip" {
  provider = aws.be_aws
  domain   = "vpc"

  tags = {
    Name = "backend-nat-eip"
  }
}

# Create NAT Gateway in a public subnet (backend VPC)
resource "aws_nat_gateway" "backend_nat" {
  provider      = aws.be_aws
  allocation_id = aws_eip.backend_nat_eip.id
  subnet_id     = aws_subnet.backend_public_subnet.id
  depends_on    = [aws_internet_gateway.backend_vpc_igw]

  tags = {
    Name = "be_nat_gw"
  }

}


