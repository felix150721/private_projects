# ########################################################################################
# # Frontend Public Security Group
# ########################################################################################

resource "aws_security_group" "frontend_public_sgp01" {
  provider = aws.fe_aws
  name     = "fe_public_security_group_01"
  vpc_id   = aws_vpc.frontend[0].id

  tags = {
    Name = "fe_public_sgp_01"
  }
}

resource "aws_vpc_security_group_ingress_rule" "fe_public_sgp_01_allow_ssh" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_public_sgp01.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "fe_public_sgp_01_allow_icmp" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_public_sgp01.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 8
  ip_protocol       = "icmp"
  to_port           = 0
}

resource "aws_vpc_security_group_egress_rule" "fe_public_sgp_01_allow_all" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_public_sgp01.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

########################################################################################
# Frontend Private Security Group
########################################################################################

### Frontend Private Security Group --- 01 ####

resource "aws_security_group" "frontend_private_sgp01" {
  provider = aws.fe_aws
  name     = "fe_private_security_group_01"
  vpc_id   = aws_vpc.frontend[0].id

  tags = {
    Name = "fe_private_sg_01"
  }
}

resource "aws_vpc_security_group_ingress_rule" "fe_private_sgp_01_allow_ssh" {
  provider                     = aws.fe_aws
  security_group_id            = aws_security_group.frontend_private_sgp01.id
  referenced_security_group_id = aws_security_group.frontend_public_sgp01.id
  from_port                    = 22
  ip_protocol                  = "tcp"
  to_port                      = 22
}

resource "aws_vpc_security_group_ingress_rule" "fe_private_sgp_01_allow_icmp" {
  provider                     = aws.fe_aws
  security_group_id            = aws_security_group.frontend_private_sgp01.id
  referenced_security_group_id = aws_security_group.frontend_public_sgp01.id
  from_port                    = 8
  ip_protocol                  = "icmp"
  to_port                      = 0
}

resource "aws_vpc_security_group_egress_rule" "fe_private_sgp_01_allow_all" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_private_sgp01.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

### Frontend Private Security Group - 02 ####

resource "aws_security_group" "frontend_private_sgp02" {
  provider = aws.fe_aws
  name     = "fe_private_security_group_02"
  vpc_id   = aws_vpc.frontend[0].id

  tags = {
    Name = "fe_private_sgp_02"
  }
}

resource "aws_vpc_security_group_ingress_rule" "fe_private_sgp_02_allow_ssh_1" {
  provider                     = aws.fe_aws
  security_group_id            = aws_security_group.frontend_private_sgp02.id
  referenced_security_group_id = aws_security_group.frontend_private_sgp01.id
  from_port                    = 22
  ip_protocol                  = "tcp"
  to_port                      = 22
}

resource "aws_vpc_security_group_ingress_rule" "fe_private_sgp_02_allow_ssh_2" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_private_sgp02.id
  cidr_ipv4         = "${aws_instance.be_private_instance_02.private_ip}/32"
  # referenced_security_group_id = aws_security_group.backend_private_sgp02.id #Not allowed different VPC
  from_port   = 22
  ip_protocol = "tcp"
  to_port     = 22
}

resource "aws_vpc_security_group_ingress_rule" "fe_private_sgp_02_allow_icmp_1" {
  provider                     = aws.fe_aws
  security_group_id            = aws_security_group.frontend_private_sgp02.id
  referenced_security_group_id = aws_security_group.frontend_private_sgp01.id
  from_port                    = 8
  ip_protocol                  = "icmp"
  to_port                      = 0
}

resource "aws_vpc_security_group_ingress_rule" "fe_private_sgp_02_allow_icmp_2" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_private_sgp02.id
  # referenced_security_group_id = aws_security_group.backend_private_sgp02.id
  cidr_ipv4   = "${aws_instance.be_private_instance_02.private_ip}/32"
  from_port   = 8
  ip_protocol = "icmp"
  to_port     = 0
}

resource "aws_vpc_security_group_egress_rule" "fe_private_sgp_02_allow_ping_to_be_ec2" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_private_sgp02.id
  # referenced_security_group_id = aws_security_group.frontend_private_sgp01.id
  cidr_ipv4   = "${aws_instance.be_private_instance_02.private_ip}/32"
  from_port   = 8
  ip_protocol = "icmp"
  to_port     = 0
}

resource "aws_vpc_security_group_egress_rule" "fe_private_sgp_02_allow_ssh_to_be_ec2" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_private_sgp02.id
  # referenced_security_group_id = aws_security_group.frontend_private_sgp01.id
  cidr_ipv4   = "${aws_instance.be_private_instance_02.private_ip}/32"
  from_port   = 22
  ip_protocol = "tcp"
  to_port     = 22
}

### Frontend Private Security Group - 03 ####

resource "aws_security_group" "frontend_private_sgp03" {
  provider = aws.fe_aws
  name     = "fe_private_security_group_03"
  vpc_id   = aws_vpc.frontend[0].id

  tags = {
    Name = "fe_private_sgp_03"
  }
}


# for_each = toset([
#   "aws_security_group.frontend_private_sgp01.id",
#   "aws_security_group.backend_private_sgp03.id"
# ])

resource "aws_vpc_security_group_ingress_rule" "fe_private_sgp_03_allow_ssh_1" {
  provider                     = aws.fe_aws
  security_group_id            = aws_security_group.frontend_private_sgp03.id
  referenced_security_group_id = aws_security_group.frontend_private_sgp01.id
  from_port                    = 22
  ip_protocol                  = "tcp"
  to_port                      = 22
}

resource "aws_vpc_security_group_ingress_rule" "fe_private_sgp_03_allow_ssh_2" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_private_sgp03.id
  cidr_ipv4         = "${aws_instance.be_private_instance_03.private_ip}/32"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}


# for_each = toset([
#   "aws_security_group.frontend_private_sgp01.id",
#   "aws_security_group.backend_private_sgp03.id"
# ])

resource "aws_vpc_security_group_ingress_rule" "fe_private_sgp_03_allow_icmp_1" {
  provider                     = aws.fe_aws
  security_group_id            = aws_security_group.frontend_private_sgp03.id
  referenced_security_group_id = aws_security_group.frontend_private_sgp01.id
  from_port                    = 8
  ip_protocol                  = "icmp"
  to_port                      = 0
}

resource "aws_vpc_security_group_ingress_rule" "fe_private_sgp_03_allow_icmp_2" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_private_sgp03.id
  cidr_ipv4         = "${aws_instance.be_private_instance_03.private_ip}/32"
  from_port         = 8
  ip_protocol       = "icmp"
  to_port           = 0
}

resource "aws_vpc_security_group_egress_rule" "fe_private_sgp_03_allow_ping_to_be_ec2" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_private_sgp03.id
  # referenced_security_group_id = aws_security_group.frontend_private_sgp01.id
  cidr_ipv4   = "${aws_instance.be_private_instance_03.private_ip}/32"
  from_port   = 8
  ip_protocol = "icmp"
  to_port     = 0
}

resource "aws_vpc_security_group_egress_rule" "fe_private_sgp_03_allow_ssh_to_be_ec2" {
  provider          = aws.fe_aws
  security_group_id = aws_security_group.frontend_private_sgp03.id
  # referenced_security_group_id = aws_security_group.frontend_private_sgp01.id
  cidr_ipv4   = "${aws_instance.be_private_instance_03.private_ip}/32"
  from_port   = 22
  ip_protocol = "tcp"
  to_port     = 22
}

########################################################################################
# Backend Public Security Group
########################################################################################
resource "aws_security_group" "backend_public_sgp01" {
  provider           = aws.be_aws
  name   = "be_public_security_group_01"
  vpc_id = aws_vpc.backend[0].id

  tags = {
    Name = "be_public_sgp_01"
  }
}

resource "aws_vpc_security_group_ingress_rule" "be_public_sg_01_allow_ssh" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_public_sgp01.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "be_public_sg_01_allow_icmp" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_public_sgp01.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 8
  ip_protocol       = "icmp"
  to_port           = 0
}

resource "aws_vpc_security_group_egress_rule" "fe_public_sg_01_allow_all" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_public_sgp01.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

########################################################################################
# Backend Private Security Group
########################################################################################

### Backend Private Security Group --- 01 ####

resource "aws_security_group" "backend_private_sgp01" {
  provider          = aws.be_aws
  name   = "be_private_security_group_01"
  vpc_id = aws_vpc.backend[0].id

  tags = {
    Name = "be_private_sgp_01"
  }
}

resource "aws_vpc_security_group_ingress_rule" "be_private_sg_01_allow_ssh" {
  provider          = aws.be_aws
  security_group_id            = aws_security_group.backend_private_sgp01.id
  referenced_security_group_id = aws_security_group.backend_public_sgp01.id
  from_port                    = 22
  ip_protocol                  = "tcp"
  to_port                      = 22
}

resource "aws_vpc_security_group_ingress_rule" "be_private_sg_01_allow_icmp" {
  provider          = aws.be_aws
  security_group_id            = aws_security_group.backend_private_sgp01.id
  referenced_security_group_id = aws_security_group.backend_public_sgp01.id
  from_port                    = 8
  ip_protocol                  = "icmp"
  to_port                      = 0
}

resource "aws_vpc_security_group_egress_rule" "be_private_sg_01_allow_all" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_private_sgp01.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

### Backend Private Security Group --- 02 ####

resource "aws_security_group" "backend_private_sgp02" {
  provider          = aws.be_aws
  name   = "be_private_security_group_02"
  vpc_id = aws_vpc.backend[0].id

  tags = {
    Name = "be_private_sg_02"
  }
}


# for_each = {
#   test-1 = aws_security_group.frontend_private_sgp02.id
#   test-2 = aws_security_group.backend_private_sgp01.id
# }

resource "aws_vpc_security_group_ingress_rule" "be_private_sgp_02_allow_ssh_1" {
  provider          = aws.be_aws
  security_group_id            = aws_security_group.backend_private_sgp02.id
  referenced_security_group_id = aws_security_group.backend_private_sgp01.id
  from_port                    = 22
  ip_protocol                  = "tcp"
  to_port                      = 22
}

resource "aws_vpc_security_group_ingress_rule" "be_private_sgp_02_allow_ssh_2" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_private_sgp02.id
  # referenced_security_group_id = aws_security_group.backend_private_sgp01.id
  cidr_ipv4   = "${aws_instance.fe_private_instance_02.private_ip}/32"
  from_port   = 22
  ip_protocol = "tcp"
  to_port     = 22
}

# for_each = toset([
#   "aws_security_group.frontend_private_sgp02.id",
#   "aws_security_group.backend_private_sgp01.id"
# ])

resource "aws_vpc_security_group_ingress_rule" "be_private_sgp_02_allow_icmp_1" {
  provider          = aws.be_aws
  security_group_id            = aws_security_group.backend_private_sgp02.id
  referenced_security_group_id = aws_security_group.backend_private_sgp01.id
  from_port                    = 8
  ip_protocol                  = "icmp"
  to_port                      = 0
}

resource "aws_vpc_security_group_ingress_rule" "be_private_sgp_02_allow_icmp_2" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_private_sgp02.id
  # referenced_security_group_id = "aws_security_group.backend_private_sgp01.id"
  cidr_ipv4   = "${aws_instance.fe_private_instance_02.private_ip}/32"
  from_port   = 8
  ip_protocol = "icmp"
  to_port     = 0
}

resource "aws_vpc_security_group_egress_rule" "be_private_sg_02_allow_ssh" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_private_sgp02.id
  cidr_ipv4         = "${aws_instance.fe_private_instance_02.private_ip}/32"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "be_private_sg_02_allow_icmp" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_private_sgp02.id
  cidr_ipv4         = "${aws_instance.fe_private_instance_02.private_ip}/32"
  from_port         = 8
  ip_protocol       = "icmp"
  to_port           = 0
}


### Backend Private Security Group --- 03 ####

resource "aws_security_group" "backend_private_sgp03" {
  provider          = aws.be_aws
  name   = "be_private_security_group_03"
  vpc_id = aws_vpc.backend[0].id

  tags = {
    Name = "be_private_sg_03"
  }
}


# for_each = toset([
#   "aws_security_group.frontend_private_sgp03.id",
#   "aws_security_group.backend_private_sgp01.id"
# ])

resource "aws_vpc_security_group_ingress_rule" "be_private_sgp_03_allow_ssh_1" {
  provider          = aws.be_aws
  security_group_id            = aws_security_group.backend_private_sgp03.id
  referenced_security_group_id = aws_security_group.backend_private_sgp01.id
  from_port                    = 22
  ip_protocol                  = "tcp"
  to_port                      = 22
}

resource "aws_vpc_security_group_ingress_rule" "be_private_sgp_03_allow_ssh_2" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_private_sgp03.id
  # referenced_security_group_id = aws_security_group.backend_private_sgp01.id
  cidr_ipv4   = "${aws_instance.fe_private_instance_03.private_ip}/32"
  from_port   = 22
  ip_protocol = "tcp"
  to_port     = 22
}


# for_each = toset([
#   "aws_security_group.frontend_private_sgp03.id",
#   "aws_security_group.backend_private_sgp01.id"
# ])

resource "aws_vpc_security_group_ingress_rule" "be_private_sgp_03_allow_icmp_1" {
  provider          = aws.be_aws
  security_group_id            = aws_security_group.backend_private_sgp03.id
  referenced_security_group_id = aws_security_group.backend_private_sgp01.id
  from_port                    = 8
  ip_protocol                  = "icmp"
  to_port                      = 0
}

resource "aws_vpc_security_group_ingress_rule" "be_private_sgp_03_allow_icmp_2" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_private_sgp03.id
  # referenced_security_group_id = aws_security_group.backend_private_sgp01.id
  cidr_ipv4   = "${aws_instance.fe_private_instance_03.private_ip}/32"
  from_port   = 8
  ip_protocol = "icmp"
  to_port     = 0
}

resource "aws_vpc_security_group_egress_rule" "be_private_sgp_03_allow_ssh" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_private_sgp03.id
  cidr_ipv4         = "${aws_instance.fe_private_instance_03.private_ip}/32"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "be_private_sgp_03_allow_icmp" {
  provider          = aws.be_aws
  security_group_id = aws_security_group.backend_private_sgp03.id
  cidr_ipv4         = "${aws_instance.fe_private_instance_03.private_ip}/32"
  from_port         = 8
  ip_protocol       = "icmp"
  to_port           = 0
}
