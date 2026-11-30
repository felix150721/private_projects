# Multi-Account AWS Infrastructure with HCP Vault Integration

A comprehensive Terraform infrastructure project that provisions a multi-account AWS environment with HashiCorp Cloud Platform (HCP) Vault integration, featuring secure EC2 instances with AWS Systems Manager (SSM) Session Manager access and internet connectivity via NAT Gateway.

## Architecture Overview

This project implements a hub-and-spoke architecture across three AWS accounts:

- **AMI Factory Account**: Centralized AMI creation and sharing
- **Spoke01 Account**: Primary spoke VPC (ap-northeast-1)
- **Spoke02 Account**: Secondary spoke VPC (ap-northeast-2)
- **HCP Vault**: Centralized secrets management via VPC peering

### Network Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    HCP Vault (HVN)                          │
│                  172.25.16.0/20                             │
│              (ap-southeast-1)                               │
└─────────────────┬───────────────────┬───────────────────────┘
                  │                   │
         VPC Peering           VPC Peering
                  │                   │
    ┌─────────────▼─────────┐ ┌──────▼──────────────────┐
    │   Spoke01 VPC         │ │   Spoke02 VPC           │
    │   10.90.0.0/16        │ │   10.80.0.0/16          │
    │   (ap-northeast-1)    │ │   (ap-northeast-2)      │
    │                       │ │                         │
    │  ┌─────────────────┐  │ │  ┌─────────────────┐   │
    │  │ Public Subnet   │  │ │  │ Public Subnet   │   │
    │  │ 10.90.1.0/24    │  │ │  │ 10.80.1.0/24    │   │
    │  │  - NAT Gateway  │  │ │  │  - NAT Gateway  │   │
    │  │  - IGW          │  │ │  │  - IGW          │   │
    │  └─────────────────┘  │ │  └─────────────────┘   │
    │                       │ │                         │
    │  ┌─────────────────┐  │ │  ┌─────────────────┐   │
    │  │ Private Subnet  │  │ │  │ Private Subnet  │   │
    │  │ 10.90.7.0/24    │  │ │  │ 10.80.7.0/24    │   │
    │  │  - EC2 Instance │  │ │  │  - EC2 Instance │   │
    │  │  - SSM Endpoints│  │ │  │  - SSM Endpoints│   │
    │  └─────────────────┘  │ │  └─────────────────┘   │
    └───────────────────────┘ └─────────────────────────┘
              │                          │
              └──────────┬───────────────┘
                         │
                    Internet Access
```

![diagram](assets/overview.png)

## Features

### Core Infrastructure
- ✅ Multi-account AWS deployment with aliased providers
- ✅ Cross-account AMI sharing and regional copying
- ✅ VPC peering between AWS VPCs and HCP HVN
- ✅ Public and private subnet architecture

### Security & Access
- ✅ AWS Systems Manager (SSM) Session Manager for secure instance access
- ✅ VPC Interface Endpoints for SSM (no public IPs required on instances)
- ✅ IAM roles and instance profiles with least-privilege access
- ✅ Security groups with fine-grained ingress/egress rules
- ✅ HCP Vault integration via private VPC peering

### Internet Connectivity
- ✅ Internet Gateway for public subnets
- ✅ NAT Gateway with Elastic IPs for private instance internet access
- ✅ Route tables configured for both public and private traffic
- ✅ Security groups allowing all outbound internet protocols

## Prerequisites

### Required Tools
- [Terraform](https://www.terraform.io/downloads) >= 1.0
- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate profiles
- [HCP CLI](https://developer.hashicorp.com/hcp/docs/cli) (optional)

### AWS Accounts
You need three AWS accounts with appropriate IAM permissions:
1. **AMI Factory Account**: Permissions to create and share AMIs
2. **Spoke01 Account**: Full permissions to create VPC, EC2, IAM resources
3. **Spoke02 Account**: Full permissions to create VPC, EC2, IAM resources

### HCP Account
- Active HCP account with Vault cluster access
- Service principal credentials (Client ID and Secret)

## Project Structure

```
.
├── README.md                      # This file
├── terraform.tfvars              # Configuration values (customize this)
│
├── providers.tf                   # AWS and HCP provider configurations
├── variables.tf                   # Variable definitions
├── hcp_varibles.tf               # HCP-specific variables
├── data.tf                       # Data sources (regions, accounts, AMIs)
│
├── vpc.tf                        # VPC resources for Spoke01 and Spoke02
├── subnets.tf                    # Public and private subnets
├── internet_gateway.tf           # Internet Gateway and public routing
├── nat_gateway.tf                # NAT Gateway with Elastic IPs
├── security_gp.tf                # Security groups
│
├── hcp_hvn.tf                    # HCP HVN and Vault cluster
├── vpc_peering.tf                # VPC peering between AWS and HCP
│
├── shared_ami_data.tf            # Cross-account AMI sharing logic
├── private_instance.tf           # EC2 instances in private subnets
├── ssm_interface_endpoints.tf    # VPC endpoints for SSM
└── roles_profile.tf              # IAM roles and instance profiles
```

## Configuration

### 1. Set Up AWS Profiles

Configure AWS CLI profiles for each account in `~/.aws/credentials`:

```ini
[frontend-office-access]
aws_access_key_id = YOUR_AMI_FACTORY_KEY
aws_secret_access_key = YOUR_AMI_FACTORY_SECRET

[master-office-access]
aws_access_key_id = YOUR_SPOKE01_KEY
aws_secret_access_key = YOUR_SPOKE01_SECRET

[dev-office-access]
aws_access_key_id = YOUR_SPOKE02_KEY
aws_secret_access_key = YOUR_SPOKE02_SECRET
```

### 2. Set HCP Credentials

Set HCP credentials as environment variables:

```bash
export HCP_CLIENT_ID="your-hcp-client-id"
export HCP_CLIENT_SECRET="your-hcp-client-secret"
export HCP_PROJECT_ID="your-hcp-project-id"
```

### 3. Customize terraform.tfvars

Edit `terraform.tfvars` to match your environment:

```hcl
# HCP Configuration
hvn_id         = "main-hvn"
cloud_provider = "aws"
hcp_region     = "ap-southeast-1"
hcp_cidr_block = "172.25.16.0/20"

# General Configuration
instance_type = "t2.micro"

# AMI Configuration
ami_region = "ap-southeast-1"
ami_id     = ""  # Leave empty to use data source lookup

# Spoke01 Configuration
spoke01_region     = "ap-northeast-1"
spoke01-profile    = "master-office-access"
spoke01-vpc-cidr   = "10.90.0.0/16"

# Spoke02 Configuration
spoke02_region     = "ap-northeast-2"
spoke02-profile    = "dev-office-access"
spoke02-vpc-cidr   = "10.80.0.0/16"
```

## Deployment

### Step 1: Initialize Terraform

```bash
terraform init
```

### Step 2: Review the Plan

```bash
terraform plan
```

### Step 3: Apply the Configuration

```bash
terraform apply
```

Review the planned changes and type `yes` to confirm.

### Step 4: Verify Deployment

```bash
# Check Spoke01 instance
aws ec2 describe-instances \
  --profile master-office-access \
  --region ap-northeast-1 \
  --filters "Name=tag:Name,Values=private-instance"

# Check Spoke02 instance
aws ec2 describe-instances \
  --profile dev-office-access \
  --region ap-northeast-2 \
  --filters "Name=tag:Name,Values=private-instance"
```

## Usage

### Connecting to EC2 Instances via SSM

Since instances are in private subnets, use AWS Systems Manager Session Manager:

```bash
# Connect to Spoke01 instance
aws ssm start-session \
  --target i-xxxxxxxxxxxxxxxxx \
  --profile master-office-access \
  --region ap-northeast-1

# Connect to Spoke02 instance
aws ssm start-session \
  --target i-xxxxxxxxxxxxxxxxx \
  --profile dev-office-access \
  --region ap-northeast-2
```

### Testing Internet Connectivity

Once connected to an instance via SSM:

```bash
# Test internet connectivity
curl -I https://www.google.com

# Check public IP (via NAT Gateway)
curl https://api.ipify.org

# Test DNS resolution
nslookup google.com
```

### Accessing HCP Vault

From the private instances, you can access Vault via the VPC peering connection:

```bash
# Set Vault address (use your HCP Vault address)
export VAULT_ADDR="https://your-vault-cluster.hashicorp.cloud:8200"

# Verify Vault connectivity
vault status
```

## Network Traffic Flows

### Internet-Bound Traffic
```
Private EC2 → Private Subnet → Route Table (0.0.0.0/0 → NAT GW)
→ NAT Gateway → Public Subnet → Internet Gateway → Internet
```

### Vault Access Traffic
```
Private EC2 → Private Subnet → Route Table (172.25.16.0/20 → Peering)
→ VPC Peering Connection → HCP HVN → Vault Cluster
```

### SSM Session Manager Traffic
```
Private EC2 → VPC Endpoints (Interface) → AWS SSM Service
```

## Security Considerations

### Instance Security
- ✅ EC2 instances have no public IP addresses
- ✅ Instances reside in private subnets only
- ✅ Access only via SSM Session Manager (no SSH keys required)
- ✅ IAM roles follow least-privilege principle

### Network Security
- ✅ Security groups restrict traffic to necessary ports only
- ✅ VPC endpoints keep SSM traffic within AWS network
- ✅ NAT Gateway provides outbound-only internet access
- ✅ VPC peering is scoped to specific CIDR blocks

### Credentials Management
- ✅ No hardcoded credentials in Terraform code
- ✅ HCP credentials via environment variables
- ✅ AWS credentials via CLI profiles
- ✅ Vault integration for application secrets

## Cost Optimization

### Resource Costs (Estimated Monthly)
- NAT Gateway: ~$32/month per AZ (2 total = ~$64/month)
- Elastic IPs: ~$3.60/month per EIP (2 total = ~$7.20/month)
- VPC Endpoints: ~$7.20/month per endpoint (6 total = ~$43.20/month)
- EC2 t2.micro: Free tier eligible, otherwise ~$8.50/month per instance
- Data Transfer: Variable based on usage

### Cost Optimization Tips
1. Use VPC Endpoint pricing calculator for high-traffic workloads
2. Consider sharing NAT Gateways across multiple subnets (single AZ)
3. Use EC2 Instance Savings Plans for production workloads
4. Enable VPC Flow Logs only when needed for debugging

## Troubleshooting

### Cannot Connect via SSM

1. Verify instance has IAM role attached:
```bash
aws ec2 describe-instances --instance-ids i-xxx --query 'Reservations[0].Instances[0].IamInstanceProfile'
```

2. Check VPC endpoints are active:
```bash
aws ec2 describe-vpc-endpoints --filters "Name=vpc-id,Values=vpc-xxx"
```

3. Verify security group allows traffic to VPC endpoints:
```bash
aws ec2 describe-security-groups --group-ids sg-xxx
```

### No Internet Connectivity

1. Verify NAT Gateway is active:
```bash
aws ec2 describe-nat-gateways --filter "Name=vpc-id,Values=vpc-xxx"
```

2. Check route table has NAT Gateway route:
```bash
aws ec2 describe-route-tables --route-table-ids rtb-xxx
```

3. Verify security group allows outbound traffic:
```bash
# Should show egress rule with 0.0.0.0/0 and protocol -1
aws ec2 describe-security-group-rules --filters "Name=group-id,Values=sg-xxx"
```

### Cannot Access Vault

1. Verify VPC peering is active:
```bash
aws ec2 describe-vpc-peering-connections
```

2. Check route to HCP CIDR exists:
```bash
aws ec2 describe-route-tables --filters "Name=route.destination-cidr-block,Values=172.25.16.0/20"
```

3. Verify security group allows port 8200 to HCP CIDR:
```bash
aws ec2 describe-security-group-rules --filters "Name=group-id,Values=sg-xxx" | grep 8200
```

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

⚠️ **Warning**: This will permanently delete all resources. Ensure you have backups of any important data.

## Maintenance

### Updating AMIs

1. Create new AMI in AMI Factory account
2. Update the AMI name filter in `data.tf` or set `ami_id` in `terraform.tfvars`
3. Run `terraform apply`
4. Terraform will recreate instances with the new AMI

### Rotating Credentials

For AWS credentials:
```bash
# Update ~/.aws/credentials with new keys
# Run terraform apply to update any resources if needed
terraform apply
```

For HCP credentials:
```bash
# Update environment variables
export HCP_CLIENT_ID="new-client-id"
export HCP_CLIENT_SECRET="new-client-secret"
terraform apply
```

## Contributing

When making changes to this infrastructure:

1. Always test changes in a non-production environment first
2. Use `terraform plan` to review changes before applying
3. Document any new resources or significant changes in this README
4. Follow the existing naming conventions and tagging strategy

## License

This project is provided as-is for internal use.

## Support

For issues or questions:
- Review the Troubleshooting section above
- Check Terraform logs: `terraform apply -debug`
- Consult AWS documentation for service-specific issues
- Contact your infrastructure team

## References

- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [HCP Terraform Provider Documentation](https://registry.terraform.io/providers/hashicorp/hcp/latest/docs)
- [AWS Systems Manager Session Manager](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager.html)
- [AWS VPC Peering](https://docs.aws.amazon.com/vpc/latest/peering/what-is-vpc-peering.html)
- [HashiCorp Cloud Platform Vault](https://developer.hashicorp.com/hcp/docs/vault)
