# Share AMI from HQ account with branch01 account
resource "aws_ami_launch_permission" "share_ami_for_spoke01" {
  provider   = aws.ami_factory_aws
  image_id   = data.aws_ami.cloudadmin_vault_cli.id
  account_id = data.aws_caller_identity.spoke01_caller.account_id
}

# Share the AMI snapshot with spoke01 (REQUIRED for cross-account AMI copy)
resource "aws_snapshot_create_volume_permission" "share_snapshot_spoke01" {
  provider    = aws.ami_factory_aws
  snapshot_id = "snap-05db1c4caa869c906"
  account_id  = data.aws_caller_identity.spoke01_caller.account_id
}

# Copy the shared AMI to spoke01 region
resource "aws_ami_copy" "spoke01_regional_copy" {
  provider          = aws.spoke01_aws
  name              = "${data.aws_ami.cloudadmin_vault_cli.name}-spoke01"
  description       = "Regional copy of ${data.aws_ami.cloudadmin_vault_cli.name} for spoke01"
  source_ami_id     = data.aws_ami.cloudadmin_vault_cli.id
  source_ami_region = var.ami_region

  tags = {
    Name   = "cloudadmin-vault-cli-branch01"
    Source = var.ami_region
  }

  # Must wait for both AMI and snapshot to be shared
  depends_on = [
    aws_ami_launch_permission.share_ami_for_spoke01,
    aws_snapshot_create_volume_permission.share_snapshot_spoke01
  ]
}

#--------------------------------------------------------------------------------------------------------------------

# Share AMI with spoke02 account
resource "aws_ami_launch_permission" "share_ami_for_spoke02" {
  provider   = aws.ami_factory_aws
  image_id   = data.aws_ami.cloudadmin_vault_cli.id
  account_id = data.aws_caller_identity.spoke02_caller.account_id
}

# Share the AMI snapshot with spoke02 (REQUIRED for cross-account AMI copy)
resource "aws_snapshot_create_volume_permission" "share_snapshot_spoke02" {
  provider    = aws.ami_factory_aws
  snapshot_id = "snap-05db1c4caa869c906"
  account_id  = data.aws_caller_identity.spoke02_caller.account_id
}

# Copy the shared AMI to spoke02 region
resource "aws_ami_copy" "spoke02_regional_copy" {
  provider          = aws.spoke02_aws
  name              = "${data.aws_ami.cloudadmin_vault_cli.name}-spoke02"
  description       = "Regional copy of ${data.aws_ami.cloudadmin_vault_cli.name} for spoke02"
  source_ami_id     = data.aws_ami.cloudadmin_vault_cli.id
  source_ami_region = var.ami_region

  tags = {
    Name   = "cloudadmin-vault-cli-branch02"
    Source = var.ami_region
  }

  # Must wait for both AMI and snapshot to be shared
  depends_on = [
    aws_ami_launch_permission.share_ami_for_spoke02,
    aws_snapshot_create_volume_permission.share_snapshot_spoke02
  ]
}