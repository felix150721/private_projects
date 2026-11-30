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

data "aws_prefix_list" "s3" {
  name   = "com.amazonaws.${var.region}.s3"
}

#------------------------------------------------------------------------------
# AWS KMS Key - Default S3 Key
#------------------------------------------------------------------------------
data "aws_kms_key" "s3_default" {
  key_id = "alias/aws/s3"
}

# Get the latest custom Ubuntu Vault AMI built by Packer
data "aws_ami" "custom_ubuntu_vault" {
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