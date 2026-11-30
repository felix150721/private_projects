terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.9.0"
    }
  }
}

provider "aws" {
  profile = "terrafor_acces"
  region  = "ap-southeast-1"
}