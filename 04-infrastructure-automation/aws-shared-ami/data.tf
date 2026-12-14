#------------------------------------------------------------------------------
# hub data sources
#------------------------------------------------------------------------------
data "aws_region" "current_spoke02_region" {
  provider = aws.spoke02_aws
}

data "aws_caller_identity" "spoke02_caller" {
  provider = aws.spoke02_aws
}

data "aws_availability_zones" "spoke02_available_zones" {
  provider = aws.spoke02_aws
  state    = "available"
}

# data "aws_prefix_list" "hub_s3" {
#   provider = aws.hub_aws
#   name = "com.amazonaws.${var.hub_region}.s3"
# }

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
# data "aws_kms_key" "s3_default" {
#   provider = aws.spoke01_aws
#   key_id = "alias/aws/s3"
# }

#------------------------------------------------------------------------------
# AMI Data Sources
#------------------------------------------------------------------------------
# Data source to look up the AMI by name
data "aws_ami" "cloudadmin_vault_cli" {
  provider    = aws.ami_factory_aws
  most_recent = true
  owners      = ["self"] # AMIs owned by your account

  filter {
    name   = "name"
    values = ["*-ubuntu-vault-cli-*"] # Exact AMI name
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}
