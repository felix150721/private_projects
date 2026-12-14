######################################################
# HCP Packer Production Channel Data Sources
######################################################
# These data sources retrieve production AMI information

# Production AMI for Spoke 2 - Tokyo region (ap-northeast-2)
data "hcp_packer_artifact" "vault_ubuntu_ami_production_seoul" {
  count        = var.enable_hcp ? 1 : 0
  bucket_name  = var.packer_bucket_name
  channel_name = var.production_channel
  platform     = "aws"
  region       = var.spoke2_region
}
