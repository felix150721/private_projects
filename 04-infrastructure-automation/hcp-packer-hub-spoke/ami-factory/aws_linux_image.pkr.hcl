# ==========================================
# HCP Packer registry settings
# ==========================================
hcp_packer_registry {
  bucket_name = "vault-ubuntu-ami"
  description = "Ubuntu AMI with HashiCorp Vault CLI pre-installed for multi-region deployment"

  bucket_labels = {
    "os"         = "ubuntu"
    "vault-type" = "cli"
    "purpose"    = "vault-client"
    "team"       = "dev-sec-ops"
  }

  build_labels = {
    "build-time"     = timestamp()
    "build-source"   = basename(path.cwd)
    "ubuntu-version" = "24.04"
    "ami-type"       = "vault-cli"
  }
}

# ==========================================
# Tokyo AMI source (Spoke1)
# ==========================================
source "amazon-ebs" "japan-vault-ubuntu-image" {
  ami_name      = "${var.owner}-tokyo-vault-cli-{{timestamp}}"
  profile       = var.spoke1_aws_profile
  region        = var.spoke1_aws_region
  instance_type = var.aws_instance_type
  ssh_username  = "ubuntu"

  source_ami_filter {
    filters = {
      "virtualization-type" = "hvm"
      "name"                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      "root-device-type"    = "ebs"
    }
    owners      = [var.ami_owner_id]
    most_recent = true
  }

  ami_users = [var.spoke1_aws_account]   # Spoke1 account
  tags = {
    Name         = "${var.owner}-tokyo-vault-cli-{{timestamp}}"
    VaultVersion = var.vault_version
  }
}

# ==========================================
# Seoul AMI source (Spoke2)
# ==========================================
source "amazon-ebs" "korea-vault-ubuntu-image" {
  ami_name      = "${var.owner}-seoul-vault-cli-{{timestamp}}"
  profile       = var.spoke2_aws_profile
  region        = var.spoke2_aws_region
  instance_type = var.aws_instance_type
  ssh_username  = "ubuntu"

  source_ami_filter {
    filters = {
      "virtualization-type" = "hvm"
      "name"                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      "root-device-type"    = "ebs"
    }
    owners      = [var.ami_owner_id]
    most_recent = true
  }

  ami_users = [var.spoke2_aws_account]   # Spoke2 account
  tags = {
    Name         = "${var.owner}-seoul-vault-cli-{{timestamp}}"
    VaultVersion = var.vault_version
  }
}

# ==========================================
# Build block
# ==========================================
build {
  sources = [
    "source.amazon-ebs.japan-vault-ubuntu-image",
    "source.amazon-ebs.korea-vault-ubuntu-image"
  ]

  provisioner "shell" {
    environment_vars = [
      "VAULT_VERSION=${var.vault_version}"
    ]
    inline = [
      "sleep 10",

      # Update system packages
      "sudo apt-get update",

      # Install required packages
      "sudo apt-get install -y wget curl unzip gpg",

      # Download and install specific Vault version
      "echo \"Installing Vault CLI version: $VAULT_VERSION\"",
      "wget https://releases.hashicorp.com/vault/$VAULT_VERSION/vault_$${VAULT_VERSION}_linux_amd64.zip",

      # Verify checksum (optional but recommended)
      "wget https://releases.hashicorp.com/vault/$VAULT_VERSION/vault_$${VAULT_VERSION}_SHA256SUMS",
      "wget https://releases.hashicorp.com/vault/$VAULT_VERSION/vault_$${VAULT_VERSION}_SHA256SUMS.sig",

      # Import HashiCorp GPG key for verification
      "curl -s https://keybase.io/hashicorp/pgp_keys.asc | gpg --import",

      # Verify signature (optional but recommended for production)
      "gpg --verify vault_$${VAULT_VERSION}_SHA256SUMS.sig vault_$${VAULT_VERSION}_SHA256SUMS",

      # Verify checksum
      "grep vault_$${VAULT_VERSION}_linux_amd64.zip vault_$${VAULT_VERSION}_SHA256SUMS | sha256sum -c",

      # Extract and install Vault
      "unzip vault_$${VAULT_VERSION}_linux_amd64.zip",
      "sudo mv vault /usr/local/bin/",
      "sudo chmod +x /usr/local/bin/vault",

      # Create symlink for system-wide access
      "sudo ln -sf /usr/local/bin/vault /usr/bin/vault",

      # Verify installation
      "vault version",

      # Install additional useful tools
      "sudo apt-get install -y jq tree htop",

      # Clean up downloaded files
      "rm -f vault_$${VAULT_VERSION}_linux_amd64.zip",
      "rm -f vault_$${VAULT_VERSION}_SHA256SUMS*",

      # Clean up package cache
      "sudo apt-get clean",
      "sudo apt-get autoremove -y"
    ]
  }
}