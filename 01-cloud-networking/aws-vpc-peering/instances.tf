#------------------------------------------------------------------------------
# FrontEnd Public Host
#------------------------------------------------------------------------------

resource "aws_instance" "frontend_bastion_host" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.frontend_public_keypair.key_name
  associate_public_ip_address = true
  subnet_id                   = aws_subnet.frontend_public_subnet.id
  vpc_security_group_ids      = [aws_security_group.frontend_vpc_sg.id]

  tags = {
    Name = "${var.frontend_vpc_prefix}-public-bastion-host"
  }
}

#------------------------------------------------------------------------------
# FrontEnd Private Host
#------------------------------------------------------------------------------

resource "aws_instance" "frontend_private_host" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.frontend_public_keypair.key_name
  associate_public_ip_address = false
  subnet_id                   = aws_subnet.frontend_private_subnet.id
  vpc_security_group_ids      = [aws_security_group.frontend_vpc_sg.id]

  tags = {
    Name = "${var.frontend_vpc_prefix}-private-host"
  }
}

#------------------------------------------------------------------------------
# BackEnd Public Host
#------------------------------------------------------------------------------

resource "aws_instance" "backend_bastion_public_host" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.frontend_public_keypair.key_name
  associate_public_ip_address = true
  subnet_id                   = aws_subnet.backend_public_subnet.id
  vpc_security_group_ids      = [aws_security_group.backend_vpc_sg.id]

  tags = {
    Name = "${var.backend_vpc_prefix}-public-bastion-host"
  }
}

#------------------------------------------------------------------------------
# BackEnd Private Host
#------------------------------------------------------------------------------

resource "aws_instance" "backend_private_host" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.frontend_public_keypair.key_name
  associate_public_ip_address = false
  subnet_id                   = aws_subnet.backend_private_subnet.id
  vpc_security_group_ids      = [aws_security_group.backend_vpc_sg.id]

  tags = {
    Name = "${var.backend_vpc_prefix}-private-host"
  }
}

###########################################################################################################
# resource "aws_instance" "frontend_bastion_publicc_host" {
#   count                       = length(aws_subnet.frontend_public_subnet)
#   ami                         = data.aws_ami.ubuntu.id
#   instance_type               = var.instance_type
#   key_name                    = aws_key_pair.frontend_public_keypair.key_name
#   associate_public_ip_address = true
#   subnet_id                   = aws_subnet.frontend_public_subnet[count.index].id
#   vpc_security_group_ids      = [aws_security_group.frontend_sg.id]

#   tags = {
#     Name       = "${var.frontend_vpc_prefix}-public-bastion-host"
#   }
# }

# resource "aws_instance" "frontend_private_host" {
#   count                       = length(aws_subnet.frontend_private_subnet)
#   ami                         = data.aws_ami.ubuntu.id
#   instance_type               = var.instance_type
#   key_name                    = aws_key_pair.frontend_public_keypair.key_name
#   associate_public_ip_address = false
#   subnet_id                   = aws_subnet.frontend_private_subnet[count.index].id
#   vpc_security_group_ids      = [aws_security_group.frontend_sg.id]

#   tags = {
#     Name       = "${var.frontend_vpc_prefix}-private-host"
#   }
# }
###############################################################################