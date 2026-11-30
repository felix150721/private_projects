#common variables
variable "create_vpc" {
  description = "whether create vpc or not"
  type        = bool
  default     = false
}

variable "instance_type" {
  description = "your instance type"
  type        = string
  default     = "t2.micro"
}

variable "ami_region" {
  description = "the region for spoke 01"
  type        = string
  default     = "ap-southeast-1"
}


variable "ami_id" {
  description = "AMI ID"
  type        = string
  default     = ""
}


# Spoke01 variables
variable "spoke01_region" {
  description = "the region for spoke 01"
  type        = string
  default     = "ap-northeast-1"

}

variable "spoke01-profile" {
  description = "the region for spoke 01"
  type        = string
  default     = "your-profile"

}

variable "spoke01-vpc-cidr" {
  description = "the vpc cidr for spoke 01"
  type        = string
  default     = "10.90.0.0/16"

}

# spoke02 variables
variable "spoke02_region" {
  description = "the region for spoke02"
  type        = string
  default     = "ap-northeast-2"

}

variable "spoke02-profile" {
  description = "the region for spoke 01"
  type        = string
  default     = "your-profile"

}

variable "spoke02-vpc-cidr" {
  description = "the vpc cidr for spoke02 vpc"
  type        = string
  default     = "10.80.0.0/16"

}

variable "spoker01_aws_account" {
  description = "spoke01 aws account"
  type        = string
  default     = ""
  
}