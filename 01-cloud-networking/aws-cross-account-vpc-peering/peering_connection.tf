# VPC Peering Connection
resource "aws_vpc_peering_connection" "frontend_to_backend" {
  provider    = aws.fe_aws
  vpc_id      = aws_vpc.frontend[0].id
  peer_vpc_id = aws_vpc.backend[0].id
  
  # For cross-region or cross-account peering, specify peer region/account
  peer_region = data.aws_region.current_backend.id  # Required for cross-region
  peer_owner_id = data.aws_caller_identity.current_backend.account_id  # Only if cross-account
  
  auto_accept = false  # Changed to false - see explanation below
  
  tags = {
    Name = "vpc-peering-frontend-to-backend"
  }
}

# Accept the peering connection from the backend side
resource "aws_vpc_peering_connection_accepter" "backend_accept" {
  provider                  = aws.be_aws
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_to_backend.id
  auto_accept               = true
  
  tags = {
    Name = "vpc-peering-backend-accepter"
  }
}

#------------------------------------------------------------------------------
# Frontend Public Route Tables & Routes
#------------------------------------------------------------------------------

resource "aws_route_table" "frontend_public_rtb01" {
  provider = aws.fe_aws
  vpc_id   = aws_vpc.frontend[0].id
  tags = {
    Name = "fe-public-rtb01"
  }
}

resource "aws_route" "route_for_pub_rtb_01" {
  provider               = aws.fe_aws
  route_table_id         = aws_route_table.frontend_public_rtb01.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.frontend_vpc_igw[0].id
}

resource "aws_route_table_association" "frontend_public_rtb_ass_01" {
  provider       = aws.fe_aws
  route_table_id = aws_route_table.frontend_public_rtb01.id
  subnet_id      = aws_subnet.frontend_public_subnet.id

}

#------------------------------------------------------------------------------
# Frontend Private Route Tables & Routes
#------------------------------------------------------------------------------

resource "aws_route_table" "frontend_private_rtb01" {
  provider = aws.fe_aws
  vpc_id   = aws_vpc.frontend[0].id
  tags = {
    Name = "fe-private-rtb01"
  }
}

resource "aws_route" "route_for_private_rtb01" {
  provider               = aws.fe_aws
  route_table_id         = aws_route_table.frontend_private_rtb01.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.frontend_nat.id
}


resource "aws_route_table_association" "frontend_private_rtb_ass_01" {
  provider       = aws.fe_aws
  subnet_id      = aws_subnet.frontend_private_subnet[0].id
  route_table_id = aws_route_table.frontend_private_rtb01.id
}

resource "aws_route_table" "frontend_private_rtb_02" {
  provider = aws.fe_aws
  vpc_id   = aws_vpc.frontend[0].id

  tags = {
    Name = "fe_private_rtb_02"
  }
}

# VPC Peering Route
resource "aws_route" "frontend_instance_02_to_backend_instance_02" {
  provider                  = aws.fe_aws
  route_table_id            = aws_route_table.frontend_private_rtb_02.id
  destination_cidr_block    = var.be_pv_sgp02
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_to_backend.id
}

resource "aws_route_table_association" "frontend_private_rtb_ass_02" {
  provider       = aws.fe_aws
  subnet_id      = aws_subnet.frontend_private_subnet[1].id
  route_table_id = aws_route_table.frontend_private_rtb_02.id
}

resource "aws_route_table" "frontend_private_rtb_03" {
  provider           = aws.fe_aws
  vpc_id = aws_vpc.frontend[0].id

  tags = {
    Name = "fe_private_rtb_03"
  }
}

resource "aws_route" "frontend_instance_03_to_backend_instance_03" {
  provider                  = aws.fe_aws
  route_table_id            = aws_route_table.frontend_private_rtb_03.id
  destination_cidr_block    = var.be_pv_sgp03
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_to_backend.id
}

resource "aws_route_table_association" "frontend_private_rtb_ass_03" {
  provider       = aws.fe_aws
  subnet_id      = aws_subnet.frontend_private_subnet[2].id
  route_table_id = aws_route_table.frontend_private_rtb_03.id
}

#------------------------------------------------------------------------------
# BackEnd_VPC
#------------------------------------------------------------------------------
#------------------------------------------------------------------------------
# Backend Public Route Tables & Routes
#------------------------------------------------------------------------------

resource "aws_route_table" "backend_public_rtb_01" {
  provider   = aws.be_aws
  vpc_id     = aws_vpc.backend[0].id

  tags = {
    Name = "be_rtb-public"
  }
}

resource "aws_route" "backend_public_route" {
  provider               = aws.be_aws
  route_table_id         = aws_route_table.backend_public_rtb_01.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.backend_vpc_igw[0].id
}

resource "aws_route_table_association" "backend_rtbassoc_public" {
  provider       = aws.be_aws
  subnet_id      = aws_subnet.backend_public_subnet.id
  route_table_id = aws_route_table.backend_public_rtb_01.id
}

#------------------------------------------------------------------------------
# Backend Private Route Tables & Routes
#------------------------------------------------------------------------------

resource "aws_route_table" "backend_private_rtb_01" {
  provider   = aws.be_aws
  vpc_id     = aws_vpc.backend[0].id

  tags = {
    Name = "be_private_rtb_01"
  }
}
resource "aws_route" "backend_private_route_01" {
  provider               = aws.be_aws
  route_table_id         = aws_route_table.backend_private_rtb_01.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.backend_nat.id
}

resource "aws_route_table_association" "backend_private_rtb_ass_01" {
  provider       = aws.be_aws
  subnet_id      = aws_subnet.backend_private_subnet[0].id
  route_table_id = aws_route_table.backend_private_rtb_01.id
}

resource "aws_route_table" "backend_private_rtb_02" {
  provider = aws.be_aws
  vpc_id   = aws_vpc.backend[0].id

  tags = {
    Name = "be_private_rtb_02"
  }
}

# VPC Peering Route
resource "aws_route" "backend_instance_02_to_frontend_instance_02" {
  provider                  = aws.be_aws
  route_table_id            = aws_route_table.backend_private_rtb_02.id
  destination_cidr_block    = var.fe_pv_sgp02
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_to_backend.id
}

resource "aws_route_table_association" "backend_private_rtb_ass_02" {
  provider       = aws.be_aws
  subnet_id      = aws_subnet.backend_private_subnet[1].id
  route_table_id = aws_route_table.backend_private_rtb_02.id
}

resource "aws_route_table" "backend_private_rtb_03" {
  provider = aws.be_aws
  vpc_id   = aws_vpc.backend[0].id

  tags = {
    Name = "be_private_rtb_03"
  }
}

resource "aws_route_table_association" "backend_private_rtb_ass_03" {
  provider       = aws.be_aws
  subnet_id      = aws_subnet.backend_private_subnet[2].id
  route_table_id = aws_route_table.backend_private_rtb_03.id
}

# VPC Peering Route
resource "aws_route" "backend_to_frontend_instance_03" {
  provider                  = aws.be_aws
  route_table_id            = aws_route_table.backend_private_rtb_03.id
  destination_cidr_block    = var.fe_pv_sgp03
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_to_backend.id
}



