Phase-5 . Build Amazon EKS with Terraform

Our target is an EKS cluster with managed EC2 worker nodes in private subnets, provisioned using Terraform through GitLab.

Initial EKS configuration

Setting	                            Value
Cluster name	                    ecommerce-dev-eks
Kubernetes version	              1.36
Cluster networking	              Existing VPC
Worker subnets	                  Two private subnets
Node group	                      ecommerce-dev-nodes
Instance type	                    t3.medium
Desired capacity	                2 nodes
Minimum / maximum	                1 / 3
Authentication	                  EKS Access Entries (API mode)
Cluster endpoint	                Public + private, with restricted public CIDRs

1. Create EKS permissions for GitLab
We'll create these IAM roles in our existing terraform/bootstrap root, which already manages the GitLab OIDC role.

Create:

terraform/bootstrap/eks-roles.tf

Then, from project root:
cd terraform/bootstrap

export AWS_PROFILE=demo-microservice
aws sts get-caller-identity

terraform fmt
terraform validate
terraform plan
terraform apply

Retrieve the ARNs from terraform output and verify the roles in the AWS IAM console.

terraform output eks_cluster_role_arn
terraform output eks_node_role_arn

aws iam get-role \
  --role-name ecommerce-dev-eks-cluster-role

aws iam get-role \
  --role-name ecommerce-dev-eks-node-role

2. Grant GitLab Terraform permission to manage EKS

We need to create two roles for EKS and one for the GitLab OIDC provider. The first role is the EKS cluster role, which allows EKS to manage AWS resources on behalf of the cluster. The second role is the EKS node role, which allows the worker nodes to join the cluster and access AWS resources.
Then, we require a role for EKS worker nodes to assume when they need to access AWS resources such as pulling image from ECR. This role will be assumed by the worker nodes and will have the necessary permissions to interact with AWS services.

Then, we should verify our roles and policies.

aws iam list-attached-role-policies \
  --role-name gitlab-ecommerce-terraform-dev \
  --profile demo-microservice \
  --output table

# After verification, we can proceed to create the EKS cluster and node group using Terraform.
To create the EKS cluster and node group, we will define the necessary Terraform configuration files in the `terraform/eks` directory.
Go to the `terraform/eks` directory and create the following files:
directory structure:
```
terraform/
  eks/
    main.tf
    variables.tf
    outputs.tf
```
In `main.tf`, we will define the EKS cluster and node group resources. 
In `variables.tf`, we will define the input variables for the cluster and node group configuration. 
In `outputs.tf`, we will define the output values that we want to retrieve after the cluster and node group are created.
Then, we will add EKS parameters under environments/dev/main.tf and variables and outputs to call the EKS module and pass the necessary variables.

# Put main.tf and variables.tf and outputs.tf files under terraform/modules/eks and call the module from environments/dev/main.tf with the necessary variables.

We will check all versions of current add-on.
$ for addon in vpc-cni kube-proxy coredns; do
  echo "=== $addon ==="

  aws eks describe-addon-versions \
    --addon-name "$addon" \
    --kubernetes-version 1.36 \
    --region us-east-1 \
    --profile demo-microservices \
    --query 'addons[].addonVersions[?compatibilities[?defaultVersion==`true`]].addonVersion' \
    --output text
done
=== vpc-cni ===
v1.22.4-eksbuild.10
=== kube-proxy ===
v1.36.0-eksbuild.60
=== coredns ===
v1.14.7-eksbuild.28

To create addons, EKS cluster need IAM policy.
"eks:CreateAddon"
"eks:DescribeAddon"
"eks:UpdateAddon"
"eks:DeleteAddon"
"eks:ListAddons"

Our current addons CoreDNS, VPC-CNI and kube-proxr are default installed when implement EKS cluster.

We can migrate addons intallaion manually.

1.  Update bootstrap IAM permissions
Add eks-addons-policy.tf to the bootstrap root, then apply it using the separate bootstrap execution. Confirm the new policy is attached to the existing GitLab role.

2.  Commit the development Terraform changes
Keep all three enable switches set to false. GitLab should not plan any new add-on resources yet.

3.  Inspect current CoreDNS configuration
Compare its running image, ConfigMap, replicas, and other relevant settings against the proposed managed version.

4.  Enable CoreDNS
Change enable_coredns_addon to true. Review the GitLab plan and run manual apply only if the migration is safe. Verify CoreDNS health.

5.  Enable kube-proxy
Change enable_kube_proxy_addon to true, inspect the plan, deploy, and verify node networking.

6.  Prepare the dedicated VPC CNI IAM identity
Set up the Pod Identity Agent, dedicated IAM role, and association before migrating VPC CNI.

7.  Enable VPC CNI
Migrate VPC CNI, validate networking, and only then remove the temporary CNI permissions from the node role.