#------------------------------------------------------------------------------
# Frontend Account Data Sources
#------------------------------------------------------------------------------
data "aws_region" "current_frontend" {
  provider = aws.fe_aws
}

data "aws_caller_identity" "current_frontend" {
  provider = aws.fe_aws
}

data "aws_availability_zones" "available_frontend" {
  provider = aws.fe_aws
  state    = "available"
}

#------------------------------------------------------------------------------
# Backend Account Data Sources
#------------------------------------------------------------------------------
data "aws_region" "current_backend" {
  provider = aws.be_aws
}

data "aws_caller_identity" "current_backend" {
  provider = aws.be_aws
}

data "aws_availability_zones" "available_backend" {
  provider = aws.be_aws
  state    = "available"
}

#------------------------------------------------------------------------------
# AMI Data Sources
#------------------------------------------------------------------------------
data "aws_ami" "frontend_ubuntu" {
  provider    = aws.fe_aws
  most_recent = true
  
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
  
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  
  owners = ["099720109477"] # Canonical
}

data "aws_ami" "backend_ubuntu" {
  provider    = aws.be_aws
  most_recent = true
  
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
  
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  
  owners = ["099720109477"] # Canonical
}