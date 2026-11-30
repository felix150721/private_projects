######################################################
# AMI Outputs
######################################################
# These outputs display the AMI IDs and Vault versions
# from HCP Packer channels

# ------------------------------
# Production AMI Outputs
# ------------------------------

# output "production_ami_id_seoul" {
#   description = "Production AMI ID in Seoul region (Spoke 2)"
#   value       = data.hcp_packer_artifact.vault_ubuntu_ami_production_seoul.external_identifier
# }

# output "production_ami_id_tokyo" {
#   description = "Production AMI ID in Tokyo region (Spoke 1)"
#   value       = data.hcp_packer_artifact.vault_ubuntu_ami_staging_tokyo.external_identifier
# }

# output "production_vault_version_seoul" {
#   description = "Vault version in production AMI (Seoul)"
#   value       = lookup(data.hcp_packer_artifact.vault_ubuntu_ami_production.labels, "VaultVersion", "unknown")
# }

# output "production_version_fingerprint" {
#   description = "HCP Packer version fingerprint for production"
#   value       = data.hcp_packer_artifact.vault_ubuntu_ami_production.version_fingerprint
# }

# ------------------------------
# Staging AMI Outputs
# ------------------------------

# output "staging_ami_id_seoul" {
#   description = "Staging AMI ID in Seoul region (Spoke 2)"
#   value       = data.hcp_packer_artifact.vault_ubuntu_ami_staging.external_identifier
# }

# output "staging_ami_id_tokyo" {
#   description = "Staging AMI ID in Tokyo region (Spoke 1)"
#   value       = data.hcp_packer_artifact.vault_ubuntu_ami_staging_tokyo.external_identifier
# }

# output "staging_vault_version_seoul" {
#   description = "Vault version in staging AMI (Seoul)"
#   value       = lookup(data.hcp_packer_artifact.vault_ubuntu_ami_staging.labels, "VaultVersion", "unknown")
# }

# output "staging_version_fingerprint" {
#   description = "HCP Packer version fingerprint for staging"
#   value       = data.hcp_packer_artifact.vault_ubuntu_ami_staging.version_fingerprint
# }
