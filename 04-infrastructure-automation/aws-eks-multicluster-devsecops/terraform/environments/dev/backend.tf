terraform {
  backend "s3" {
    bucket       = "aws-eks-multicluster-devsecops-tfstate-122610519603-us-east-1"
    key          = "dev/cluster-01.tfstate" # file location
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

#Check after run worlflow

# aws s3 ls \
#     s3://aws-eks-multicluster-devsecops-tfstate-122610519603-us-east-1/plans/ \
#     --recursive \
#     --profile demo-microservice