# HCP HVN AWS Peering with S3, CloudWatch, and KMS

A Terraform infrastructure project for establishing VPC peering between HashiCorp Cloud Platform (HCP) Vault HVN and AWS, with integrated S3, CloudWatch, and KMS services.


## Overview

This project automates the deployment of a secure, multi-account AWS infrastructure with HCP Vault integration. It establishes VPC peering between HCP HVN and AWS VPCs, configures S3 storage with encryption, sets up CloudWatch monitoring, and implements KMS key management across hub and spoke architectures.

## Architecture

![peering](assets/overview.png)


https://excalidraw.com/#json=vxjLw5Odunr8y70svO3cS,NXI1BytvdtWWlAyp9A9YlA

The infrastructure follows a hub-and-spoke topology:

- **Hub VPC**: (CIDR: 10.80.0.0/16)
- **Spoke VPC**: (CIDR: 10.90.0.0/16)
- **HCP HVN**: HashiCorp Cloud Platform Virtual Network for Vault
- **VPC Peering**: Secure connection between HCP HVN and AWS VPCs
- **S3 Integration**: Encrypted S3 buckets with VPC endpoints
- **CloudWatch**: Monitoring and logging services
- **KMS**: Key management for encryption at rest

## Prerequisites

Before you begin, ensure you have the following installed and configured:

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials
- AWS accounts with appropriate IAM permissions
- HCP account with Vault cluster access
- AWS CLI profiles:
  - `project-admin` (for spoke account)
  - `s3-vpc-access` (for hub account)

### Required Permissions

- AWS: VPC, EC2, S3, KMS, IAM, CloudWatch, Systems Manager
- HCP: Vault cluster and HVN management

## Getting Started

### Clone the Repository

```bash
git clone <repository-url>
cd peering_hcp_hvn_aws_s3_cw_kms
```

### Initialize Terraform

```bash
terraform init
```

### Review the Plan

```bash
terraform plan
```

### Apply the Configuration

```bash
terraform apply
```

## Configuration

### HCP Credentials

Set the following environment variables for HCP authentication:

```bash
export HCP_CLIENT_ID="your-client-id"
export HCP_CLIENT_SECRET="your-client-secret"
export HCP_PROJECT_ID="your-project-id"
```

### AWS Credentials

Ensure your AWS CLI profiles are configured:

```bash
aws configure --profile project-admin
aws configure --profile s3-vpc-access
```

### Custom Variables

Create a `terraform.tfvars` file to customize your deployment:

```hcl
# Common Variables
create_vpc      = true
instance_type   = "t2.micro"

# Spoke01 Configuration
spoke01_region    = "ap-southeast-1"
spoke01-vpc-cidr  = "10.90.0.0/16"

# Hub Configuration
hub_region    = "ap-southeast-1"
hub-vpc-cidr  = "10.80.0.0/16"

# HCP Configuration
hvn_id           = "my-hvn"
cluster_id       = "my-vault-cluster"
hcp_region       = "ap-southeast-1"
hcp_cidr_block   = "172.25.16.0/20"
```

## Usage

### Basic Deployment

```bash
# Initialize the working directory
terraform init

# Validate the configuration
terraform validate

# Plan the infrastructure changes
terraform plan -out=tfplan

# Apply the changes
terraform apply tfplan
```

### Destroy Infrastructure

```bash
terraform destroy
```

### Working with Specific Resources

```bash
# Target specific resources
terraform apply -target=aws_vpc.spoke01_vpc

# Refresh state
terraform refresh

# Show current state
terraform show
```

## Resources Created

### Networking
- VPCs (Hub and Spoke)
- Subnets (Public and Private)
- Internet Gateways
- Route Tables
- Security Groups
- VPC Peering Connections
- VPC Endpoints (S3, SSM)

### Compute
- EC2 Instances with Vault CLI
- IAM Roles and Instance Profiles

### Storage & Encryption
- S3 Buckets
- KMS Keys and Policies
- S3 Bucket Policies

### HCP Resources
- HCP HVN
- HCP Vault Cluster
- HVN Peering Connection

### Monitoring
- CloudWatch Log Groups
- CloudWatch Metrics

## Variables

| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `create_vpc` | Whether to create VPC or not | `bool` | `false` |
| `instance_type` | EC2 instance type | `string` | `"t2.micro"` |
| `spoke01_region` | AWS region for spoke VPC | `string` | `"ap-southeast-1"` |
| `spoke01-vpc-cidr` | CIDR block for spoke VPC | `string` | `"10.90.0.0/16"` |
| `hub_region` | AWS region for hub VPC | `string` | `"ap-southeast-1"` |
| `hub-vpc-cidr` | CIDR block for hub VPC | `string` | `"10.80.0.0/16"` |
| `hvn_id` | HCP HVN identifier | `string` | - |
| `cluster_id` | HCP Vault cluster identifier | `string` | - |
| `hcp_region` | HCP region | `string` | - |
| `hcp_cidr_block` | CIDR block for HCP HVN | `string` | - |


## File Structure

```
.
├── data.tf                      # Data sources for AWS and AMIs
├── hcp_hvn.tf                   # HCP HVN and Vault cluster
├── hcp_varibles.tf              # HCP-specific variables
├── kms.tf                       # KMS key configurations
├── kms_iam_policy.tf            # KMS IAM policies
├── private_instance.tf          # EC2 instance configurations
├── providers.tf                 # Provider configurations
├── roles_profile.tf             # IAM roles and instance profiles
├── s3.tf                        # S3 bucket configurations
├── s3_endpoint.tf               # S3 VPC endpoints
├── security_gp.tf               # Security group rules
├── ssm_interface_endpoints.tf  # SSM VPC endpoints
├── subnets.tf                   # Subnet configurations
├── variables.tf                 # Common variables
├── versions.tf                  # Terraform version constraints
├── vpc.tf                       # VPC configurations
└── vpc_peering.tf               # VPC peering configurations
```

## Troubleshooting

### Common Issues

**Issue**: Terraform fails with authentication errors
```bash
# Verify AWS credentials
aws sts get-caller-identity --profile project-admin

# Verify HCP credentials
echo $HCP_CLIENT_ID
```

**Issue**: VPC peering connection fails
- Ensure CIDR blocks don't overlap
- Verify IAM permissions for cross-account peering
- Check security group rules

**Issue**: AMI not found
- Ensure the custom Ubuntu Vault AMI exists in your account
- Check the AMI name pattern in data sources
- Verify the AMI is in the correct region

## Security Considerations

- All S3 buckets use encryption at rest with KMS
- EC2 instances use IAM roles instead of access keys
- Security groups follow the principle of least privilege
- VPC endpoints reduce internet exposure
- Private subnets for sensitive resources

## Verification Results

## AWS Route Tables

![peering](assets/aws-rtb.png)

## HCP Route Tables

![peering](assets/hcp-rtb.png)

## HCP Peering

![peering](assets/hcp-peering.png)

## S3 buckect hosted on HUB AWS

![peering](assets/s3.png)

## Session logs on S3 

![peering](assets/ssm-log.png)

## Default S3 Encryption

![peering](assets/s3-default-encryption.png)

## Session encryption with custom KMS key

![peering](assets/session-encryption.png)

## Custom KMS Key

![peering](assets/custom-kms.png)

## AWS CloudWatch logs

![peering](assets/cwlog00.png)


![peering](assets/cwlog.png)

---------------------------------------------------------------------------

