# ============================================================
# GitLab Application CI/CD - ECR Push IAM Role
# Project: AWS EKS E-Commerce DevSecOps
# ============================================================

data "aws_caller_identity" "ecr_push" {}

locals {
  ecr_push_account_id = data.aws_caller_identity.ecr_push.account_id

  ecr_productpage_repository_arn = format(
    "arn:aws:ecr:us-east-1:%s:repository/ecommerce-dev/productpage",
    local.ecr_push_account_id
  )

  ecr_reviews_repository_arn = format(
    "arn:aws:ecr:us-east-1:%s:repository/ecommerce-dev/reviews-v1",
    local.ecr_push_account_id
  )

  ecr_details_repository_arn = format(
    "arn:aws:ecr:us-east-1:%s:repository/ecommerce-dev/details",
    local.ecr_push_account_id
  )

  ecr_ratings_repository_arn = format(
    "arn:aws:ecr:us-east-1:%s:repository/ecommerce-dev/ratings",
    local.ecr_push_account_id
  )

}

# ------------------------------------------------------------
# 1. Trust GitLab OIDC only for our main branch
# ------------------------------------------------------------
data "aws_iam_policy_document" "gitlab_ecr_trust" {
  statement {
    sid     = "AllowGitLabMainBranch"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"
      identifiers = [
        "arn:aws:iam::${local.ecr_push_account_id}:oidc-provider/gitlab.com"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "gitlab.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "gitlab.com:sub"
      values = [
        "project_path:zinmoe-tech/aws-eks-ecommerce-devsecops:ref_type:branch:ref:main"
      ]
    }
  }
}

# ------------------------------------------------------------
# 2. Create IAM role
# ------------------------------------------------------------
resource "aws_iam_role" "gitlab_ecr_push" {
  name               = "gitlab-ecommerce-ecr-push-dev"
  assume_role_policy = data.aws_iam_policy_document.gitlab_ecr_trust.json

  tags = {
    Project     = "ecommerce-devsecops"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

# ------------------------------------------------------------
# 3. ECR permissions
# ------------------------------------------------------------
data "aws_iam_policy_document" "ecr_push" {
  statement {
    sid     = "GetECRAuthorization"
    effect  = "Allow"
    actions = ["ecr:GetAuthorizationToken"]

    resources = ["*"]
  }

  statement {
    sid    = "PushServiceImages"
    effect = "Allow"

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer", # BuildKit reads existing layers while pushing
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:BatchGetImage"
    ]

    resources = [
      local.ecr_productpage_repository_arn,
      local.ecr_reviews_repository_arn,
      local.ecr_details_repository_arn,
      local.ecr_ratings_repository_arn
    ]
  }
}

# ------------------------------------------------------------
# 4. Create customer-managed policy
# ------------------------------------------------------------
resource "aws_iam_policy" "ecr_push" {
  name   = "ecommerce-gitlab-ecr-push-dev"
  policy = data.aws_iam_policy_document.ecr_push.json
}

# ------------------------------------------------------------
# 5. Attach policy to GitLab ECR role
# ------------------------------------------------------------
resource "aws_iam_role_policy_attachment" "ecr_push" {
  role       = aws_iam_role.gitlab_ecr_push.name
  policy_arn = aws_iam_policy.ecr_push.arn
}

# ------------------------------------------------------------
# 6. Output the role ARN
# ------------------------------------------------------------
output "gitlab_ecr_push_role_arn" {
  value = aws_iam_role.gitlab_ecr_push.arn
}
