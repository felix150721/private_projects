#------------------------------------------------------------------------------
# Frontend Public EC2 Instance
#------------------------------------------------------------------------------
resource "aws_instance" "fe_public_instances" {
  provider = aws.fe_aws
  # count                       = var.create_instance && length(aws_subnet.frontend_public_subnet[0]) > 0 ? 1 : 0
  ami                         = data.aws_ami.frontend_ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.fe_keypair_name
  subnet_id                   = aws_subnet.frontend_public_subnet.id
  vpc_security_group_ids      = [aws_security_group.frontend_public_sgp01.id]
  associate_public_ip_address = true

  tags = {
    Name = "frontend-public-instance-01"
  }
  user_data = <<-EOF
          #!/bin/bash
          hostnamectl set-hostname fe-bastion-host
          echo "127.0.1.1 fe-bastion-host" >> /etc/hosts
          EOF
}

#------------------------------------------------------------------------------
# Frontend Private EC2 Instance
#------------------------------------------------------------------------------
resource "aws_instance" "fe_private_instance_01" {
  provider                    = aws.fe_aws
  ami                         = data.aws_ami.frontend_ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.fe_keypair_name
  subnet_id                   = aws_subnet.frontend_private_subnet[0].id
  vpc_security_group_ids      = [aws_security_group.frontend_private_sgp01.id]
  associate_public_ip_address = false

  tags = {
    Name = "fe_private_instance_01"
  }
  user_data = <<-EOF
      #!/bin/bash
      hostnamectl set-hostname fe-instance-01
      echo "127.0.1.1 fe-instance-01" >> /etc/hosts
      EOF
}

resource "aws_instance" "fe_private_instance_02" {
  provider                    = aws.fe_aws
  ami                         = data.aws_ami.frontend_ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.fe_keypair_name
  subnet_id                   = aws_subnet.frontend_private_subnet[1].id
  vpc_security_group_ids      = [aws_security_group.frontend_private_sgp02.id]
  associate_public_ip_address = false

  tags = {
    Name = "fe_private_instance_02"
  }
  user_data = <<-EOF
      #!/bin/bash
      hostnamectl set-hostname fe-instance-02
      echo "127.0.1.1 fe-instance-02" >> /etc/hosts
      EOF
}

resource "aws_instance" "fe_private_instance_03" {
  provider                    = aws.fe_aws
  ami                         = data.aws_ami.frontend_ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.fe_keypair_name
  subnet_id                   = aws_subnet.frontend_private_subnet[2].id
  vpc_security_group_ids      = [aws_security_group.frontend_private_sgp03.id]
  associate_public_ip_address = false

  tags = {
    Name = "fe_private_instance_03"
  }
  user_data = <<-EOF
      #!/bin/bash
      hostnamectl set-hostname fe-instance-03
      echo "127.0.1.1 fe-instance-03" >> /etc/hosts
      EOF
}

############################################################################################

#------------------------------------------------------------------------------
# Backend Public EC2 Instance
#------------------------------------------------------------------------------
resource "aws_instance" "be_public_instances" {
  provider                    = aws.be_aws
  ami                         = data.aws_ami.backend_ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.be_keypair_name
  subnet_id                   = aws_subnet.backend_public_subnet.id
  vpc_security_group_ids      = [aws_security_group.backend_public_sgp01.id]
  associate_public_ip_address = true

  tags = {
    Name = "backend-public-instance-01"
  }
  user_data = <<-EOF
      #!/bin/bash
      hostnamectl set-hostname be-bastion-host
      echo "127.0.1.1 be-bastion-host" >> /etc/hosts
      EOF
}

#------------------------------------------------------------------------------
# Backend Private EC2 Instance
#------------------------------------------------------------------------------
resource "aws_instance" "be_private_instance_01" {
  provider                    = aws.be_aws
  ami                         = data.aws_ami.backend_ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.be_keypair_name
  subnet_id                   = aws_subnet.backend_private_subnet[0].id
  vpc_security_group_ids      = [aws_security_group.backend_private_sgp01.id]
  associate_public_ip_address = false

  tags = {
    Name = "be_private_instance_01"
  }
  user_data = <<-EOF
      #!/bin/bash
      hostnamectl set-hostname be-instance-01
      echo "127.0.1.1 be-instance-01" >> /etc/hosts
      EOF
}

resource "aws_instance" "be_private_instance_02" {
  provider                    = aws.be_aws
  ami                         = data.aws_ami.backend_ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.be_keypair_name
  subnet_id                   = aws_subnet.backend_private_subnet[1].id
  vpc_security_group_ids      = [aws_security_group.backend_private_sgp02.id]
  associate_public_ip_address = false

  tags = {
    Name = "be_private_instance_02"
  }
  user_data = <<-EOF
      #!/bin/bash
      hostnamectl set-hostname be-instance-02
      echo "127.0.1.1 be-instance-02" >> /etc/hosts
      EOF
}

resource "aws_instance" "be_private_instance_03" {
  provider                    = aws.be_aws
  ami                         = data.aws_ami.backend_ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.be_keypair_name
  subnet_id                   = aws_subnet.backend_private_subnet[2].id
  vpc_security_group_ids      = [aws_security_group.backend_private_sgp03.id]
  associate_public_ip_address = false

  tags = {
    Name = "be_private_instance_03"
  }
  user_data = <<-EOF
      #!/bin/bash
      hostnamectl set-hostname be-instance-03
      echo "127.0.1.1 be-instance-03" >> /etc/hosts
      EOF
}

############################################################################################