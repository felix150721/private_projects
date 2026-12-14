
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS profile"
  type        = string
  default     = "default"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "ecommerce"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "gitlab_project_path" {
  description = "GitLab namespace/project"
  type        = string
}

variable "gitlab_project_id" {
  description = "Numeric GitLab project ID"
  type        = string
}

variable "gitlab_namespace_id" {
  description = "Numeric GitLab namespace ID"
  type        = string
}
