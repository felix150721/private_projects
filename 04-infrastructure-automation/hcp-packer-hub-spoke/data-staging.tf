######################################################
# HCP Packer Staging Channel Data Sources
######################################################
# These data sources retrieve staging AMI information

# Staging AMI for Spoke 1 - Tokyo region (ap-northeast-1)
data "hcp_packer_artifact" "vault_ubuntu_ami_staging_tokyo" {
  count        = var.enable_hcp ? 1 : 0
  bucket_name  = var.packer_bucket_name
  channel_name = var.staging_channel
  platform     = "aws"
  region       = var.spoke1_region
}
