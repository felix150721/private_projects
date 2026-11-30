#------------------------------------------------------------------------------
# AWS Region
#------------------------------------------------------------------------------
data "aws_region" "current" {}

#------------------------------------------------------------------------------
# AWS Caller Identity
#------------------------------------------------------------------------------
data "aws_caller_identity" "current" {}

#------------------------------------------------------------------------------
# AWS Availability Zones
#------------------------------------------------------------------------------
data "aws_availability_zones" "available" {
  state = "available"
}

# Get the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}