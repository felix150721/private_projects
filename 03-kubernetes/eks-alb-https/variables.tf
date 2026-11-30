# Variables for EKS cluster configuration

variable "stack_name" {
  description = "Stack name for resource naming"
  type        = string
  default     = "team-7-cluster"
}

variable "aws_region" {
  description = "AWS region for EKS cluster"
  type        = string
  default     = "ap-southeast-1"
}

variable "availability_zones" {
  description = "List of availability zones to use"
  type        = list(string)
  default     = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "192.168.0.0/16"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "team-7"
}

variable "cluster_version" {
  description = "Kubernetes version for EKS cluster"
  type        = string
  default     = "1.32"
}

# Node Group Variables

variable "node_group_name" {
  description = "Name of the EKS node group"
  type        = string
  default     = "ng-d1f76ca8"
}

variable "node_ami_type" {
  description = "AMI type for EKS worker nodes"
  type        = string
  default     = "AL2023_x86_64_STANDARD"
}

variable "node_instance_types" {
  description = "List of instance types for the node group"
  type        = list(string)
  default     = ["t3.large"]
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 2
}

variable "node_volume_size" {
  description = "Size of the EBS volume for worker nodes (in GB)"
  type        = number
  default     = 80
}

# HTTPS Configuration Variables

variable "enable_https" {
  description = "Enable HTTPS setup with ALB, ACM certificate, and Route53"
  type        = bool
  default     = false
}

variable "domain_name" {
  description = "Domain name for the application (e.g., bookinfo.yourdomain.com)"
  type        = string
  default     = "bookinfo.mini-apps.click"
}

variable "route53_zone_name" {
  description = "Route53 hosted zone name (e.g., yourdomain.com)"
  type        = string
  default     = "mini-apps.click"
}
