provider "aws" {
  region = "us-east-1"
  # profile = "demo-microservice" # We don't need to add profile here because our code run on GitLab CI/CD use OIDC + IAM role.
}
