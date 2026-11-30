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

# Spoke01 variables
variable "spoke01_region" {
  description = "the region for spoke 01"
  type        = string
  default     = "ap-southeast-1"

}

variable "spoke01-vpc-cidr" {
  description = "the vpc cidr for spoke 01"
  type        = string
  default     = "10.90.0.0/16"

}

# HUB variables
variable "hub_region" {
  description = "the region for hub"
  type        = string
  default     = "ap-southeast-1"

}

variable "hub-vpc-cidr" {
  description = "the vpc cidr for hub vpc"
  type        = string
  default     = "10.80.0.0/16"

}

variable "spoker01_aws_account" {
  description = "spoke01 aws account"
  type        = string
  default     = ""
  
}