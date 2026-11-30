variable "peering-cidr" {
  description = "VPC for peering connection"
  type        = string
  default     = "10.30.0.0/16"
}

variable "instance_type" {
  description = "Specifies the AWS instance type."
  default     = "t2.micro"
}
variable "region" {
  description = "The region for the HCP HVN"
  type        = string
  default     = "ap-southeast-1"
}

variable "aws_account" {
  description = "Describe your aws account id"
  type        = string
  default     = ""

}