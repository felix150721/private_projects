terraform {
  required_version = ">= 1.12"
  required_providers {
    hcp = {
      source  = "hashicorp/hcp"
      version = "~> 0.110.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0"
    }
  }
}
