variable "region" {
  description = "The region where the resources are created."
  default     = "ap-southeast-1"
}

variable "frontend_cidr" {
  description = "frontend cidr block"
  default     = ""
}

variable "backend_cidr" {
  description = "backend cidr block"
  default     = ""
}

variable "frontend_vpc_prefix" {
  description = "This prefix will be included in the name of most resources."
  default     = "frontend"
}
variable "frontend_address_space" {
  description = "The address space that is used by the virtual network. You can supply more than one address space. Changing this forces a new resource to be created."
  default     = ""
}

variable "backend_vpc_prefix" {
  description = "This prefix will be included in the name of most resources."
  default     = "backend"
}


variable "backend_address_space" {
  description = "The address space that is used by the virtual network. You can supply more than one address space. Changing this forces a new resource to be created."
  default     = "172.16.0.0/16"
}

variable "environment" {
  default     = "Production"
  description = "target environment"
}

variable "frontend_public_subnet_prefix" {
  description = "List of public subnet CIDR ranges to create in VPC."
  default     = "10.10.20.0/24"
}

variable "frontend_private_subnet_prefix" {
  description = "List of private subnet CIDR ranges to create in VPC."
  default     = "10.10.30.0/24"
}


variable "backend_public_subnet_prefix" {
  description = "List of public subnet CIDR ranges to create in VPC."
  default     = "172.16.20.0/24"
}


variable "backend_private_subnet_prefix" {
  description = "List of private subnet CIDR ranges to create in VPC."
  default     = "172.16.10.0/24"
}



variable "instance_type" {
  description = "Specifies the AWS instance type."
  default     = "t2.micro"
}

variable "department" {
  default     = "devops"
  description = "department"
}

variable "aws_vpc_keypair" {

  default     = "aws-vpc-keypair"
  description = "Key pair for SSH"
}
