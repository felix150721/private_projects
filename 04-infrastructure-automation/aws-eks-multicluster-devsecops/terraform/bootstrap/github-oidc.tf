# Configure GitHub Actions as an AWS OIDC identity provider
resource "aws_iam_openid_connect_provider" "github-oidc" {

  url = "https://token.actions.githubusercontent.com"

  # Allow GitHub Actions to request temporary AWS credentials
  client_id_list = [
    "sts.amazonaws.com"
  ]

  tags = {
    Name    = "github-actions-oidc"
    Purpose = "GitHub Actions Authentication"
  }
}