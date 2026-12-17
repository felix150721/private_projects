variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}

variable "aws_account_id" {
  description = "Target AWS account ID"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "cluster_name" {
  type = string
}

variable "public_access_cidrs" {
  type = list(string)
}

variable "admin_principal_arn" {
  type = string
}

variable "deploy_role_arn" {
  type = string
}

