Phase-3 . Build Amazon ECR with Terraform

The key goal is to reuse everything we completed in Phases 1 and 2 without recreating the VPC or changing the existing S3 state backend.
Our shopping application will eventually use these repositories:

ECR repository	                                Application
ecommerce-dev/frontend	                        React shopping website
ecommerce-dev/product-service	                Product catalog
ecommerce-dev/cart-service	                    Shopping cart
ecommerce-dev/order-service	                    Order processing
ecommerce-dev/user-service	                    Authentication and users
ecommerce-dev/payment-service	                Simulated payments

>> We will create our ECR module under modules/ecr and call it from the existing development root module.
This means the ECR repositories will initially share the existing Terraform state.

1. Create ECR permissions for GitLab
Our GitLab role currently has S3 and VPC permissions, but it needs ECR administration permissions to create repositories.

Create a new file:

terraform/bootstrap/ecr-policy.tf

Apply the bootstrap/ecr-policy.tf
cd terraform/bootstrap

export AWS_PROFILE=demo-microservice

aws sts get-caller-identity

terraform fmt
terraform validate
terraform plan

2. Create the reusable ECR module

Go back to repository root:
cd ../aws-eks-ecommerce-devsecops

2.1 - Create modules/ecr/variables.tf

2.2 - Create modules/ecr/main.tf

2.3 - Create modules/ecr/outputs.tf 
We must create outputs.tf to export the ECR repository URLs for use in our application deployment.

3. Call the ECR module from the development root module
We will call the ECR module from the existing development root module.

cd terraform/environments/dev/main.tf
Add the following code to call the ECR module:

module "ecr" {
  source = "../../modules/ecr"

  repository_names = [
    "ecommerce-dev/frontend",
    "ecommerce-dev/product-service",
    "ecommerce-dev/cart-service",
    "ecommerce-dev/order-service",
    "ecommerce-dev/user-service",
    "ecommerce-dev/payment-service"
  ]

  tags = {
    Project     = "ecommerce-devsecops"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

Update terraform/environments/dev/outputs.tf

4 . Validate Terraform before pushing

terraform fmt -recursive terraform/
cd terraform/environments/dev

terraform init -reconfigure \
  -backend-config="bucket=ecommerce-tfstate-123456789123-us-east-1"

terraform validate
terraform plan

5. Deploy through GitLab CI/CD

git add 
git commit -m "-"
git push origin main

6. Verify the ECR repositories in the AWS Management Console

aws ecr describe-repositories \
  --region us-east-1 \
  --profile demo-microservice \
  --query 'repositories[].{Name:repositoryName,URI:repositoryUri,TagMode:imageTagMutability}' \
  --output table

7. Confirm Terraform outputs from root module

terraform output ecr_repository_urls

