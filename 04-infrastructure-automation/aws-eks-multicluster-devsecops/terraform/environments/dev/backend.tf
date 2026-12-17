terraform {
  backend "s3" {
    bucket       = "aws-eks-multicluster-devsecops-tfstate-122610519603-us-east-1"
    key          = "dev/cluster-01.tfstate" # file location
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
