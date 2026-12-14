######################################################
# AWS Packer Build Variables
######################################################

# General Configuration
variable "owner" {
  type        = string
  description = "Owner tag to which the artifacts belong"
  default     = "robot"
}

variable "aws_instance_type" {
  type        = string
  description = "Instance type for building the AMI"
  default     = "t2.small"
}

variable "ami_owner_id" {
  type        = string
  description = "AWS Account ID that owns the base AMI (099720109477 = Canonical for Ubuntu)"
  default     = "099720109477"
}

variable "vault_version" {
  type        = string
  description = "Version of Vault CLI to install"
  default     = "1.19.10+ent"
}

######################################################
# HCP Packer Configuration
######################################################

# Add HCP-specific variables here as needed

######################################################
# Spoke 1 Configuration
######################################################

variable "spoke1_aws_profile" {
  type        = string
  description = "AWS CLI profile to use for Spoke 1"
  default     = ""
}

variable "spoke1_aws_region" {
  type        = string
  description = "AWS region for Spoke 1 image deployment"
  default     = "ap-northeast-1"
}

variable "spoke1_aws_account" {
  type        = string
  description = "AWS Account ID for Spoke 1"
  default     = ""
}

######################################################
# Spoke 2 Configuration
######################################################

variable "spoke2_aws_profile" {
  type        = string
  description = "AWS CLI profile to use for Spoke 2"
  default     = ""
}

variable "spoke2_aws_region" {
  type        = string
  description = "AWS region for Spoke 2 image deployment"
  default     = "ap-northeast-2"
}

variable "spoke2_aws_account" {
  type        = string
  description = "AWS Account ID for Spoke 2"
  default     = ""
}