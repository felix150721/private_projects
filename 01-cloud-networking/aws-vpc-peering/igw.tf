#------------------------------------------------------------------------------
# FrontEnd_VPC IGW
#------------------------------------------------------------------------------

resource "aws_internet_gateway" "forntend_vpc_igw" {
  vpc_id = aws_vpc.frontend.id

  tags = {
    Name = "${var.frontend_vpc_prefix}-internet-gateway"
  }
}


#------------------------------------------------------------------------------
# BackEnd_VPC IGW
#------------------------------------------------------------------------------

resource "aws_internet_gateway" "backend_vpc_igw" {
  vpc_id = aws_vpc.backend.id

  tags = {
    Name = "${var.backend_vpc_prefix}-internet-gateway"
  }
}

