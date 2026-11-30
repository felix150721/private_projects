#############################################################
# IAM Role for Session Manager
#############################################################

# IAM Role for EC2 instances to access Session Manager
resource "aws_iam_role" "ssm_role" {
  name = "${var.frontend_prefix}-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "${var.frontend_prefix}-ssm-role"
    environment = var.frontend_environment
  }
}

# Attach AWS managed policy for Session Manager
resource "aws_iam_role_policy_attachment" "session_manager_policy" {
  role       = aws_iam_role.ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance profile for EC2 instances
resource "aws_iam_instance_profile" "ssm_profile" {
  name = "${var.frontend_prefix}-ssm-profile"
  role = aws_iam_role.ssm_role.name

  tags = {
    Name        = "${var.frontend_prefix}-session-manager-profile"
    environment = var.frontend_environment
  }
}


#############################################################
# Security Group for Session Manager
#############################################################

resource "aws_security_group" "session_manager_sg" {
  name        = "${var.frontend_prefix}-session-manager-sg"
  description = "For estiblishment for Session Manager connection"
  vpc_id      = aws_vpc.frontend.id

  tags = {
    Name        = "${var.frontend_prefix}-session-manager-sg"
    environment = var.frontend_environment
  }
}


# Egress rule for all outbound traffic (AWS Public SSM endpoints via NAT Gateway)
resource "aws_vpc_security_group_egress_rule" "session_manager_https_egress" {
  security_group_id = aws_security_group.session_manager_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  description       = "Allow outbound HTTPS traffic through NAT GW"
  tags = {
    Name        = "${var.frontend_prefix}-session-manager-https-egress"
    environment = var.frontend_environment
  }
}

# Egress rule for all outbound traffic (AWS Public SSM endpoints via NAT Gateway)
# resource "aws_vpc_security_group_egress_rule" "session_manager_dns_egress" {
#   security_group_id = aws_security_group.session_manager_sg.id
#   cidr_ipv4         = "0.0.0.0/0"
#   ip_protocol       = "53"
#   description       = "Allow outbound DNS traffic through NAT GW"

#   tags = {
#     Name        = "${var.frontend_prefix}-session-manager-dns-egress"
#     environment = var.frontend_environment
#   }
# }

