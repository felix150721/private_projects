#############################################################
# Spoke1 Testing Instance (Tokyo - ap-northeast-1)
#############################################################

# Fallback public Amazon Linux 2 AMI in spoke1 region
data "aws_ami" "amazon_linux_spoke1" {
  provider = aws.spoke1
  most_recent = true
  owners = ["amazon"]
  filter {
    name = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}


resource "aws_instance" "spoke1_testing_instance" {
  provider               = aws.spoke1
  ami                    = var.enable_hcp ? data.hcp_packer_artifact.vault_ubuntu_ami_staging_tokyo[0].external_identifier : (var.fallback_ami_spoke1 != "" ? var.fallback_ami_spoke1 : data.aws_ami.amazon_linux_spoke1.id)
  instance_type          = "t2.small"
  subnet_id              = aws_subnet.spoke1_private_subnet01.id
  iam_instance_profile   = aws_iam_instance_profile.spoke1_session_manager_profile.name
  vpc_security_group_ids = [aws_security_group.spoke1_session_manager_sg.id]
  depends_on             = [aws_iam_instance_profile.spoke1_session_manager_profile]

  tags = {
    Name        = "spoke1-testing-instance"
    environment = "testing"
    region      = "tokyo"
    channel     = "staging"
    VaultVersion = "1.20.0+ent"
  }
}

#############################################################
# SSM Document for Session Manager Preferences (Spoke1)
#############################################################

resource "aws_ssm_document" "spoke1_session_manager_prefs" {
  provider = aws.spoke1
  name          = "Spoke1SSM-SessionManagerRunShell"
  document_type = "Session"

  content = jsonencode({
    schemaVersion = "1.0"
    description   = "Session Manager preferences for Spoke1"
    sessionType   = "Standard_Stream"
    inputs = {
      s3BucketName                = var.s3_bucket_name
    #   s3KeyPrefix                 = var.s3_key_prefix
      s3EncryptionEnabled         = false
    #   cloudWatchLogGroupName      = var.cloudwatch_log_group_name
      cloudWatchEncryptionEnabled = false
      cloudWatchStreamingEnabled  = false
      kmsKeyId                    = ""
      runAsEnabled                = false
      idleSessionTimeout          = "20"
      maxSessionDuration          = "60"
      shellProfile = {
        linux = "cd $HOME; pwd"
      }
    }
  })

  tags = {
    Name        = "spoke1-ssm-session-prefs"
    environment = "spoke1-log-store"
  }
}
