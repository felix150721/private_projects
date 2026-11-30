# Private HCP Vault Deployment with AWS VPC Peering Integration

This project demonstrates establishing secure, private communication between EC2 instances in AWS and a Vault cluster hosted on HashiCorp Cloud Platform using VPC peering.

# 🌐 Architecture Diagram

![alt text](assets/overall-diagram.png)

# Directory Strecutre

```bash
├── amis
│   ├── aws_linux_image.pkr.hcl
│   ├── variables.pkr.hcl
│   └── variables.pkrvars.hcl
├── aws_variables.tf
├── data.tf
├── hcp_hvn.tf
├── hcp_variables.tf
├── output.tf
├── private-instance.tf
├── provider.tf
├── READ.MD
├── s3.tf
├── ssm.tf
├── subnets.tf
├── terraform.tfstate
├── terraform.tfstate.backup
├── terraform.tfvars
├── user-data.sh
├── vault_1.20.4_linux_386.zip
├── versions.tf
├── vpc_peering_connection.tf
└── vpc.tf
```
# 🎯 Our Goals

Hosted Vault Dedicated Cluster on HCP cloud platform and prohibited public access
Establish VPC peering connection between HCP and AWS to access Vault from EC2 private instance

# 🔧 Required tools 

-   terraform wiht version 1.10.0 or later
-   aws cli
-   vault cli on your ec2 private instance
-   session manager plug-in
-   HCP account with credential

# 🚀 Deployment Project 

1. Sign in to the HCP Cloud Platform
2. Create a new project with an appropriate name
3. Create a service principal with the required role and generate the client ID and client secret
4. Replace the placeholder values in the provider block with your actual HCP project ID, client ID, and client secret.
5. Start terraform process

```bash
    - terraform init
    - terraform validate
    - terraform plan
    - terraform apply -auto-approve
```

# 📊 Verification Results

# 1. Review peering connection status on both providers

    #Peering Status on HCP

![alt text](assets/hcp-peering.png)

    #Peering Status on AWS

![alt text](assets/aws-peering.png)


# 2. Verify required route on both providers

    #HCP Route Table

![alt text](assets/hcp-route-rtb.png)

    #AWS Route Table

![alt text](assets/aws-rtb.png)

# 3. Verify security group for EC private instance

    # EC2 Security Group

![alt text](assets/ec2-sgp.png)

# 4. Check Vault Cluster Status On Your Project

![alt text](assets/vault-info.png)

# 5. Attempt to access private EC2 instance through SSM

    - aws ssm start-session --target instance-id --profile "your profile"

# 6. Attemp to access Vault API from EC2 instance by vault-cli through VPC peering connection

    If you have not installed vault cli on your EC2, you can download and install it from S3 without internet connection.

    #AWS S3 Bucket
![alt text](assets/aws-s3.png)

    #To download vault-cli fomr S3 and install it

    - mkdir vault && cd vault
    - aws s3 cp s3://"your-s3-bucket-name"/vault-version.zip ./
    - unzip vault-version.zip
    - sudo mv vault /usr/local/bin/
    - sudo chmod +x /usr/local/bin/vault
    
    #Verify vault-cli

    - vault version

    #Export envarionment variable on private instance

    - export VAULT_ADDR="https://<vault_private_endpoint>:8200"
    - export VAULT_NAMESPACE=admin
    - vault status   #Check Vault Status

    #Login to vault api server

    - vault login
    - Token : xxxxxxxxxxxx

    #Result

![alt text](assets/verification-from-ec2.png)

# Clean up all resources section

    -   terraform destroy -auto-approve

