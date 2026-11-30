provider "aws" {
  # Configuration options
  profile = "your-profile"
  region  = var.region
}

provider "hcp" {
  # Authentication can be done via environment variables:
  project_id    = var.hcp_project_id    # HCP_PROJECT_ID (optional, if not using organization default)
  client_id     = var.hcp_client_id     # HCP_CLIENT_ID
  client_secret = var.hcp_client_secret # HCP_CLIENT_SECRET
}
