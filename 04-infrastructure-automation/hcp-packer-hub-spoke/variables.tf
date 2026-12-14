######################################################
# Common Variables
######################################################
variable "s3_bucket_name" {
  description = "hcp project id"
  type        = string
  default     = "phz-ssm_session_logs"
}


######################################################
# HCP Provider Variables
######################################################

variable "hcp_project_id" {
  description = "hcp project id"
  type        = string
  default     = "b241629d-1040-43f4-8d6e-57c05b77c2ca"
}

variable "hcp_client_id" {
  description = "hcp client id"
  type        = string
  default     = ""
}

variable "hcp_client_secret" {
  description = "hcp client secret"
  type        = string
  default     = ""
}

#############################################################
# Packer Variables
#############################################################

variable "production_channel" {
  description = "Production Channel"
  default     = "production"
}

variable "staging_channel" {
  description = "Staging Channel"
  default     = "staging"
}

variable "version_to_promote_to_production_channel" {
  description = "Version To Promote"
  default     = "v4"
}

variable "production_version_fingerprint" {
  description = "HCP Packer version fingerprint to assign to production channel (e.g., 01K80B27EEM7CH46GT1Q5HP7VY)"
  type        = string
  default     = "01K80B27EEM7CH46GT1Q5HP7VY"
}

variable "staging_version_fingerprint" {
  description = "HCP Packer version fingerprint to assign to staging channel (e.g., 01K80B27EEM7CH46GT1Q5HP7VY)"
  type        = string
  default     = "01K80B27EEM7CH46GT1Q5HP7VY"
}

variable "packer_bucket_name" {
  description = "Packer Bucket Name"
  default     = "vault-ubuntu-ami"
}

# Toggle HCP usage for retrieving AMIs. When false, fallback AMIs will be used.
variable "enable_hcp" {
  description = "Enable fetching AMIs from HCP Packer (set true if HCP is configured)"
  type        = bool
  default     = false
}

# Fallback AMIs to use when HCP is disabled
variable "fallback_ami_spoke1" {
  description = "Fallback AMI ID for Spoke1 (used when enable_hcp = false)"
  type        = string
  default     = ""
}

variable "fallback_ami_spoke2" {
  description = "Fallback AMI ID for Spoke2 (used when enable_hcp = false)"
  type        = string
  default     = ""
}

#############################################################
# Log Center VPC Variables
#############################################################

variable "log_region" {
  description = "The region for log center"
  type        = string
  default     = "ap-southeast-1"
}

variable "log_aws_profile" {
  description = "The aws profile for log center"
  type        = string
  default     = "log_aws_profile"
}

variable "log_vpc_cidr" {
  description = "The aws profile for log center"
  type        = string
  default     = "10.255.0.0/16"
}


#############################################################
# Spoke1 VPC Variables
#############################################################

variable "spoke1_aws_profile" {
  description = "aws profile for local-exec - null resources."
  default     = "spoke1-admin"
}

variable "spoke1_vpc_cidr" {
  description = "The CIDR block for the spoke1 VPC."
  default     = "10.0.0.0/16"
}

variable "spoke1_private_subnet_cidr" {
  description = "The CIDR block for the spoke1 private subnets."
  default     = ["10.10.253.0/24"]
}


variable "spoke1_region" {
  description = "The region for the spoke1"
  type        = string
  default     = "ap-northeast-1"
}

#############################################################
# Spoke2 VPC Variables
#############################################################

variable "spoke2_aws_profile" {
  description = "aws profile for local-exec - null resources."
  default     = "hub-admin"
}

variable "spoke2_vpc_cidr" {
  description = "The CIDR block for the spoke2 VPC."
  default     = "192.168.0.0/16"
}

variable "spoke2_private_subnet_cidr" {
  description = "The CIDR block for the spoke2 private subnets."
  default     = ["192.168.253.0/24"]
}

variable "spoke2_region" {
  description = "The region for the HCP HVN"
  type        = string
  default     = "ap-northeast-2"
}

variable "spoke2_prefix" {
  description = "The prefix for the frontend resources."
  default     = "spoke2"
}

variable "environment" {
  description = "The environment for the frontend resources."
  default     = "dev"
}

variable "instance_type" {
  description = "Specifies the AWS instance type."
  default     = "t2.micro"
}

variable "bucket_name" {
  description = "Bucket Name"
  default     = "your-ssm-session-logs-bucket"
}

# Toggle creation of the private hosted zone (set true only if no public zone
# exists with the same name in the log account)
variable "create_private_hosted_zone" {
  description = "Create the private Route53 hosted zone for S3 in the log account"
  type        = bool
  default     = false
}