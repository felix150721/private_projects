provider "aws" {
  region  = var.log_region
  profile = var.log_aws_profile
  alias = "log_center"
}

provider "aws" {
  region  = var.spoke1_region
  profile = var.spoke1_aws_profile
  alias   = "spoke1"
}

provider "aws" {
  region  = var.spoke2_region
  profile = var.spoke2_aws_profile
  alias   = "spoke2"
}

# provider "hcp" {
#   project_id    = var.hcp_project_id    # HCP_PROJECT_ID (optional, if not using organization default)
#   client_id     = var.hcp_client_id     # HCP_CLIENT_ID
#   client_secret = var.hcp_client_secret # HCP_CLIENT_SECRET
# }
