# HCP Packer AMI Hub-Spoke with Channels

## Current Setup
- **Spoke1** (Tokyo/Staging): Vault 1.20.0+ent - Channel: staging
- **Spoke2** (Seoul/Production): Vault 1.19.4+ent - Channel: production

## What are Channels?
Channels are pointers to specific AMI versions. Like bookmarks:
- **production** channel → points to Vault 1.19.4+ent (fingerprint: 01K8R9YA2X6Q4KH8W2XE3VJ3SJ)
- **staging** channel → points to Vault 1.20.0+ent (fingerprint: 01K8RJC7ZQXJF17783E6FRMH8P)

This way you can update versions without changing Terraform code.

## Complete Workflow: From Packer Build to Deployment

### Step 1: Update Packer Configuration

Edit the Vault version you want to build:
```bash
cd ami-factory
vi variables.pkrvars.hcl
```

Change this line:
```hcl
vault_version = "1.21.0+ent"  # Your desired version
```

### Step 2: Set HCP Credentials

```bash
export HCP_CLIENT_ID="eMt06oPe"
export HCP_CLIENT_SECRET="wSW2gP-LI_kWMvmtI"
```

Or export as single command:
```bash
export HCP_CLIENT_ID="De93O7gLHQ8YvafUtAneMt06oj0xWqPe"
export HCP_CLIENT_SECRET="XepzXP5lbqpZ5NkddOnKOTtnUx0keW5nHDMrlmuwSW2gP-LIgWpHq20I_kWMvmtI"
export HCP_PROJECT_ID="b241629d-1040-43f4-8d6e-57c05b77c2ca"
```

### Step 3: Build the Packer Image

Build with version from variables.pkrvars.hcl:
```bash
cd ami-factory
packer build -var-file=variables.pkrvars.hcl .
```

Or override vault version on command line:
```bash
packer build \
  -var-file=variables.pkrvars.hcl \
  -var="vault_version=1.21.0+ent" \
  .
```

**Wait for build to complete.** It will build AMIs in both regions (Tokyo and Seoul).

### Step 4: Copy the Fingerprint

At the end of the build, look for output like:
```
Build 'amazon-ebs.ubuntu_vault_tokyo' finished after X minutes.
Build 'amazon-ebs.ubuntu_vault_seoul' finished after X minutes.

==> Builds finished. The artifacts of successful builds are:
--> HCP Packer Registry
    Fingerprint: 01K8RNEW1234567890ABCDEF
```

**Copy this fingerprint** - you'll need it in the next step.

### Step 5: Update Terraform Configuration

Go back to the main directory and edit `terraform.tfvars`:
```bash
cd ..  # Back to main directory
vi terraform.tfvars
```

Update the fingerprint for staging:
```hcl
staging_version_fingerprint = "01K8RNEW1234567890ABCDEF"  # Paste your new fingerprint
```

### Step 6: Apply Terraform to Update Channel

This updates the staging channel to point to your new AMI:
```bash
terraform plan   # Review what will change
terraform apply  # Update the staging channel assignment
```

Type `yes` when prompted.

### Step 7: Redeploy Staging Instance

Force the staging instance to use the new AMI:
```bash
terraform taint aws_instance.spoke1_testing_instance
terraform apply
```

Type `yes` when prompted. This will:
1. Destroy the old staging instance
2. Create a new instance using the new AMI from the staging channel

### Step 8: Verify the Deployment

Check the instance is running:
```bash
aws ec2 describe-instances \
  --profile dev-access \
  --region ap-northeast-1 \
  --filters "Name=tag:Name,Values=spoke1-testing-instance" \
  --query "Reservations[*].Instances[*].[InstanceId,State.Name,Tags[?Key=='VaultVersion'].Value|[0]]" \
  --output table
```

Connect via Session Manager:
```bash
aws ssm start-session \
  --target i-xxxxxxxxx \
  --profile dev-access \
  --region ap-northeast-1
```

Verify Vault version:
```bash
vault version
```

### Step 9: Test in Staging

Run your tests on the staging instance to verify the new version works correctly.

### Step 10: Promote to Production (After Testing)

Once you've verified staging works, promote to production by updating `terraform.tfvars`:
```hcl
production_version_fingerprint = "01K8RNEW1234567890ABCDEF"  # Same fingerprint as staging
```

Apply changes:
```bash
terraform apply
```

Redeploy production instance:
```bash
terraform taint aws_instance.spoke2_production_instance
terraform apply
```

### Step 11: Verify Production

Connect to production instance:
```bash
aws ssm start-session \
  --target i-xxxxxxxxx \
  --profile master-access \
  --region ap-northeast-2
```

Verify version:
```bash
vault version
```

**Done!** You've successfully built a new AMI and deployed it to both staging and production.

## Upgrade Staging

1. Update `terraform.tfvars`:
```hcl
staging_version_fingerprint = "NEW_FINGERPRINT_HERE"
```

2. Apply changes:
```bash
terraform apply
```

3. Redeploy instance:
```bash
terraform taint aws_instance.spoke1_testing_instance
terraform apply
```

## Promote to Production

Update `terraform.tfvars`:
```hcl
production_version_fingerprint = "STAGING_FINGERPRINT"  # Use staging fingerprint
```

Then apply:
```bash
terraform apply
terraform taint aws_instance.spoke2_production_instance
terraform apply
```

## Rollback

Just update the fingerprint in `terraform.tfvars` to previous version and apply.

## HCP CLI Commands

List versions:
```bash
hcp packer versions list vault-ubuntu-jammy
```

Get version details:
```bash
hcp packer versions read vault-ubuntu-jammy 01K8R9YA2X6Q4KH8W2XE3VJ3SJ
```

Delete a version:
```bash
hcp packer versions delete vault-ubuntu-jammy --fingerprint 01K8N80XAX9AP7ADC38K5WHAQ3
```

Delete entire bucket (careful!):
```bash
hcp packer buckets delete vault-ubuntu-jammy
```

## Key Files

- `terraform.tfvars` - Version fingerprints and credentials
- `main-packer.tf` - Channel creation and assignments
- `data-staging.tf` - Staging AMI data sources
- `data-production.tf` - Production AMI data sources
- `instances.tf` - EC2 instances using AMIs from channels
- `ami-factory/variables.pkrvars.hcl` - Packer build config

## Notes

- **external_identifier** = actual AMI ID (e.g., ami-0abc123...)
- **fingerprint** = unique ID for each Packer build
- **channel** = pointer to a specific fingerprint
- Changing channel doesn't auto-update instances - must taint and apply
