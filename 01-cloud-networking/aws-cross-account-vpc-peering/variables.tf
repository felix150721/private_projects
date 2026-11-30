# common variables
variable "create_vpc" {
  type        = bool
  description = "Whether to create VPC"
  default     = false
}

variable "create_instance" {
  type        = bool
  description = "Whether to create instance"
  default     = false
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t2.micro"
}

variable "ec2_keypair_name" {
  type        = string
  description = "ssh keypair for ec2"
  default     = "key-ssh"
}

# frontend variables
variable "fe_region" {
  type        = string
  description = "This is for frontend region"
  default     = ""

}

variable "fe_keypair_name" {
  type = string
  description = "Frontend SSH keypair"
  default = ""
  
}

variable "frontend_vpc_cidr" {
  type        = string
  description = "Frontend VPC CIDR block"
  default     = ""

}

variable "fe_pv_sgp01" {
  description = "frotend private security group - 1"
  type        = string
  default     = ""

}

variable "fe_pv_sgp02" {
  description = "frotend private security group - 2"
  type        = string
  default     = ""

}

variable "fe_pv_sgp03" {
  description = "frotend private security group - 3"
  type        = string
  default     = ""

}

# backend variables
variable "be_region" {
  type        = string
  description = "This is for backend region"
  default     = ""

}

variable "be_keypair_name" {
  type = string
  description = "backend SSH keypair"
  default = ""
  
}

variable "backend_vpc_cidr" {
  type        = string
  description = "Backend VPC CIDR block"
  default     = ""

}

variable "be_pv_sgp01" {
  description = "backend private security group - 1"
  type        = string
  default     = ""

}

variable "be_pv_sgp02" {
  description = "backend private security group - 2"
  type        = string
  default     = ""

}

variable "be_pv_sgp03" {
  description = "backend private security group - 3"
  type        = string
  default     = ""

}
