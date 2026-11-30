# AWS EKS Cluster with Application Load Balancer and HTTPS

![Terraform](https://img.shields.io/badge/Terraform-1.x-623CE4?style=flat&logo=terraform)
![AWS](https://img.shields.io/badge/AWS-EKS-FF9900?style=flat&logo=amazon-aws)
![Kubernetes](https://img.shields.io/badge/Kubernetes-1.32-326CE5?style=flat&logo=kubernetes)


Production-ready Terraform Infrastructure as Code (IaC) for deploying Amazon EKS cluster with Application Load Balancer (ALB), SSL/TLS certificates via AWS Certificate Manager, and Route53 DNS configuration. Includes automated HTTPS setup with the Istio Bookinfo sample application.

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Quick Start](#quick-start)
- [Infrastructure Components](#infrastructure-components)
- [Configuration](#configuration)
- [Deployment](#deployment)
- [Bookinfo Application](#bookinfo-application)
- [Accessing the Application](#accessing-the-application)
- [Monitoring and Logging](#monitoring-and-logging)
- [Maintenance](#maintenance)
- [Troubleshooting](#troubleshooting)
- [Security Considerations](#security-considerations)
- [Cost Optimization](#cost-optimization)
- [Cleanup](#cleanup)

---

## Overview

This project provides a complete infrastructure setup for running Kubernetes workloads on AWS using:

- **Terraform**: Infrastructure as Code for AWS resources
- **Amazon EKS**: Managed Kubernetes service (v1.32)
- **Application Load Balancer (ALB)**: Layer 7 load balancing with SSL/TLS termination
- **AWS Certificate Manager (ACM)**: Free SSL certificates with automatic renewal
- **Route53**: DNS management and health checks
- **Istio Bookinfo**: Sample microservices application

![eks](./assets/eks-overview.png)


https://excalidraw.com/#json=ZupPX85Cfext9ERXHPff3,M3YKgSzHV4WCUA37kU_tNw

### Key Features

- ✅ **Full HTTPS Setup**: Automatic SSL/TLS certificate provisioning and configuration
- ✅ **HTTP to HTTPS Redirect**: Automatic redirect for all HTTP traffic
- ✅ **Multi-AZ Deployment**: High availability across 3 availability zones
- ✅ **Private Worker Nodes**: Enhanced security with nodes in private subnets
- ✅ **Free SSL Certificates**: AWS Certificate Manager with automatic renewal
- ✅ **Custom Domain Support**: Route53 DNS integration
- ✅ **Security Groups**: Pre-configured for minimal attack surface
- ✅ **Production-Ready**: TLS 1.3 and TLS 1.2 support
- ✅ **Comprehensive Documentation**: Step-by-step guides and troubleshooting

---

## Architecture

### Complete Architecture with HTTPS

```
Internet Users
    ↓
Route53 DNS (bookinfo.mini-apps.click)
    ↓
Application Load Balancer (HTTPS:443)
    ├─ HTTP:80 → Automatic redirect to HTTPS (301)
    └─ HTTPS:443 → TLS Termination → Target Group
              ↓
        Target Group (NodePort 30000)
              ↓
        EKS Worker Nodes (Private Subnets)
              ↓
        Kubernetes NodePort Service (30000 → 9080)
              ↓
        Application Pods (Port 9080)
```

### Network Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         VPC (192.168.0.0/16)                │
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│  │   Public     │  │   Public     │  │   Public     │    │
│  │   Subnet     │  │   Subnet     │  │   Subnet     │    │
│  │   (ALB)      │  │   (ALB)      │  │   (ALB)      │    │
│  │     AZ-A     │  │     AZ-B     │  │     AZ-C     │    │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘    │
│         │                 │                 │             │
│  ┌──────▼───────┐  ┌──────▼───────┐  ┌──────▼───────┐    │
│  │   Private    │  │   Private    │  │   Private    │    │
│  │   Subnet     │  │   Subnet     │  │   Subnet     │    │
│  │ (EKS Nodes)  │  │ (EKS Nodes)  │  │ (EKS Nodes)  │    │
│  │     AZ-A     │  │     AZ-B     │  │     AZ-C     │    │
│  └──────────────┘  └──────────────┘  └──────────────┘    │
└─────────────────────────────────────────────────────────────┘
                           │
                  ┌────────▼────────┐
                  │  Internet       │
                  │  Gateway        │
                  └─────────────────┘
```

### Application Architecture (Bookinfo)

```
                        ┌──────────────────┐
                        │  Application     │
                        │  Load Balancer   │
                        │  (HTTPS)         │
                        └────────┬─────────┘
                                 │
                        ┌────────▼─────────┐
                        │  Productpage     │
                        │  Service         │
                        └────┬────┬────┬───┘
                             │    │    │
              ┌──────────────┘    │    └──────────────┐
              │                   │                   │
     ┌────────▼────────┐  ┌───────▼────────┐  ┌──────▼──────┐
     │   Details       │  │   Reviews      │  │   Ratings   │
     │   Service       │  │   Service      │  │   Service   │
     │   v1            │  │   v1/v2/v3     │  │   v1        │
     └─────────────────┘  └────────┬───────┘  └─────────────┘
                                   │
                          ┌────────▼────────┐
                          │   Ratings       │
                          │   Service       │
                          └─────────────────┘
```

---

## Prerequisites

### Required Tools

1. **Terraform** >= 1.0
   ```bash
   # Download from https://www.terraform.io/downloads
   terraform --version
   ```

2. **AWS CLI** >= 2.0
   ```bash
   # Install: https://aws.amazon.com/cli/
   aws --version
   ```

3. **kubectl** >= 1.28
   ```bash
   # Install: https://kubernetes.io/docs/tasks/tools/
   kubectl version --client
   ```

4. **eksctl** (optional, for cluster management)
   ```bash
   # Install: https://eksctl.io/installation/
   eksctl version
   ```

### AWS Requirements

- **AWS Account** with appropriate permissions
- **IAM User/Role** with the following permissions:
  - EC2 full access
  - EKS full access
  - IAM role creation
  - VPC management
  - CloudFormation (used by EKS)
  - Elastic Load Balancing

- **AWS CLI Profile** configured
  ```bash
  aws configure --profile dev-office-access
  # Enter your credentials:
  # AWS Access Key ID: YOUR_ACCESS_KEY
  # AWS Secret Access Key: YOUR_SECRET_KEY
  # Default region name: ap-southeast-1
  # Default output format: json
  ```

### Knowledge Prerequisites

- Basic understanding of Kubernetes concepts
- Familiarity with AWS services (VPC, EC2, EKS)
- Basic Terraform knowledge
- Command-line proficiency

---

## Project Structure

```
.
├── README.md                           # This file
├── SETUP_GUIDE.md                      # Step-by-step deployment guide
├── PRODUCTPAGE_LOADBALANCER_DIAGRAM.md # Complete traffic flow diagrams
├── NETWORK_DIAGRAM.md                  # Network architecture details
├── POD_IP_CONFIGURATION_GUIDE.md       # Pod networking configuration
├── versions.tf                         # Terraform and provider versions
├── data.tf                             # Data sources
├── variables.tf                        # Variable definitions
├── terraform.tfvars                    # Variable values (customize this)
├── outputs.tf                          # Terraform outputs with instructions
├── eks_network.tf                      # VPC, subnets, routing
├── security_gp.tf                      # Security groups
├── iam_role.tf                         # IAM roles and policies
├── ekscluster.tf                       # EKS cluster configuration
├── node_group.tf                       # EKS node group configuration
├── 1_route53_zone.tf                   # Route53 hosted zone
├── 2_acm_certificate.tf                # SSL certificate request & validation
├── 3_load_balancer.tf                  # ALB and target group
├── 4_listeners.tf                      # ALB listeners (HTTP/HTTPS)
├── 5_dns_record.tf                     # DNS A record pointing to ALB
├── 6_security_rules.tf                 # Security rules for ALB-to-nodes
├── bookinfo.yaml                       # Bookinfo application manifest
├── bookinfo-nodeport.yaml              # NodePort service for ALB
├── bookinfo-ingress.yaml.disabled      # Ingress example (disabled)
├── .terraform/                         # Terraform plugins (auto-generated)
├── .terraform.lock.hcl                 # Provider version lock file
├── terraform.tfstate                   # Terraform state (DO NOT COMMIT)
└── terraform.tfstate.backup            # State backup (DO NOT COMMIT)
```

### Important Files

| File | Purpose |
|------|---------|
| `terraform.tfvars` | Main configuration file - customize domain and cluster settings |
| `SETUP_GUIDE.md` | Complete step-by-step deployment guide with troubleshooting |
| `PRODUCTPAGE_LOADBALANCER_DIAGRAM.md` | Detailed traffic flow and port mappings |
| `1_route53_zone.tf` | Route53 hosted zone for DNS management |
| `2_acm_certificate.tf` | SSL certificate provisioning with automatic DNS validation |
| `3_load_balancer.tf` | Application Load Balancer and target group configuration |
| `4_listeners.tf` | HTTPS listener (port 443) and HTTP redirect (port 80) |
| `5_dns_record.tf` | DNS A record pointing your domain to ALB |
| `6_security_rules.tf` | Security rules allowing ALB to communicate with nodes |
| `versions.tf` | Terraform version and AWS provider (v6.9.0) |
| `variables.tf` | Variable definitions with defaults |
| `eks_network.tf` | VPC, subnets (public/private), IGW, NAT |
| `ekscluster.tf` | EKS cluster configuration |
| `node_group.tf` | Worker node configuration |
| `iam_role.tf` | IAM roles for EKS cluster and nodes |
| `security_gp.tf` | Security groups for cluster and nodes |
| `bookinfo-nodeport.yaml` | NodePort service (port 30000) for ALB integration |
| `outputs.tf` | Comprehensive outputs with step-by-step instructions |

---

## Quick Start

### 1. Clone the Repository

```bash
git clone <repository-url>
cd <project-directory>
```

### 2. Configure AWS Credentials

```bash
# Option 1: Using AWS CLI profile (recommended)
export AWS_PROFILE=master-office-access

# Option 2: Using environment variables
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="ap-southeast-1"
```

### 3. Customize Configuration

Edit `terraform.tfvars` to match your requirements:

```hcl
# Stack and naming configuration
stack_name = "team-7-cluster"

# AWS Region
aws_region = "ap-southeast-1"

# Availability zones
availability_zones = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]

# VPC CIDR
vpc_cidr = "192.168.0.0/16"

# EKS cluster
cluster_name    = "team-7"
cluster_version = "1.32"

# Node Group
node_group_name      = "ng-d1f76ca8"
node_instance_types  = ["t3.large"]
node_desired_size    = 2
node_min_size        = 2
node_max_size        = 2
node_volume_size     = 80

# HTTPS Configuration
enable_https       = true
domain_name        = "bookinfo.yourdomain.com"
route53_zone_name  = "yourdomain.com"
```

**Important**: Update `domain_name` and `route53_zone_name` with your actual domain.

### 4. Initialize Terraform

```bash
terraform init
```

### 5. Review the Plan

```bash
terraform plan
```

### 6. Deploy Infrastructure

```bash
terraform apply
# Type 'yes' when prompted
```

**Expected deployment time: 10-15 minutes**

### 7. Configure kubectl

```bash
aws eks update-kubeconfig \
  --region ap-southeast-1 \
  --name team-7 \
  --profile dev-office-access
```

### 8. Verify Cluster

```bash
kubectl get nodes
kubectl cluster-info
```

### 9. Deploy Bookinfo Application

```bash
# Create namespace
kubectl create namespace bookinfo

# Deploy application
kubectl apply -f bookinfo.yaml -n bookinfo

# Wait for pods to be ready
kubectl wait --for=condition=ready pod --all -n bookinfo --timeout=300s

# Deploy NodePort service (for ALB integration)
kubectl apply -f bookinfo-nodeport.yaml -n bookinfo

# Verify service
kubectl get svc productpage-nodeport -n bookinfo
```

### 10. Test the Application

```bash
# Test DNS resolution (wait 5-15 minutes for propagation)
nslookup bookinfo.yourdomain.com

# Test HTTPS endpoint
curl -I https://bookinfo.yourdomain.com/productpage

# Test HTTP redirect
curl -I http://bookinfo.yourdomain.com/productpage

# Open in browser (you should see the green padlock!)
echo "Visit: https://bookinfo.yourdomain.com/productpage"
```

### 11. Check Target Health

```bash
# View Terraform outputs for detailed instructions
terraform output

# Check ALB target health
aws elbv2 describe-target-health \
  --target-group-arn $(terraform output -raw step3_target_group_arn) \
  --region ap-southeast-1
```

---

## HTTPS Setup Details

### How It Works

This deployment automatically creates a complete HTTPS infrastructure:

1. **Route53 Hosted Zone**: DNS management for your domain
2. **ACM Certificate**: Free SSL certificate with automatic DNS validation
3. **Application Load Balancer**: Layer 7 load balancing with TLS termination
4. **HTTPS Listener**: Port 443 with TLS 1.3/1.2 support
5. **HTTP Redirect**: Port 80 automatically redirects to HTTPS (301)
6. **Target Group**: Routes traffic to EKS nodes via NodePort
7. **DNS Record**: Points your domain to the ALB
8. **Security Rules**: Configured for ALB-to-nodes communication

### Traffic Flow

```
Client (HTTPS) → Route53 → ALB:443 (TLS termination)
    → Target Group → Node:30000 → Service:9080 → Pod:9080
```

### Port Mapping

| Component | Port | Protocol | Purpose |
|-----------|------|----------|---------|
| ALB Listener | 80 | HTTP | Redirects to HTTPS |
| ALB Listener | 443 | HTTPS | TLS termination |
| Target Group | 30000 | HTTP | Forwards to NodePort |
| NodePort Service | 30000 | TCP | Exposed on all nodes |
| ClusterIP Service | 9080 | TCP | Internal routing |
| Container | 9080 | HTTP | Application |

### Certificate Details

- **Provider**: AWS Certificate Manager (ACM)
- **Type**: Wildcard certificate (*.yourdomain.com)
- **Validation**: Automatic DNS validation via Route53
- **Renewal**: Automatic (no manual intervention required)
- **Cost**: FREE
- **TLS Versions**: TLS 1.3, TLS 1.2
- **Policy**: ELBSecurityPolicy-TLS13-1-2-2021-06

### DNS Configuration

After deployment:

1. Terraform creates Route53 hosted zone
2. Outputs provide nameservers
3. Update your domain registrar with these nameservers
4. DNS propagation: 1-24 hours (usually within minutes)
5. Certificate validation: Automatic after DNS propagation

### Security Features

- **TLS Termination**: SSL/TLS handled at ALB level
- **Private Nodes**: Worker nodes in private subnets
- **Security Groups**: Restrictive rules (ALB can only reach nodes on port 30000)
- **HTTPS-Only**: HTTP traffic automatically redirected
- **Free SSL**: No certificate management overhead

### Monitoring

Check deployment status:

```bash
# View all outputs with step-by-step instructions
terraform output

# Specific outputs
terraform output application_url
terraform output alb_endpoint
terraform output step2_certificate_status
```

---

## Infrastructure Components

### 1. VPC and Network

**File:** [eks_network.tf](eks_network.tf)

- **VPC**: 192.168.0.0/16
- **Public Subnets**: 3 subnets across 3 availability zones
- **Private Subnets**: 3 subnets for EKS nodes
- **Internet Gateway**: For public internet access
- **NAT Gateways**: For private subnet internet access
- **Route Tables**: Proper routing for public and private subnets

**Key Resources:**
```hcl
- aws_vpc.main
- aws_subnet.public[*]
- aws_subnet.private[*]
- aws_internet_gateway.main
- aws_nat_gateway.main[*]
- aws_route_table.public
- aws_route_table.private[*]
```

### 2. Security Groups

**File:** [security_gp.tf](security_gp.tf)

- **Cluster Security Group**: Controls EKS control plane traffic
- **Node Security Group**: Controls worker node traffic
- **Ingress/Egress Rules**: Properly configured for cluster communication

### 3. IAM Roles and Policies

**File:** [iam_role.tf](iam_role.tf)

- **EKS Cluster Role**: Allows EKS to manage AWS resources
- **Node Group Role**: Allows worker nodes to function properly
- **Attached Policies**:
  - AmazonEKSClusterPolicy
  - AmazonEKSWorkerNodePolicy
  - AmazonEC2ContainerRegistryReadOnly
  - AmazonEKS_CNI_Policy

### 4. EKS Cluster

**File:** [ekscluster.tf](ekscluster.tf)

- **Kubernetes Version**: 1.33
- **Endpoint Access**: Public and private
- **Logging**: Control plane logging enabled
- **Add-ons**: VPC-CNI, kube-proxy, CoreDNS

### 5. Node Groups

**File:** [node_group.tf](node_group.tf)

- **Instance Type**: t3.large (2 vCPU, 8 GB RAM)
- **AMI Type**: Amazon Linux 2023
- **Scaling**:
  - Desired: 2 nodes
  - Min: 2 nodes
  - Max: 2 nodes
- **Disk**: 80 GB EBS per node
- **Auto-scaling**: Configured for horizontal scaling

---

## Configuration

### Terraform Variables

All configurable variables are defined in [variables.tf](variables.tf) with default values. You can override them in `terraform.tfvars`.

#### Core Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `stack_name` | Name prefix for resources | `team-7-cluster` |
| `aws_region` | AWS region | `ap-southeast-1` |
| `cluster_name` | EKS cluster name | `team-7` |
| `cluster_version` | Kubernetes version | `1.32` |
| `vpc_cidr` | VPC CIDR block | `192.168.0.0/16` |
| `availability_zones` | List of AZs to use | `[ap-southeast-1a, ap-southeast-1b, ap-southeast-1c]` |

#### Node Group Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `node_group_name` | Node group name | `ng-d1f76ca8` |
| `node_ami_type` | AMI type | `AL2023_x86_64_STANDARD` |
| `node_instance_types` | EC2 instance types | `["t3.large"]` |
| `node_desired_size` | Desired number of nodes | `2` |
| `node_min_size` | Minimum number of nodes | `2` |
| `node_max_size` | Maximum number of nodes | `2` |
| `node_volume_size` | EBS volume size (GB) | `80` |

### Customizing the Deployment

#### Change Instance Type

Edit `terraform.tfvars`:
```hcl
node_instance_types = ["t3.xlarge"]  # 4 vCPU, 16 GB RAM
```

Recommended instance types:
- **Development**: t3.medium, t3.large
- **Production**: m5.large, m5.xlarge, c5.large
- **Memory-intensive**: r5.large, r5.xlarge

[AWS Instance Type Guide](https://docs.aws.amazon.com/eks/latest/userguide/choosing-instance-type.html)

#### Scale Node Group

Edit `terraform.tfvars`:
```hcl
node_desired_size = 3
node_min_size     = 2
node_max_size     = 5
```

#### Change Region

Edit `terraform.tfvars`:
```hcl
aws_region = "us-east-1"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
```

Remember to update AWS CLI profile region:
```bash
aws configure set region us-east-1 --profile dev-office-access
```

---

## Deployment

### Step-by-Step Deployment

#### 1. Initialize Terraform

```bash
terraform init
```

This downloads required providers and initializes the backend.

#### 2. Validate Configuration

```bash
terraform validate
```

Checks for syntax errors and validates configuration.

#### 3. Format Code

```bash
terraform fmt -recursive
```

Ensures consistent formatting across all `.tf` files.

#### 4. Plan Infrastructure

```bash
terraform plan -out=tfplan
```

Creates an execution plan showing what will be created/modified/destroyed.

#### 5. Apply Configuration

```bash
terraform apply tfplan
```

Or interactively:
```bash
terraform apply
```

Type `yes` when prompted.

#### 6. Verify Resources

```bash
# List all resources created
terraform state list

# Show specific resource details
terraform show
```

### Post-Deployment Configuration

#### Configure kubectl Access

```bash
aws eks update-kubeconfig \
  --region ap-southeast-1 \
  --name team-7 \
  --profile dev-office-access
```

This updates `~/.kube/config` with cluster credentials.

#### Verify Cluster Access

```bash
# Check nodes
kubectl get nodes

# Check system pods
kubectl get pods -n kube-system

# Get cluster info
kubectl cluster-info

# Check contexts
kubectl config get-contexts
```

Expected output:
```
NAME                                                 STATUS   ROLES    AGE   VERSION
ip-192-168-129-206.ap-southeast-1.compute.internal   Ready    <none>   10m   v1.33.5-eks-113cf36
ip-192-168-161-57.ap-southeast-1.compute.internal    Ready    <none>   10m   v1.33.5-eks-113cf36
```

---

## Bookinfo Application

### Overview

Bookinfo is a sample microservices application from Istio that displays information about a book, similar to a single catalog entry of an online bookstore.

### Architecture

The application consists of 4 microservices:

1. **productpage**: Frontend service, calls details and reviews
2. **details**: Book details service
3. **reviews**: Book reviews service (3 versions)
   - v1: No ratings
   - v2: Ratings with black stars
   - v3: Ratings with red stars
4. **ratings**: Book rating information

### Deployment Steps

#### 1. Create Namespace

```bash
kubectl create namespace bookinfo
```

#### 2. Deploy Application

```bash
kubectl apply -f bookinfo.yaml -n bookinfo
```

This creates:
- 4 Services (ClusterIP)
- 4 ServiceAccounts
- 6 Deployments (1 productpage, 1 details, 3 reviews versions, 1 ratings)

#### 3. Verify Deployment

```bash
# Check pods
kubectl get pods -n bookinfo

# Check services
kubectl get svc -n bookinfo

# Check deployments
kubectl get deployments -n bookinfo

# Get all resources
kubectl get all -n bookinfo
```

Expected output:
```
NAME                                  READY   STATUS    RESTARTS   AGE
pod/details-v1-766844796b-8pd2r       1/1     Running   0          5m
pod/productpage-v1-54bb874995-2vs9v   1/1     Running   0          5m
pod/ratings-v1-5dc79b6bcd-42pdg       1/1     Running   0          5m
pod/reviews-v1-598b896c9d-vgzlw       1/1     Running   0          5m
pod/reviews-v2-556d6457d-mq65s        1/1     Running   0          5m
pod/reviews-v3-564544b4d6-6q5b4       1/1     Running   0          5m
```

#### 4. Test Internal Connectivity

```bash
# Port-forward to productpage
kubectl port-forward -n bookinfo svc/productpage 9080:9080

# Access locally
curl http://localhost:9080/productpage
```

#### 5. Expose to Internet

```bash
kubectl apply -f bookinfo-loadbalancer.yaml
```

This creates an AWS Classic Load Balancer.

#### 6. Get External URL

```bash
kubectl get svc productpage-loadbalancer -n bookinfo

# Or watch until EXTERNAL-IP is assigned
kubectl get svc productpage-loadbalancer -n bookinfo -w
```

Wait for EXTERNAL-IP (may take 2-3 minutes):
```
NAME                       TYPE           EXTERNAL-IP
productpage-loadbalancer   LoadBalancer   a1b2c3d4...elb.amazonaws.com
```

---

## Accessing the Application

### Web Browser Access

Once the LoadBalancer is provisioned:

```bash
# Get the URL
export LB_URL=$(kubectl get svc productpage-loadbalancer -n bookinfo -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

echo "Access the application at: http://$LB_URL/productpage"
```

Open in browser:
```
http://<LOAD-BALANCER-URL>/productpage
```

Example:
```
http://aebd1fae0318541dda9b519065f711ea-1127235190.ap-southeast-1.elb.amazonaws.com/productpage
```

### Features to Test

1. **Page Refresh**: Refresh multiple times to see different review versions (v1, v2, v3)
2. **Normal user**: Click "Normal user" for pre-set user context
3. **Test user**: Click "Test user" for different user context
4. **Sign in**: Test user authentication
5. **Check Details**: Verify details service is working
6. **Check Reviews**: Verify reviews service load balancing

### Viewing in AWS Console

#### Find LoadBalancer

1. Go to AWS Console
2. Navigate to: **EC2 → Load Balancers**
3. Region: **ap-southeast-1** (Singapore)
4. Look for LoadBalancer with name containing the cluster identifier

Or use direct link:
```
https://ap-southeast-1.console.aws.amazon.com/ec2/home?region=ap-southeast-1#LoadBalancers:
```

#### LoadBalancer Details

- **Type**: Classic Load Balancer
- **Scheme**: Internet-facing
- **Listeners**: Port 80 (HTTP)
- **Target**: NodePort on worker nodes
- **Health Check**: TCP health check
- **Availability Zones**: All configured AZs

---

## Monitoring and Logging

### Cluster Monitoring

#### View Cluster Status

```bash
# Cluster info
kubectl cluster-info

# Node status
kubectl get nodes -o wide

# Resource usage (requires metrics-server)
kubectl top nodes
kubectl top pods -n bookinfo
```

#### CloudWatch Integration

EKS automatically sends logs to CloudWatch:

1. Go to **CloudWatch → Log Groups**
2. Look for: `/aws/eks/team-7/cluster`
3. View logs for:
   - API server
   - Audit
   - Authenticator
   - Controller manager
   - Scheduler

#### View Logs

```bash
# Pod logs
kubectl logs <pod-name> -n bookinfo

# Follow logs
kubectl logs -f <pod-name> -n bookinfo

# All pods with label
kubectl logs -l app=productpage -n bookinfo

# Previous container logs (if crashed)
kubectl logs <pod-name> -n bookinfo --previous
```

### Application Monitoring

#### Check Pod Health

```bash
# Describe pod
kubectl describe pod <pod-name> -n bookinfo

# Check events
kubectl get events -n bookinfo --sort-by=.metadata.creationTimestamp

# Check pod resource usage
kubectl top pod <pod-name> -n bookinfo
```

#### Service Endpoints

```bash
# View service endpoints
kubectl get endpoints -n bookinfo

# Describe service
kubectl describe svc productpage -n bookinfo
```

### Metrics Server (Optional)

Install metrics-server for `kubectl top`:

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

---

## Maintenance

### Updating the Cluster

#### Update Kubernetes Version

1. Edit `terraform.tfvars`:
   ```hcl
   cluster_version = "1.34"
   ```

2. Apply changes:
   ```bash
   terraform plan
   terraform apply
   ```

3. Update kubectl config:
   ```bash
   aws eks update-kubeconfig --region ap-southeast-1 --name team-7
   ```

#### Update Node Group

Edit `terraform.tfvars`:
```hcl
node_desired_size = 3  # Scale up
node_instance_types = ["t3.xlarge"]  # Upgrade instance type
```

Apply:
```bash
terraform apply
```

### Scaling Operations

#### Manual Scaling

```bash
# Scale deployment
kubectl scale deployment productpage-v1 -n bookinfo --replicas=3

# View scaling
kubectl get deployment productpage-v1 -n bookinfo -w
```

#### Auto-scaling (HPA)

```bash
# Create HPA
kubectl autoscale deployment productpage-v1 \
  -n bookinfo \
  --cpu-percent=50 \
  --min=1 \
  --max=10

# View HPA
kubectl get hpa -n bookinfo
```

### Backup and Recovery

#### Backup Terraform State

```bash
# Backup state file
cp terraform.tfstate terraform.tfstate.backup.$(date +%Y%m%d)

# Or use remote backend (recommended)
# Configure S3 backend in versions.tf
```

#### Export Kubernetes Resources

```bash
# Export all resources in namespace
kubectl get all -n bookinfo -o yaml > bookinfo-backup.yaml

# Export specific resources
kubectl get deployment -n bookinfo -o yaml > bookinfo-deployments.yaml
kubectl get svc -n bookinfo -o yaml > bookinfo-services.yaml
```

### Regular Maintenance Tasks

#### Weekly Tasks

- Review CloudWatch logs for errors
- Check pod status and restart counts
- Review resource utilization
- Update kubectl config if needed

#### Monthly Tasks

- Review and update Terraform providers
- Review AWS costs
- Check for Kubernetes version updates
- Review security group rules
- Audit IAM permissions

#### As Needed

- Rotate access keys
- Update node AMI
- Review and update node instance types
- Clean up unused resources

---

## Troubleshooting

### Common Issues

#### 1. kubectl Cannot Connect to Cluster

**Symptoms:**
```
Unable to connect to the server: dial tcp: lookup <cluster>: no such host
```

**Solution:**
```bash
# Update kubeconfig
aws eks update-kubeconfig \
  --region ap-southeast-1 \
  --name team-7 \
  --profile dev-office-access

# Verify context
kubectl config current-context

# Check cluster info
kubectl cluster-info
```

#### 2. Pods Stuck in Pending

**Symptoms:**
```
NAME                     READY   STATUS    RESTARTS   AGE
productpage-v1-xxx       0/1     Pending   0          5m
```

**Diagnosis:**
```bash
# Describe pod to see reason
kubectl describe pod <pod-name> -n bookinfo

# Check node resources
kubectl top nodes

# Check events
kubectl get events -n bookinfo
```

**Common Causes:**
- Insufficient cluster resources
- Node not ready
- ImagePullBackOff
- PVC not bound

**Solution:**
```bash
# Scale up nodes (edit terraform.tfvars)
node_desired_size = 3

terraform apply
```

#### 3. LoadBalancer Stuck in Pending

**Symptoms:**
```
NAME                       EXTERNAL-IP
productpage-loadbalancer   <pending>
```

**Diagnosis:**
```bash
# Check service events
kubectl describe svc productpage-loadbalancer -n bookinfo

# Check AWS service limits
aws service-quotas list-service-quotas \
  --service-code elasticloadbalancing \
  --region ap-southeast-1
```

**Solution:**
- Wait 2-3 minutes (normal provisioning time)
- Check AWS CloudFormation console for ELB creation
- Verify IAM permissions for service controller
- Check AWS service limits

#### 4. Application Not Accessible

**Symptoms:**
- LoadBalancer URL returns timeout or connection refused

**Diagnosis:**
```bash
# Check service
kubectl get svc productpage-loadbalancer -n bookinfo

# Check endpoints
kubectl get endpoints productpage-loadbalancer -n bookinfo

# Test internal connectivity
kubectl run -it --rm debug --image=busybox --restart=Never -n bookinfo -- \
  wget -O- http://productpage:9080/productpage
```

**Solution:**
```bash
# Check security group rules
# Verify NodePort is accessible
# Check pod health
kubectl get pods -n bookinfo
kubectl logs <pod-name> -n bookinfo
```

#### 5. Terraform Apply Fails

**Symptoms:**
```
Error: Error creating EKS Cluster: InvalidParameterException
```

**Diagnosis:**
```bash
# Validate configuration
terraform validate

# Check AWS credentials
aws sts get-caller-identity --profile dev-office-access

# Review plan
terraform plan
```

**Solution:**
- Check IAM permissions
- Verify region and availability zones
- Review terraform.tfvars for typos
- Check AWS service limits

#### 6. Node Not Ready

**Symptoms:**
```
NAME                    STATUS     ROLES    AGE
ip-192-168-129-206      NotReady   <none>   10m
```

**Diagnosis:**
```bash
# Describe node
kubectl describe node <node-name>

# Check node logs (requires SSM)
aws ssm start-session --target <instance-id>
journalctl -u kubelet
```

**Solution:**
```bash
# Drain and delete node
kubectl drain <node-name> --ignore-daemonsets --delete-emptydir-data
kubectl delete node <node-name>

# Node group will create new node automatically
```

### Debug Commands

```bash
# Get all resources in namespace
kubectl get all -n bookinfo

# Describe resource
kubectl describe <resource-type> <resource-name> -n bookinfo

# Get events
kubectl get events -n bookinfo --sort-by=.metadata.creationTimestamp

# Execute command in pod
kubectl exec -it <pod-name> -n bookinfo -- /bin/sh

# Port forward for debugging
kubectl port-forward <pod-name> 9080:9080 -n bookinfo

# View logs
kubectl logs <pod-name> -n bookinfo -f

# Check resource quotas
kubectl describe resourcequota -n bookinfo

# Check network policies
kubectl get networkpolicies -n bookinfo
```

### Getting Help

- **Terraform Issues**: Check [Terraform AWS Provider Docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- **EKS Issues**: Review [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- **Kubernetes Issues**: See [Kubernetes Documentation](https://kubernetes.io/docs/)
- **Bookinfo Issues**: Refer to [Istio Bookinfo Docs](https://istio.io/latest/docs/examples/bookinfo/)

---

## Security Considerations

### Network Security

#### Security Groups

The deployment creates restrictive security groups:

- **Cluster Security Group**: Controls EKS control plane access
- **Node Security Group**: Controls worker node traffic
- **ALB Security Group**: Allows ports 80 (HTTP) and 443 (HTTPS) from internet
- **ALB-to-Nodes Rules**: Restricts ALB to only access nodes on port 30000

#### Best Practices

1. **Restrict ALB Access** (Optional for production)

   Add source IP restrictions to ALB security group:
   ```bash
   aws ec2 authorize-security-group-ingress \
     --group-id <alb-security-group-id> \
     --protocol tcp --port 443 \
     --cidr YOUR_IP/32
   ```

2. **Enable VPC Flow Logs**
   ```bash
   aws ec2 create-flow-logs \
     --resource-type VPC \
     --resource-ids <vpc-id> \
     --traffic-type ALL \
     --log-destination-type cloud-watch-logs \
     --log-group-name /aws/vpc/team-7
   ```

3. **Use Private Endpoints** (for production)

   Edit [ekscluster.tf](ekscluster.tf):
   ```hcl
   endpoint_private_access = true
   endpoint_public_access  = false
   ```

### IAM Security

#### Principle of Least Privilege

Review and restrict IAM roles:

```bash
# Audit current permissions
aws iam get-role --role-name <eks-cluster-role>
aws iam list-attached-role-policies --role-name <eks-cluster-role>
```

#### Enable IRSA (IAM Roles for Service Accounts)

```bash
# Associate OIDC provider
eksctl utils associate-iam-oidc-provider \
  --cluster team-7 \
  --region ap-southeast-1 \
  --approve
```

### Secrets Management

#### Use Kubernetes Secrets

```bash
# Create secret
kubectl create secret generic db-credentials \
  -n bookinfo \
  --from-literal=username=admin \
  --from-literal=password=secretpassword

# Use in pod
kubectl set env deployment/productpage-v1 \
  -n bookinfo \
  --from=secret/db-credentials
```

#### AWS Secrets Manager Integration

Install External Secrets Operator:
```bash
helm repo add external-secrets https://charts.external-secrets.io
helm install external-secrets \
  external-secrets/external-secrets \
  -n external-secrets-system \
  --create-namespace
```

### Pod Security

#### Enable Pod Security Standards

```bash
# Add namespace label
kubectl label namespace bookinfo \
  pod-security.kubernetes.io/enforce=restricted \
  pod-security.kubernetes.io/audit=restricted \
  pod-security.kubernetes.io/warn=restricted
```

#### Network Policies

Create network policy to restrict pod communication:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: bookinfo-network-policy
  namespace: bookinfo
spec:
  podSelector:
    matchLabels:
      app: productpage
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - podSelector: {}
    ports:
    - protocol: TCP
      port: 9080
```

### Compliance

#### Enable Audit Logging

Enabled by default in [ekscluster.tf](ekscluster.tf):
```hcl
enabled_cluster_log_types = ["api", "audit", "authenticator"]
```

#### Regular Security Scans

```bash
# Scan images for vulnerabilities
trivy image docker.io/istio/examples-bookinfo-productpage-v1:1.20.3
```

---

## Cost Optimization

### Current Costs (Estimated)

Based on `terraform.tfvars` configuration with HTTPS setup:

| Resource | Specification | Monthly Cost (USD) |
|----------|---------------|-------------------|
| EKS Cluster | Control Plane | $73.00 |
| EC2 Instances | 2 x t3.large | $120.00 |
| EBS Volumes | 2 x 80 GB gp2 | $16.00 |
| Application Load Balancer | ALB + LCU | $16-20.00 |
| Route53 Hosted Zone | 1 zone | $0.50 |
| Route53 Queries | ~1M queries | $0.40 |
| ACM SSL Certificate | Wildcard cert | **FREE** |
| NAT Gateway | 1 NAT | $32.00 |
| Data Transfer | ~100 GB | $9.00 |
| **Total** | | **~$267-271/month** |

*Note: Costs vary by region and usage patterns*

**HTTPS adds only ~$1-2/month** (Route53) - the SSL certificate is completely FREE!

### Cost Optimization Strategies

#### 1. Use Spot Instances

Edit [node_group.tf](node_group.tf) to add spot instances:
```hcl
capacity_type = "SPOT"
```

Potential savings: **Up to 70%** on EC2 costs

#### 2. Right-size Instances

For development/testing:
```hcl
node_instance_types = ["t3.medium"]  # Save ~50% on EC2
```

#### 3. Use Auto-scaling

Reduce idle capacity:
```hcl
node_desired_size = 1
node_min_size     = 1
node_max_size     = 3
```

#### 4. Schedule Cluster Downtime

For non-production:
```bash
# Scale down after hours
kubectl scale deployment --all --replicas=0 -n bookinfo

# Or delete cluster
terraform destroy
```

#### 5. Use Application Load Balancer

Replace Classic LB with ALB for multiple applications:
- Classic ELB: $18/month
- ALB: $16/month + $0.008/LCU-hour

#### 6. Enable EBS gp3 Volumes

```hcl
volume_type = "gp3"  # 20% cheaper than gp2
```

#### 7. Use Reserved Instances

For production:
- 1-year commitment: **Save 40%**
- 3-year commitment: **Save 60%**

### Cost Monitoring

#### Set Up Billing Alerts

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name eks-billing-alert \
  --alarm-description "Alert when EKS costs exceed $300" \
  --metric-name EstimatedCharges \
  --namespace AWS/Billing \
  --statistic Maximum \
  --period 86400 \
  --threshold 300 \
  --comparison-operator GreaterThanThreshold
```

#### Use AWS Cost Explorer

1. Go to AWS Console → Cost Explorer
2. Filter by:
   - Service: EC2, EKS
   - Tag: kubernetes.io/cluster/team-7

#### Tag Resources

All Terraform resources are auto-tagged with:
- `kubernetes.io/cluster/team-7: owned`
- `Name: <resource-name>`

Add custom tags in `terraform.tfvars`:
```hcl
common_tags = {
  Environment = "Development"
  Team        = "Platform"
  CostCenter  = "Engineering"
}
```

---

## Cleanup

### Delete Application

```bash
# Delete LoadBalancer first (important!)
kubectl delete -f bookinfo-loadbalancer.yaml

# Wait for LoadBalancer deletion (check AWS console)
# This prevents orphaned ELB resources

# Delete application
kubectl delete -f bookinfo.yaml -n bookinfo

# Delete namespace
kubectl delete namespace bookinfo
```

### Destroy Infrastructure

```bash
# Review what will be destroyed
terraform plan -destroy

# Destroy all resources
terraform destroy
```

Type `yes` when prompted.

**Important:**
- Ensure LoadBalancer is deleted first
- Backup any important data
- Verify all resources are deleted in AWS console

### Verify Cleanup

```bash
# Check for remaining resources
aws eks list-clusters --region ap-southeast-1

aws ec2 describe-instances \
  --filters "Name=tag:kubernetes.io/cluster/team-7,Values=owned" \
  --region ap-southeast-1

aws elb describe-load-balancers --region ap-southeast-1
aws elbv2 describe-load-balancers --region ap-southeast-1

# Check VPC
aws ec2 describe-vpcs \
  --filters "Name=tag:Name,Values=team-7-cluster-vpc" \
  --region ap-southeast-1
```

### Manual Cleanup (if needed)

If `terraform destroy` fails:

1. **Delete LoadBalancers manually** in AWS Console
2. **Delete security groups** attached to ENIs
3. **Retry terraform destroy**:
   ```bash
   terraform destroy -refresh=false
   ```

4. **Force delete stuck resources**:
   ```bash
   terraform state rm <resource>
   ```

---

