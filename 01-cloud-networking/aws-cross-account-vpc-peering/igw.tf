#------------------------------------------------------------------------------
# Frontend Internet Gateway
#------------------------------------------------------------------------------
resource "aws_internet_gateway" "frontend_vpc_igw" {
  provider = aws.fe_aws
  count    = var.create_vpc ? 1 : 0
  vpc_id   = aws_vpc.frontend[0].id

  tags = {
    Name = "frontend-internet-gateway"
  }
}

#------------------------------------------------------------------------------
# Backend Internet Gateway
#------------------------------------------------------------------------------
resource "aws_internet_gateway" "backend_vpc_igw" {
  provider = aws.be_aws
  count    = var.create_vpc ? 1 : 0
  vpc_id   = aws_vpc.backend[0].id

  tags = {
    Name = "backend-internet-gateway"
  }
}