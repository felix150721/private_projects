Phase-2 AWS VPC Infrastructure Using Terraform Modules
As of phase-1, GitLab IAM role has S3 state permissions only.
So, Terraform needs permission to manage EC2 networking resources before deploying the VPC.

# Create policy for VPC and attach to GitLab IAM role
1. Create a new policy in AWS IAM with the following permissions:
cd terraform/bootstrap/vpc-policy.tf

What does this policy do?
- Allows creating and modifying VPC networking resources.
- Allows Terraform to read AWS network configuration.
- Restricts the write operations to us-east-1.
- Does not grant permissions to create EC2 instances, EKS clusters, RDS databases, or arbitrary IAM roles.

"""
data "aws_iam_policy_document" "vpc_management" {
  statement {
    sid    = "ManageVpcNetworking"
    effect = "Allow"

    actions = [
      "ec2:CreateVpc",
      "ec2:DeleteVpc",
      "ec2:ModifyVpcAttribute",
      "ec2:CreateSubnet",
      "ec2:DeleteSubnet",
      "ec2:ModifySubnetAttribute",
      "ec2:CreateInternetGateway",
      "ec2:DeleteInternetGateway",
      "ec2:AttachInternetGateway",
      "ec2:DetachInternetGateway",
      "ec2:CreateRouteTable",
      "ec2:DeleteRouteTable",
      "ec2:CreateRoute",
      "ec2:DeleteRoute",
      "ec2:ReplaceRoute",
      "ec2:AssociateRouteTable",
      "ec2:DisassociateRouteTable",
      "ec2:ReplaceRouteTableAssociation",
      "ec2:CreateNatGateway",
      "ec2:DeleteNatGateway",
      "ec2:AllocateAddress",
      "ec2:ReleaseAddress",
      "ec2:CreateTags",
      "ec2:DeleteTags"
    ]

    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = ["us-east-1"]
    }
  }

  statement {
    sid    = "DescribeVpcNetworking"
    effect = "Allow"

    actions = [
      "ec2:DescribeVpcs",
      "ec2:DescribeVpcAttribute",
      "ec2:DescribeSubnets",
      "ec2:DescribeInternetGateways",
      "ec2:DescribeRouteTables",
      "ec2:DescribeNatGateways",
      "ec2:DescribeAddresses",
      "ec2:DescribeAddressesAttribute",
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeNetworkInterfaces"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "vpc_management" {
  name   = "ecommerce-terraform-vpc-dev"
  policy = data.aws_iam_policy_document.vpc_management.json
}

resource "aws_iam_role_policy_attachment" "vpc_management" {
  role       = aws_iam_role.gitlab_terraform.name
  policy_arn = aws_iam_policy.vpc_management.arn
}
"""

2. Attach the policy to the GitLab IAM role.
>>cd terraform/bootstrap
terraform fmt
terraform validate
terraform plan
terraform apply

Verify the policy is attached to the GitLab IAM role in AWS IAM console.
aws iam list-attached-role-policies \
  --role-name gitlab-ecommerce-terraform-dev \
  --profile profile-name

3. Build the reusable VPC Terraform module

mkdir -p terraform/modules/vpc

We will create three files inside this directory: main.tf, variables.tf, and outputs.tf.

4. Confirm your VPC module files

Go to repository root:
tree terraform

terraform/
├── bootstrap/
│   ├── main.tf
│   ├── iam.tf
│   ├── vpc-policy.tf
│   └── ...
├── modules/
│   └── vpc/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── environments/
    └── dev/
        ├── backend.tf
        ├── providers.tf
        ├── main.tf
        └── outputs.tf

5. Verify the module and Terraform plan locally
terraform fmt -recursive terraform/modules/vpc
terraform fmt -recursive terraform/environments/dev

terraform init -reconfigure \
  -backend-config="bucket=ecommerce-tfstate-123456789123-us-east-1" \
  -backend-config="profile=demo-microservice" #If export AWS_PROFILE=demo-microservice is set, you can omit this backend-config.

Then, run "terraform plan" to verify the module works as expected.

Check whether Terraform state files are tracked

cd ~/Desktop/hcp-vcs-driven-workflow/aws-eks-ecommerce-devsecops
git ls-files terraform/bootstrap/terraform.tfstate terraform/bootstrap/terraform.tfstate.backup

If they are tracked, remove them from Git's index without deleting the local copies:
git rm --cached terraform/bootstrap/terraform.tfstate terraform/bootstrap/terraform.tfstate.backup

6. Commit and push the changes to the GitLab repository

cd ~/Desktop/hcp-vcs-driven-workflow/aws-eks-ecommerce-devsecops

git status

git add terraform/modules/vpc/
git add terraform/environments/dev/

git commit -m "Phase 2 - Deploy VPC using Terraform modules"

git push origin main