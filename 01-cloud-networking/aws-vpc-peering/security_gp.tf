#------------------------------------------------------------------------------
# FrontEnd_VPC Security Group
#------------------------------------------------------------------------------

resource "aws_security_group" "frontend_vpc_sg" {
  name = "${var.frontend_vpc_prefix}-security-group"

  vpc_id = aws_vpc.frontend.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP Ping"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [aws_vpc.backend.cidr_block]
  }

  egress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    cidr_blocks     = ["0.0.0.0/0"]
    prefix_list_ids = []
  }

  tags = {
    Name = "${var.frontend_vpc_prefix}-security-group"
  }
}

#------------------------------------------------------------------------------
# BackEnd_VPC Security Group
#------------------------------------------------------------------------------

resource "aws_security_group" "backend_vpc_sg" {
  name = "${var.backend_vpc_prefix}-security-group"

  vpc_id = aws_vpc.backend.id

  ingress {
    description = "Allow SSh Access to Bastion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP Ping"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [aws_vpc.frontend.cidr_block]
  }

  egress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    cidr_blocks     = ["0.0.0.0/0"]
    prefix_list_ids = []
  }

  tags = {
    Name = "${var.backend_vpc_prefix}-security-group"
  }
}
