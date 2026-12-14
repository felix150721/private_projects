
# ============================================================
# AMAZON EKS TERRAFORM MODULE
# Project: AWS EKS E-Commerce DevSecOps
#
# This module creates:
# 1. An Amazon EKS Kubernetes cluster
# 2. An EKS managed EC2 worker node group
# 3. An EKS administrator access entry
# 4. A cluster administrator policy association
#
# IAM roles and VPC subnets are created separately.
# We reuse those existing resources through module variables.
# ============================================================

# ============================================================
# RESOURCE 1: AMAZON EKS CLUSTER
# ============================================================

# Create an Amazon EKS cluster.
# Terraform uses the AWS provider to request the cluster.
resource "aws_eks_cluster" "main" {
  # Assign a name to our cluster.
  # Example: ecommerce-dev-eks
  # This value comes from the parent module.
  name = var.cluster_name

  # Assign the IAM role that Amazon EKS will assume.
  # This role allows EKS to perform required AWS operations.
  # Example: ecommerce-dev-eks-cluster-role
  role_arn = var.cluster_role_arn

  # Set the Kubernetes version for the cluster.
  # Example: 1.36
  version = var.kubernetes_version

  # Configure how IAM identities authenticate to Kubernetes.
  access_config {
    # API enables EKS Access Entries for IAM-based access.
    # We manage Kubernetes access using EKS APIs rather than the legacy aws-auth ConfigMap.
    authentication_mode = "API"

    # Do not automatically grant Kubernetes administrator permissions
    # to the IAM identity creating the cluster.
    # GitLab Terraform creates the cluster, but does not need
    # automatic Kubernetes administrator access.
    bootstrap_cluster_creator_admin_permissions = false
  }

  # Configure Kubernetes upgrade support policy.
  upgrade_policy {
    # STANDARD keeps the cluster on standard support.
    # It does not automatically upgrade Kubernetes.
    support_type = "STANDARD"
  }

  # Configure EKS networking.
  vpc_config {
    # Provide subnet IDs for EKS control-plane network interfaces.
    # These subnets are also used by our node group.
    # Example:
    # subnet-aaaa (10.0.11.0/24)
    # subnet-bbbb (10.0.12.0/24)
    # We obtain these IDs from the VPC module.
    subnet_ids = var.subnet_ids

    # Enable private Kubernetes API endpoint access.
    # Worker nodes can communicate with the API through the VPC.
    endpoint_private_access = true

    # Enable public Kubernetes API endpoint access.
    # External administrators can connect from approved IPs.
    endpoint_public_access = true

    # Restrict public API access to trusted public IP ranges.
    # Example: ["203.0.113.10/32"]
    # The parent module supplies the actual trusted CIDRs.
    public_access_cidrs = var.public_access_cidrs
  }

  # Apply common tags for identification and cost tracking.
  tags = var.tags
}

# ============================================================
# RESOURCE 2: EKS MANAGED NODE GROUP
# ============================================================

# Create an EKS managed node group.
# Amazon EKS manages EC2 node lifecycle and updates.
resource "aws_eks_node_group" "main" {
  # Associate this node group with our EKS cluster.
  # This reference creates an implicit Terraform dependency.
  cluster_name = aws_eks_cluster.main.name

  # Name the worker node group.
  # Example: ecommerce-dev-eks-nodes
  node_group_name = "${var.cluster_name}-nodes"

  # Assign the EC2 worker node IAM role.
  # Example: ecommerce-dev-eks-node-role
  # This role supports EKS integration and ECR image pulls.
  node_role_arn = var.node_role_arn

  # Launch worker nodes in existing private subnets.
  # IDs come from module.vpc.private_subnet_ids.
  subnet_ids = var.subnet_ids

  # Choose EC2 instance types.
  # Development example: ["t3.medium"]
  instance_types = var.node_instance_types

  # Use On-Demand EC2 instances.
  # SPOT is cheaper but can be interrupted.
  capacity_type = "ON_DEMAND"

  # Set the root EBS volume size to 30 GiB per node.
  disk_size = 30

  # Configure node group capacity.
  scaling_config {
    # Initially request two worker nodes.
    desired_size = 2

    # Minimum worker node count.
    min_size = 1

    # Maximum worker node count.
    max_size = 3
  }

  # Configure node updates.
  update_config {
    # Allow at most one node to be unavailable during updates.
    max_unavailable = 1
  }

  # Apply common tags.
  tags = var.tags
}

# ============================================================
# RESOURCE 3: EKS ADMINISTRATOR ACCESS ENTRY
# ============================================================

# Register an IAM principal for Kubernetes authentication.
# Authentication does not automatically grant administrator rights.
resource "aws_eks_access_entry" "admin" {
  # Select our EKS cluster.
  cluster_name = aws_eks_cluster.main.name

  # IAM role or user ARN that will administer Kubernetes.
  # Do not provide an STS assumed-role session ARN.
  # Example: arn:aws:iam::122610519603:role/my-eks-admin-role
  principal_arn = var.cluster_admin_principal_arn

  # STANDARD identifies a regular IAM principal.
  type = "STANDARD"
}

# ============================================================
# RESOURCE 4: EKS ADMINISTRATOR POLICY ASSOCIATION
# ============================================================

# Grant Kubernetes administrator permissions to the access entry.
resource "aws_eks_access_policy_association" "admin" {
  # Select our EKS cluster.
  cluster_name = aws_eks_cluster.main.name

  # Reference the IAM principal from the access entry.
  # This also creates an implicit Terraform dependency.
  principal_arn = aws_eks_access_entry.admin.principal_arn

  # Assign the AWS-managed EKS cluster administrator access policy.
  # This is an EKS access policy, not an IAM policy.
  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  # Apply administrator permissions across the cluster.
  access_scope {
    type = "cluster"
  }
}
