# # Default AWS Provider (required when using aliased providers)
# provider "aws" {
#   profile = "project-admin"
#   region  = var.spoke01_region
# }

provider "aws" {
  # Configuration options
  alias   = "spoke01_aws"
  profile = "project-admin"
  region  = var.spoke01_region
}

provider "aws" {
  # Configuration options
  alias   = "hub_aws"
  profile = "s3-vpc-access"
  region  = var.hub_region
}

provider "hcp" {
  # Authentication can be done via environment variables:
  project_id    = var.hcp_project_id    # HCP_PROJECT_ID (optional, if not using organization default)
  client_id     = var.hcp_client_id     # HCP_CLIENT_ID
  client_secret = var.hcp_client_secret # HCP_CLIENT_SECRET
}