data "aws_iam_policy_document" "ecr_management" {
  statement {
    sid    = "ManageEcommerceRepositories"
    effect = "Allow"

    actions = [
      "ecr:CreateRepository",
      "ecr:DeleteRepository",
      "ecr:DescribeRepositories",
      "ecr:ListTagsForResource",
      "ecr:TagResource",
      "ecr:UntagResource",
      "ecr:PutImageTagMutability",
      "ecr:PutImageScanningConfiguration",
      "ecr:PutLifecyclePolicy",
      "ecr:GetLifecyclePolicy",
      "ecr:DeleteLifecyclePolicy"
    ]

    resources = [
      "arn:aws:ecr:us-east-1:122610519603:repository/ecommerce-dev/*"
    ]
  }

  statement {
    sid    = "ReadEcrConfiguration"
    effect = "Allow"

    actions = [
      "ecr:DescribeRegistry"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "ecr_management" {
  name   = "ecommerce-terraform-ecr-dev"
  policy = data.aws_iam_policy_document.ecr_management.json
}

resource "aws_iam_role_policy_attachment" "ecr_management" {
  role       = aws_iam_role.gitlab_terraform.name
  policy_arn = aws_iam_policy.ecr_management.arn
}
