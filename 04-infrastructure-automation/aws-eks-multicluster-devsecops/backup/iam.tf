# Create GitLab OIDC and IAM role

resource "aws_iam_openid_connect_provider" "gitlab" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]
}

data "aws_iam_policy_document" "gitlab_trust" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]

    principals {
      type = "Federated"
      identifiers = [
        aws_iam_openid_connect_provider.gitlab.arn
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
        "project_path:${var.gitlab_project_path}:ref_type:branch:ref:main"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "gitlab.com:project_id"
      values   = [var.gitlab_project_id]
    }

    condition {
      test     = "StringEquals"
      variable = "gitlab.com:namespace_id"
      values   = [var.gitlab_namespace_id]
    }

    condition {
      test     = "StringEquals"
      variable = "gitlab.com:ref_protected"
      values   = ["true"]
    }
  }
}


### Role For Gitlab
resource "aws_iam_role" "gitlab_terraform" {
  name = "gitlab-ecommerce-terraform-dev"

  assume_role_policy = (
    data.aws_iam_policy_document.gitlab_trust.json
  )
}

data "aws_iam_policy_document" "state_access" {
  statement {
    sid     = "ListStateBucket"
    effect  = "Allow"
    actions = ["s3:ListBucket"]
    resources = [
      aws_s3_bucket.terraform_state.arn
    ]
  }

  statement {
    sid    = "ReadWriteDevState"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]

    resources = [
      "${aws_s3_bucket.terraform_state.arn}/dev/*"
    ]
  }

  statement {
    sid    = "ManageDevLocks"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]

    resources = [
      "${aws_s3_bucket.terraform_state.arn}/dev/*.tflock"
    ]
  }
}

resource "aws_iam_policy" "state_access" {
  name   = "ecommerce-terraform-state-dev"
  policy = data.aws_iam_policy_document.state_access.json
}

resource "aws_iam_role_policy_attachment" "state_access" {
  role       = aws_iam_role.gitlab_terraform.name
  policy_arn = aws_iam_policy.state_access.arn
}
