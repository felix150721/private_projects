variable "cluster_name" {
  type = string
}

variable "cluster_role_arn" {
  type = string
}

variable "node_role_arn" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "public_access_cidrs" {
  type = list(string)
}

variable "instance_types" {
  type = list(string)
}

variable "admin_principal_arn" {
  type = string
}

variable "deploy_role_arn" {
  type = string
}
