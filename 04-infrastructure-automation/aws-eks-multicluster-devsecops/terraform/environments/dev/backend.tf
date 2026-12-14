
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    key          = "dev/network/terraform.tfstate" #It represents the path to the state file in the S3 bucket. You can change it based on your project structure.
    bucket       = "ecommerce-tfstate-122610519603-us-east-1"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true #It represents whether to use a lock file to prevent concurrent writes to the state file.
  }
}
