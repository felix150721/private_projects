# IAM Role for EC2
resource "aws_iam_role" "ec2_role" {
  name = "required-role-ec2"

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
    Name = "ec2-role"
  }
}

# Custom IAM policy for S3 access
resource "aws_iam_role_policy" "s3_access" {
  name = "s3-access-policy"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = [
          "arn:aws:s3:::*/*",
          "arn:aws:s3:::*"
        ]
      }
    ]
  })
}

# Attach policies to the role
resource "aws_iam_role_policy_attachment" "ec2_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# Attach SSM policy for Session Manager access
resource "aws_iam_role_policy_attachment" "ssm_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance Profile
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2-awscli-profile"
  role = aws_iam_role.ec2_role.name
}

# Security Group for EC2 
resource "aws_security_group" "ec2_sg" {
  name        = "ec2-awscli-sg"
  description = "Security group for EC2 instance without internet"
  vpc_id      = aws_vpc.peering-vpc.id

  # Allow HTTPS to VPC endpoints (for Interface endpoints)
  egress {
    description = "HTTPS to VPC endpoints"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.peering-cidr]
  }

  # Allow ALL outbound traffic for S3 Gateway endpoint
  egress {
    description     = "Allow S3 access via Gateway endpoint"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    prefix_list_ids = [aws_vpc_endpoint.s3-main.prefix_list_id]
  }

  tags = {
    Name = "ec2-s3-access-sg"
  }
}

# Egress rule for outbound traffic to hcp_vault access
resource "aws_vpc_security_group_egress_rule" "hvn_peering_vault_sg" {
  
  security_group_id = aws_security_group.ec2_sg.id
  cidr_ipv4         = "172.25.16.0/20"
  from_port         = 8200
  to_port           = 8200
  ip_protocol       = "tcp"
  description       = "Allow outbound to Vault cluster"

  tags = {
    Name        = "https_over_vpc_peering"
    environment = "vault-cluster-access-https"
  }
}

#----------------------------------
# Egress rule for ICMP (Ping) to HVN
#----------------------------------
resource "aws_vpc_security_group_egress_rule" "hvn_icmp_egress" {
  security_group_id = aws_security_group.ec2_sg.id
  cidr_ipv4         = "172.25.16.0/20"   
  ip_protocol       = "icmp"
  from_port         = -1                 
  to_port           = -1
  description       = "Allow outbound ICMP to HCP_HVN network"

  tags = {
    Name        = "vpc-hvn-icmp-egress"
    Environment = "vault-cluster-access-ping"
  }
}


# #############################################################
# # SSM Private Instance 01
# #############################################################

resource "aws_instance" "ssm_private_instance" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private-subnet.id
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = false
  user_data                   = file("${path.module}/user-data.sh")

  tags = {
    Name = "private-instance"
  }
}
