

# #------------------------------------------------------------------------------
# # Frontend Public Route Tables & Routes
# #------------------------------------------------------------------------------

# resource "aws_route_table" "frontend_public_rtb" {
#   provider              = aws.fe_aws
#   count                 = var.create_vpc ? 1 : 0
#   vpc_id                = aws_vpc.frontend[0].id
#   depends_on            = [aws_internet_gateway.frontend_vpc_igw]

#   tags = {
#      Name = "fe_rtb-public" 
#      }
# }

# resource "aws_route" "frontend_public_route" {
#   provider               = aws.fe_aws
#   count                  = var.create_vpc ? 1 : 0
#   route_table_id         = aws_route_table.frontend_public_rtb[0].id
#   destination_cidr_block = "0.0.0.0/0"
#   gateway_id             = aws_internet_gateway.frontend_vpc_igw[0].id
# }

# resource "aws_route_table_association" "frontend_rtbassoc_public" {
#   provider       = aws.fe_aws
#   count          = var.create_vpc ? 1 : 0
#   subnet_id      = aws_subnet.frontend_public_subnet[0].id
#   route_table_id = aws_route_table.frontend_public_rtb[0].id
# }

# #------------------------------------------------------------------------------
# # Frontend Private Route Tables & Routes
# #------------------------------------------------------------------------------

# resource "aws_route_table" "frontend_private_rtb01" {
#   provider        = aws.fe_aws
#   vpc_id = aws_vpc.frontend.id
#   tags = {
#     Name = "fe-private-rtb01"
#   }
# }

# resource "aws_route" "route_for_private_rtb01" {
#   provider               = aws.fe_aws
#   route_table_id         = aws_route_table.frontend_private_rtb01.id
#   destination_cidr_block = "0.0.0.0/0"
#   nat_gateway_id         = aws_nat_gateway.frontend_nat.id
# }


# resource "aws_route_table_association" "frontend_private_rtb_ass_01" {
#   provider       = aws.fe_aws
#   subnet_id      = aws_subnet.frontend_private_subnet[0].id
#   route_table_id = aws_route_table.frontend_private_rtb_01.id
# }

# resource "aws_route_table" "frontend_private_rtb_02" {
#   provider           = aws.fe_aws
#   vpc_id = aws_vpc.frontend[0].id

#   tags = {
#     Name = "fe_private_rtb_02"
#   }
# }

# resource "aws_route_table_association" "frontend_private_rtb_ass_02" {
#   provider       = aws.fe_aws
#   subnet_id      = aws_subnet.frontend_private_subnet[1].id
#   route_table_id = aws_route_table.frontend_private_rtb_02.id
# }

# resource "aws_route_table" "frontend_private_rtb_03" {
#   vpc_id = aws_vpc.frontend[0].id

#   tags = {
#     Name = "fe_private_rtb_03"
#   }
# }

# resource "aws_route_table_association" "frontend_private_rtb_ass_03"{
#   provider       = aws.fe_aws
#   subnet_id      = aws_subnet.frontend_private_subnet[2].id
#   route_table_id = aws_route_table.frontend_private_rtb_03.id
# }

# #------------------------------------------------------------------------------
# # Backend Public Route Tables & Routes
# #------------------------------------------------------------------------------

# resource "aws_route_table" "backend_public_rtb" {
#   count                 = var.create_vpc ? 1 : 0

#   vpc_id                = aws_vpc.backend[0].id
#   depends_on            = [aws_internet_gateway.backend_vpc_igw]

#   tags = {
#      Name = "be_rtb-public" 
#      }
# }

# resource "aws_route" "backend_public_route" {
#   count                  = var.create_vpc ? 1 : 0
#   route_table_id         = aws_route_table.backend_public_rtb[0].id
#   destination_cidr_block = "0.0.0.0/0"
#   gateway_id             = aws_internet_gateway.backend_vpc_igw[0].id
# }

# resource "aws_route_table_association" "backend_rtbassoc_public" {
#   count = var.create_vpc ? 1 : 0
#   subnet_id      = element(aws_subnet.backend_public_subnet.*.id, count.index)
#   route_table_id = aws_route_table.backend_public_rtb[0].id
# }

# #------------------------------------------------------------------------------
# # Backend Private Route Tables & Routes
# #------------------------------------------------------------------------------

# resource "aws_route_table" "backend_private_rtb_01" {
#   vpc_id = aws_vpc.backend[0].id

#     route {
#     cidr_block     = "0.0.0.0/0"
#     nat_gateway_id = aws_nat_gateway.backend_nat.id
#   }
#   tags = {
#     Name = "be_private_rtb_01"
#   }
# }

# resource "aws_route_table_association" "backend_private_rtb_ass_01" {
#   subnet_id      = aws_subnet.backend_private_subnet[0].id
#   route_table_id = aws_route_table.backend_private_rtb_01.id
# }

# resource "aws_route_table" "backend_private_rtb_02" {
#   vpc_id = aws_vpc.backend[0].id

#   tags = {
#     Name = "be_private_rtb_02"
#   }
# }

# resource "aws_route_table_association" "backend_private_rtb_ass_02" {
#   subnet_id      = aws_subnet.backend_private_subnet[1].id
#   route_table_id = aws_route_table.backend_private_rtb_02.id
# }

# resource "aws_route_table" "backend_private_rtb_03" {
#   vpc_id = aws_vpc.backend[0].id

#   tags = {
#     Name = "be_private_rtb_03"
#   }
# }

# resource "aws_route_table_association" "backend_private_rtb_ass_03" {
#   subnet_id      = aws_subnet.backend_private_subnet[2].id
#   route_table_id = aws_route_table.backend_private_rtb_03.id
# }

