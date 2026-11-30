# Complete Workflow: Managing Vault Versions with HCP Packer

## Overview

This workflow allows you to:
- Use **Vault 1.19.x** in production
- Test **Vault 1.20.x** in staging
- Promote staging to production when ready

## Architecture

```
┌─────────────────────────────────────────────────────┐
│  Step 1: Build AMIs with Different Vault Versions  │
│  • Production: Vault 1.19.10+ent                    │
│  • Staging:    Vault 1.20.4+ent                     │
└─────────────────────────────────────────────────────┘
                         ↓
         ┌───────────────────────────────┐
         │   HCP Packer Registry         │
         │  (vault-ubuntu-ami bucket)    │
         └───────────────────────────────┘
                         ↓
         ┌───────────────┬───────────────┐
         │               │               │
    Production       Staging          Recently
    Channel          Channel           Update
    (v1.19.x)        (v1.20.x)        (latest)
         │               │
         ↓               ↓
  Instance01        Instance02
  (Production)      (Staging)
```

## Step 1: Build Production AMI (Vault 1.19.x)

```bash
cd ami-factory

# Option 1: Use the build script (recommended)
./build-production.sh

# Option 2: Manual build
packer init .
packer build -var-file="production.pkrvars.hcl" .
```

**What this does:**
- Builds AMIs in both Tokyo (ap-northeast-1) and Seoul (ap-northeast-2) regions
- Installs Vault CLI version **1.19.10+ent**
- Tags AMI with VaultVersion label
- Publishes to HCP Packer registry with a unique version fingerprint

**Output example:**
```
Build 'amazon-ebs.japan-vault-ubuntu-image' finished after 5 minutes 23 seconds.
Build 'amazon-ebs.korea-vault-ubuntu-image' finished after 5 minutes 28 seconds.

HCP Packer:
  Version Fingerprint: 01K8P9X2EXAMPLE123456789
```

## Step 2: Assign Production Version to Channel

Copy the version fingerprint from Step 1 output, then:

```bash
cd ..  # Back to root directory

# Update terraform.tfvars (or create it if it doesn't exist)
echo 'production_version_fingerprint = "01K8P9X2EXAMPLE123456789"' >> terraform.tfvars

# Apply Terraform to assign this version to production channel
terraform apply
```

**What this does:**
- Updates the `production` channel to point to your new v1.19.x AMI
- Production instances will use this version when deployed/updated

## Step 3: Build Staging AMI (Vault 1.20.x)

```bash
cd ami-factory

# Option 1: Use the build script (recommended)
./build-staging.sh

# Option 2: Manual build
packer init .
packer build -var-file="staging.pkrvars.hcl" .
```

**What this does:**
- Builds AMIs in both regions
- Installs Vault CLI version **1.20.4+ent**
- Automatically becomes the latest version in HCP Packer

## Step 4: Update Staging Channel

The staging channel automatically pulls from the "Recently update" channel (latest version):

```bash
cd ..
terraform apply
```

**What this does:**
- Updates the `staging` channel to point to the latest build (v1.20.x)
- Staging instances will use the new version

## Step 5: Verify Deployments

Check which AMIs and Vault versions are in use:

```bash
# Show all outputs
terraform output

# Check specific versions
terraform output production_vault_version_seoul  # Should show: 1.19.10+ent
terraform output staging_vault_version_seoul     # Should show: 1.20.4+ent
```

## Step 6: Promote Staging to Production (When Ready)

After testing v1.20.x in staging and confirming it works:

```bash
# Get the staging version fingerprint
STAGING_FINGERPRINT=$(terraform output -raw staging_version_fingerprint)

# Update production to use the staging version
echo "production_version_fingerprint = \"$STAGING_FINGERPRINT\"" > terraform.tfvars

# Apply the change
terraform apply

# Verify production now uses v1.20.x
terraform output production_vault_version_seoul  # Should now show: 1.20.4+ent
```

## File Structure

```
.
├── ami-factory/
│   ├── aws_linux_image.pkr.hcl       # Packer template
│   ├── variables.pkr.hcl             # Variable definitions
│   ├── production.pkrvars.hcl        # Production config (v1.19.x)
│   ├── staging.pkrvars.hcl           # Staging config (v1.20.x)
│   ├── build-production.sh           # Build script for production
│   └── build-staging.sh              # Build script for staging
├── main-packer.tf                     # HCP Packer channel management
├── data-production.tf                 # Production AMI data sources
├── data-staging.tf                    # Staging AMI data sources
├── variables.tf                       # Terraform variable definitions
└── terraform.tfvars                   # Current environment values

ami-factory/instances.tf:
├── private_instance01 → Production AMI (v1.19.x)
└── private_instance02 → Staging AMI (v1.20.x)
```

## Quick Reference

| Environment | Vault Version | Channel | Instance |
|------------|--------------|---------|----------|
| Production | 1.19.10+ent  | production | private_instance01 |
| Staging    | 1.20.4+ent   | staging    | private_instance02 |

## Troubleshooting

**Q: How do I check which version is currently in a channel?**
```bash
# Using HCP CLI
hcp packer versions list vault-ubuntu-ami

# Using Terraform outputs
terraform output production_version_fingerprint
terraform output staging_version_fingerprint
```

**Q: How do I rollback production to an older version?**
```bash
# Find the old version fingerprint
hcp packer versions list vault-ubuntu-ami

# Update terraform.tfvars
production_version_fingerprint = "01OLDVERSIONFINGERPRINT"

# Apply
terraform apply
```

**Q: Can I test a specific version without affecting staging?**

Yes! Build a new AMI and manually test it by:
1. Get the version fingerprint from the build output
2. Temporarily launch an EC2 instance using that specific AMI ID
3. Test as needed
4. Destroy the test instance
