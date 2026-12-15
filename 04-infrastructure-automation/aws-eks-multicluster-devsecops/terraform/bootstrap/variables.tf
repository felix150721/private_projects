# AWS configuration

variable "aws_region" {
  description = "AWS region for infrastructure deployment"
  type        = string
}

variable "aws_profile" {
  description = "Local AWS CLI profile for bootstrap authentication"
  type        = string
}

variable "aws_account_id" {
  description = "Target AWS account ID"
  type        = string
}


# Project configuration

variable "project_name" {
  description = "Name of the infrastructure project"
  type        = string
}

variable "environment" {
  description = "Infrastructure deployment environment"
  type        = string
}


# GitHub configuration

variable "github_owner" {
  description = "GitHub repository owner"
  type        = string
}

variable "github_repository" {
  description = "GitHub repository name"
  type        = string
}

variable "github_branch" {
  description = "GitHub branch authorized to assume AWS IAM roles"
  type        = string
}


# EKS configuration

variable "eks_cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}


# ECR configuration

variable "ecr_prefix" {
  description = "Repository prefix for microservice container images"
  type        = string
}

variable "ecr_repositories" {
  description = "List of microservice ECR repositories"
  type        = set(string)
}

variable "github_owner_id" {
  description = "Immutable GitHub repository owner ID"
  type        = string
}

variable "github_repository_id" {
  description = "Immutable GitHub repository ID"
  type        = string
}