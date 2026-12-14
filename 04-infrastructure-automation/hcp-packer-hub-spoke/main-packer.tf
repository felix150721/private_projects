# ------------------------------
# Create a production channel
# ------------------------------
resource "hcp_packer_channel" "production_channel" {
  count       = var.enable_hcp ? 1 : 0
  bucket_name = var.packer_bucket_name
  project_id  = var.hcp_project_id
  name        = var.production_channel
}

# ------------------------------
# Create a staging channel
# ------------------------------
resource "hcp_packer_channel" "staging_channel" {
  count       = var.enable_hcp ? 1 : 0
  bucket_name = var.packer_bucket_name
  project_id  = var.hcp_project_id
  name        = var.staging_channel
}

# ------------------------------
# Channel Assignments
# ------------------------------
# Assigns Vault 1.19.4+ent AMI to channels

resource "hcp_packer_channel_assignment" "production" {
  count               = var.enable_hcp ? 1 : 0
  bucket_name         = var.packer_bucket_name
  channel_name        = hcp_packer_channel.production_channel[0].name
  version_fingerprint = var.production_version_fingerprint
  depends_on          = [hcp_packer_channel.production_channel]
}

resource "hcp_packer_channel_assignment" "staging" {
  count               = var.enable_hcp ? 1 : 0
  bucket_name         = var.packer_bucket_name
  channel_name        = hcp_packer_channel.staging_channel[0].name
  version_fingerprint = var.staging_version_fingerprint
  depends_on          = [hcp_packer_channel.staging_channel]
}