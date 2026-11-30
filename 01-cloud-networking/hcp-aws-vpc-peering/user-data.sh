#!/bin/bash
set -e
exec > >(tee /var/log/user-data.log)
exec 2>&1

echo "Starting user data script..."

# Show AWS CLI version
aws --version

# Set hostname
hostnamectl set-hostname private-instance
echo "preserve_hostname: true" >> /etc/cloud/cloud.cfg

# Install unzip if not present
yum install -y unzip

# Work in /tmp directory (proper permissions)
cd /tmp

# Download vault from S3
aws s3 cp s3://s3-bucket-ap-southeast-1-20251007/vault_1.20.0_linux_amd64.zip ./

# Unzip vault
unzip vault_1.20.0_linux_amd64.zip

# Move to /usr/local/bin
mv vault /usr/local/bin/

# Make executable
chmod +x /usr/local/bin/vault

# Verify installation
vault version

# Update AWS CLI
yum update -y aws-cli

# Cleanup
rm -f /tmp/vault_1.20.0_linux_amd64.zip

echo "AWS CLI setup complete"
echo "Vault installation complete"
echo "Installation complete at $(date)" > /var/log/awscli-install.log

# Verify
which vault
vault --version