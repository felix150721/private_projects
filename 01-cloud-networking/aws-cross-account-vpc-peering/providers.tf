provider "aws" {
  # Configuration options
  alias   = "fe_aws"
  profile = "fe_peering_access"
  region  = var.fe_region
}

provider "aws" {
  # Configuration options
  alias   = "be_aws"
  profile = "be_peering_access"
  region  = var.be_region
}