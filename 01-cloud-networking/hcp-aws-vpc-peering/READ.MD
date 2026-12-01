# Private HCP Vault Deployment with AWS VPC Peering Integration

In this project we configure secure, private, communication between instances in AWS and a Vault cluster deployed in HashiCorp Cloud Platform (HCP) using VPC peering.

## Problem

An EC2 instance is created within a private AWS subnet, and is unable to communicate with the private endpoint of Vault, because Vault is deployed in a different network (HCP Virtual Network (HVN)). Establishing public route between EC2 instance and Vault endpoint would weaken the design of the deployment.

## Solution

We can use Terraform to provision the HCP HVN and Vault cluster. Next, accept and create a VPC peering request between the HVN and the AWS VPC. Add routes to routing tables in both accounts to enable communications via VPC peering. Lastly, update the security group associated with the EC2 instance to allow inbound traffic on TCP port 8200. Connect to the EC2 instance using AWS SSM Session Manager and configure Vault endpoint to communicate via VPC peering.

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

A Dedicated Vault Cluster deployed on HCP is not available publicly.

An AWS VPC is peering connected to HCP network to access Vault from EC2 private instance.

# 🔧 Required tools 

-   terraform version 1.10.0 or later
-   AWS CLI
-   vault CLI on the EC2 private instance
-   Session Manager Plug-in
-   HCP account and credentials

# 🚀 Deployment Project 

1. Sign into your HCP Cloud Platform account.

2. Create a project with an appropriate name.

3. Create a service principal with the correct role. Next, generate a client id and client secret.

4. Edit the provider block in your code to include your project id, client id and client secret.

5. Execute terraform commands as below.

```bash
    - terraform init
    - terraform validate
    - terraform plan
    - terraform apply -auto-approve
```

# 📊 Verification Results

# 1. Check peering status with both providers

    #Peering Status on HCP

![alt text](assets/hcp-peering.png)

    #Peering Status on AWS

![alt text](assets/aws-peering.png)


# 2. Check route on both providers

    #HCP Route Table

![alt text](assets/hcp-route-rtb.png)

    #AWS Route Table

![alt text](assets/aws-rtb.png)

# 3. Check security group for EC private instance

    # EC2 Security Group

![alt text](assets/ec2-sgp.png)

# 4. Check Vault Cluster Status On Your Project

![alt text](assets/vault-info.png)

# 5. Access the private EC2 instance using SSM.

    - aws ssm start-session --target instance-id --profile "your profile"

# 6. Access Vault API on EC2 instance using vault-cli via VPC peering connection.

    If vault cli is not installed on the EC2 instance you can download and install it from the S3 bucket without internet access.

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