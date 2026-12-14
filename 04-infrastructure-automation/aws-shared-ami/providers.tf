# # Default AWS Provider (required when using aliased providers)
# provider "aws" {
#   profile = "project-admin"
#   region  = var.spoke01_region
# }
provider "aws" {
  # Configuration options
  alias   = "ami_factory_aws"
  profile = "frontend-office-access"
  region  = var.ami_region
}

provider "aws" {
  # Configuration options
  alias   = "spoke01_aws"
  profile = var.spoke01-profile
  region  = var.spoke01_region
}

provider "aws" {
  # Configuration options
  alias   = "spoke02_aws"
  profile = var.spoke02-profile
  region  = var.spoke02_region
}

# provider "hcp" {
#   # Authentication can be done via environment variables:
#   project_id    = var.hcp_project_id    # HCP_PROJECT_ID (optional, if not using organization default)
#   client_id     = var.hcp_client_id     # HCP_CLIENT_ID
#   client_secret = var.hcp_client_secret # HCP_CLIENT_SECRET
# }