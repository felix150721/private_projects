# VPC Peering Connection

resource "aws_vpc_peering_connection" "frontend_to_backend" {
  vpc_id      = aws_vpc.frontend.id
  peer_vpc_id = aws_vpc.backend.id
  auto_accept = true

  tags = {
    Name = "vpc-peering-frontend-to-backend"
  }
}

#------------------------------------------------------------------------------
# FrontEnd_VPC
#------------------------------------------------------------------------------

# VPC Peering Route
resource "aws_route" "frontend_Public_to_backend_route" {
  route_table_id            = aws_route_table.frontend_public_rtb.id
  destination_cidr_block    = aws_vpc.backend.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_to_backend.id
}

resource "aws_route" "frontend_Private_to_backend_route" {
  route_table_id            = aws_route_table.frontend_private_rtb.id
  destination_cidr_block    = aws_vpc.backend.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_to_backend.id
}

#------------------------------------------------------------------------------
# BackEnd_VPC
#------------------------------------------------------------------------------

# VPC Peering Route

resource "aws_route" "backend_private_to_frontend_route" {
  route_table_id            = aws_route_table.backend_private_rtb.id
  destination_cidr_block    = aws_vpc.frontend.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_to_backend.id
}


resource "aws_route" "backend_public_to_frontend_route" {
  route_table_id            = aws_route_table.backend_public_rtb.id
  destination_cidr_block    = aws_vpc.frontend.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_to_backend.id
}
