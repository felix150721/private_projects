variable "vpc_cidr" {
  description = "The CIDR block for the SSM VPC."
  default     = "10.90.0.0/16"
  type        = string
}

variable "region" {
  description = "The CIDR block for the SSM VPC."
  default     = "ap-southeast-1"
  type        = string
}

variable "instance_type" {
  description = "your ec2 instance type"
  default     = "t2.micro"
  type        = string
}