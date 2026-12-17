# Define permissions for runner infrastructure provisioning
resource "aws_iam_policy" "runner-policy" {

  name        = "github-runner-policy-${var.environment}"
  description = "Permissions for AWS infrastructure provisioning using runner"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [

      # Allow runner to list the remote state bucket
      {
        Sid    = "runnerStateBucket"
        Effect = "Allow"

        Action = [
          "s3:ListBucket"
        ]

        Resource = aws_s3_bucket.tfstate-bucket.arn
      },

      # Allow runner to read and update the state file
      {
        Sid    = "runnerStateAccess"
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]

        Resource = "${aws_s3_bucket.tfstate-bucket.arn}/dev/runner.tfstate"
      },

      # Allow runner to acquire and release the state lock
      {
        Sid    = "runnerStateLocking"
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]

        Resource = "${aws_s3_bucket.tfstate-bucket.arn}/dev/runner.tfstate.tflock"
      },

      # Read EC2 and VPC resource information
      {
        Sid    = "EC2ReadAccess"
        Effect = "Allow"

        Action = [
          "ec2:Describe*"
        ]

        Resource = "*"
      },

      # Provision VPC networking resources
      {
        Sid    = "VPCProvisioning"
        Effect = "Allow"

        Action = [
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

          "ec2:CreateNatGateway",
          "ec2:DeleteNatGateway",

          "ec2:AllocateAddress",
          "ec2:ReleaseAddress",

          "ec2:CreateRouteTable",
          "ec2:DeleteRouteTable",
          "ec2:AssociateRouteTable",
          "ec2:DisassociateRouteTable",
          "ec2:ReplaceRouteTableAssociation",

          "ec2:CreateRoute",
          "ec2:DeleteRoute",
          "ec2:ReplaceRoute",

          "ec2:CreateSecurityGroup",
          "ec2:DeleteSecurityGroup",
          "ec2:AuthorizeSecurityGroupIngress",
          "ec2:AuthorizeSecurityGroupEgress",
          "ec2:RevokeSecurityGroupIngress",
          "ec2:RevokeSecurityGroupEgress",
          "ec2:ModifySecurityGroupRules",

          "ec2:CreateTags",
          "ec2:DeleteTags"
        ]

        Resource = "*"

        Condition = {
          StringEquals = {
            "aws:RequestedRegion" = var.aws_region
          }
        }
      },

      # Provision the EKS cluster and managed node groups
      {
        Sid    = "EKSProvisioning"
        Effect = "Allow"

        Action = [
          "eks:CreateCluster",
          "eks:DescribeCluster",
          "eks:DeleteCluster",
          "eks:UpdateClusterConfig",
          "eks:UpdateClusterVersion",
          "eks:DescribeUpdate",
          "eks:ListUpdates",

          "eks:CreateNodegroup",
          "eks:DescribeNodegroup",
          "eks:DeleteNodegroup",
          "eks:UpdateNodegroupConfig",
          "eks:UpdateNodegroupVersion",
          "eks:ListNodegroups",

          "eks:CreateAddon",
          "eks:DescribeAddon",
          "eks:DeleteAddon",
          "eks:UpdateAddon",
          "eks:ListAddons",

          "eks:CreateAccessEntry",
          "eks:DescribeAccessEntry",
          "eks:DeleteAccessEntry",
          "eks:UpdateAccessEntry",
          "eks:ListAccessEntries",

          "eks:AssociateAccessPolicy",
          "eks:DisassociateAccessPolicy",
          "eks:ListAssociatedAccessPolicies",

          "eks:TagResource",
          "eks:UntagResource",
          "eks:ListTagsForResource"
        ]

        Resource = [
          "arn:${data.aws_partition.current.partition}:eks:${var.aws_region}:${var.aws_account_id}:cluster/${var.eks_cluster_name}",
          "arn:${data.aws_partition.current.partition}:eks:${var.aws_region}:${var.aws_account_id}:nodegroup/${var.eks_cluster_name}/*/*",
          "arn:${data.aws_partition.current.partition}:eks:${var.aws_region}:${var.aws_account_id}:addon/${var.eks_cluster_name}/*/*",
          "arn:${data.aws_partition.current.partition}:eks:${var.aws_region}:${var.aws_account_id}:access-entry/${var.eks_cluster_name}/*"
        ]
      },

      # Read general EKS service information
      {
        Sid    = "EKSReadAccess"
        Effect = "Allow"

        Action = [
          "eks:ListClusters",
          "eks:DescribeAddonVersions",
          "eks:DescribeAddonConfiguration",
          "eks:ListAccessPolicies"
        ]

        Resource = "*"
      },

      # Provision ECR repositories
      {
        Sid    = "ECRProvisioning"
        Effect = "Allow"

        Action = [
          "ecr:CreateRepository",
          "ecr:DeleteRepository",
          "ecr:DescribeRepositories",
          "ecr:ListTagsForResource",
          "ecr:TagResource",
          "ecr:UntagResource",
          "ecr:PutImageScanningConfiguration",
          "ecr:PutImageTagMutability",

          "ecr:PutLifecyclePolicy",
          "ecr:GetLifecyclePolicy",
          "ecr:DeleteLifecyclePolicy"
        ]

        Resource = "arn:${data.aws_partition.current.partition}:ecr:${var.aws_region}:${var.aws_account_id}:repository/${var.ecr_prefix}/*"
      },

      # Create and manage dedicated EKS infrastructure roles
      {
        Sid    = "EKSInfrastructureRoles"
        Effect = "Allow"

        Action = [
          "iam:CreateRole",
          "iam:GetRole",
          "iam:DeleteRole",
          "iam:UpdateAssumeRolePolicy",
          "iam:TagRole",
          "iam:UntagRole",
          "iam:ListRoleTags",
          "iam:ListRolePolicies",
          "iam:ListAttachedRolePolicies"
        ]

        Resource = [
          "arn:${data.aws_partition.current.partition}:iam::${var.aws_account_id}:role/${var.eks_cluster_name}-cluster-role",
          "arn:${data.aws_partition.current.partition}:iam::${var.aws_account_id}:role/${var.eks_cluster_name}-node-role"
        ]
      },

      # Attach only approved AWS-managed EKS policies
      {
        Sid    = "EKSManagedPolicyAttachments"
        Effect = "Allow"

        Action = [
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy"
        ]

        Resource = [
          "arn:${data.aws_partition.current.partition}:iam::${var.aws_account_id}:role/${var.eks_cluster_name}-cluster-role",
          "arn:${data.aws_partition.current.partition}:iam::${var.aws_account_id}:role/${var.eks_cluster_name}-node-role"
        ]

        Condition = {
          ArnEquals = {
            "iam:PolicyARN" = [
              "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSClusterPolicy",
              "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSWorkerNodePolicy",
              "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly",
              "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKS_CNI_Policy"
            ]
          }
        }
      },

      # Allow the approved EKS roles to be passed to AWS services
      {
        Sid    = "EKSPassRole"
        Effect = "Allow"

        Action = [
          "iam:PassRole"
        ]

        Resource = [
          "arn:${data.aws_partition.current.partition}:iam::${var.aws_account_id}:role/${var.eks_cluster_name}-cluster-role",
          "arn:${data.aws_partition.current.partition}:iam::${var.aws_account_id}:role/${var.eks_cluster_name}-node-role"
        ]

        Condition = {
          StringEquals = {
            "iam:PassedToService" = [
              "eks.amazonaws.com",
              "ec2.amazonaws.com"
            ]
          }
        }
      },

      # Allow required AWS service-linked roles
      {
        Sid    = "CreateServiceLinkedRoles"
        Effect = "Allow"

        Action = [
          "iam:CreateServiceLinkedRole"
        ]

        Resource = "*"

        Condition = {
          StringEquals = {
            "iam:AWSServiceName" = [
              "eks.amazonaws.com",
              "eks-nodegroup.amazonaws.com",
              "autoscaling.amazonaws.com"
            ]
          }
        }
      },

      # Read CloudWatch log group information
      {
        Sid    = "CloudWatchReadAccess"
        Effect = "Allow"

        Action = [
          "logs:DescribeLogGroups"
        ]

        Resource = "*"
      },

      # Manage EKS control plane log groups
      {
        Sid    = "EKSLogGroupManagement"
        Effect = "Allow"

        Action = [
          "logs:CreateLogGroup",
          "logs:DeleteLogGroup",
          "logs:PutRetentionPolicy",
          "logs:DeleteRetentionPolicy",
          "logs:TagResource",
          "logs:UntagResource",
          "logs:ListTagsForResource"
        ]

        Resource = [
          "arn:${data.aws_partition.current.partition}:logs:${var.aws_region}:${var.aws_account_id}:log-group:/aws/eks/${var.eks_cluster_name}/cluster",
          "arn:${data.aws_partition.current.partition}:logs:${var.aws_region}:${var.aws_account_id}:log-group:/aws/eks/${var.eks_cluster_name}/cluster:*"
        ]
      }
    ]
  })

  tags = {
    Name    = "github-runner-policy-${var.environment}"
    Purpose = "Infrastructure Provisioning Permissions"
  }
}


# Allow runner to verify and list the S3 bucket
{
  Sid    = "RunnerStateBucket"
  Effect = "Allow"

  Action = [
    "s3:ListBucket",
    "s3:GetBucketLocation"
  ]

  Resource = aws_s3_bucket.tfstate-bucket.arn
},

# Allow runner to read and update Cluster 1 state
{
  Sid    = "RunnerStateAccess"
  Effect = "Allow"

  Action = [
    "s3:GetObject",
    "s3:PutObject"
  ]

  Resource = "${aws_s3_bucket.tfstate-bucket.arn}/dev/cluster-01.tfstate"
},

# Allow runner to acquire and release the state lock
{
  Sid    = "RunnerStateLocking"
  Effect = "Allow"

  Action = [
    "s3:GetObject",
    "s3:PutObject",
    "s3:DeleteObject"
  ]

  Resource = "${aws_s3_bucket.tfstate-bucket.arn}/dev/cluster-01.tfstate.tflock"
},

# Allow runner to upload and download Terraform plans
{
  Sid    = "RunnerPlanAccess"
  Effect = "Allow"

  Action = [
    "s3:GetObject",
    "s3:PutObject"
  ]

  Resource = "${aws_s3_bucket.tfstate-bucket.arn}/plans/dev/cluster-01/*"
},