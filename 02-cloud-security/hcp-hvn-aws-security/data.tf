#------------------------------------------------------------------------------
# hub data sources
#------------------------------------------------------------------------------
data "aws_region" "current_hub_region" {
  provider = aws.hub_aws
}

data "aws_caller_identity" "hub_caller" {
  provider = aws.hub_aws
}

data "aws_availability_zones" "hub_available_zones" {
  provider = aws.hub_aws
  state    = "available"
}

data "aws_prefix_list" "hub_s3" {
  provider = aws.hub_aws
  name = "com.amazonaws.${var.hub_region}.s3"
}

#------------------------------------------------------------------------------
# spoke01 data sources
#------------------------------------------------------------------------------
data "aws_region" "current_spoke01_region" {
  provider = aws.spoke01_aws
}

data "aws_caller_identity" "spoke01_caller" {
  provider = aws.spoke01_aws
}

data "aws_availability_zones" "spoke01_available_zones" {
  provider = aws.spoke01_aws
  state    = "available"
}

data "aws_prefix_list" "spoke01_s3" {
  provider = aws.spoke01_aws
  name = "com.amazonaws.${var.spoke01_region}.s3"
}

#------------------------------------------------------------------------------
# AWS KMS Key - Default S3 Key
#------------------------------------------------------------------------------
data "aws_kms_key" "s3_default" {
  provider = aws.spoke01_aws
  key_id = "alias/aws/s3"
}

#------------------------------------------------------------------------------
# AMI Data Sources
#------------------------------------------------------------------------------
data "aws_ami" "custom_ubuntu_vault" {
  provider    = aws.spoke01_aws
  most_recent = true
  owners      = ["self"] # Use "self" to find AMIs owned by your account

  filter {
    name   = "name"
    values = ["*-ubuntu-vault-cli-*"] # Pattern matches the Packer ami_name
  }

  filter {
    name   = "tag:VaultVersion"
    values = ["*"] # Or specify a specific version
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}