
#############################################################
# Spoke2 Production Instance (Seoul - ap-northeast-2)
#############################################################

# Fallback public Amazon Linux 2 AMI in spoke2 region
data "aws_ami" "amazon_linux_spoke2" {
  provider = aws.spoke2
  most_recent = true
  owners = ["amazon"]
  filter {
    name = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}


resource "aws_instance" "spoke2_production_instance" {
  provider               = aws.spoke2
  ami                    = var.enable_hcp ? data.hcp_packer_artifact.vault_ubuntu_ami_production_seoul[0].external_identifier : (var.fallback_ami_spoke2 != "" ? var.fallback_ami_spoke2 : data.aws_ami.amazon_linux_spoke2.id)
  instance_type          = "t2.small"
  subnet_id              = aws_subnet.spoke2_private_subnet01.id
  iam_instance_profile   = aws_iam_instance_profile.spoke2_session_manager_profile.name
  vpc_security_group_ids = [aws_security_group.spoke2_session_manager_sg.id]
  depends_on             = [aws_iam_instance_profile.spoke2_session_manager_profile]

  tags = {
    Name        = "spoke2-production-instance"
    environment = "production"
    region      = "seoul"
    channel     = "production"
    VaultVersion = "1.19.4+ent"
  }
}

#############################################################
# SSM Document for Session Manager Preferences (Spoke2)
#############################################################

resource "aws_ssm_document" "spoke2_session_manager_prefs" {
  provider = aws.spoke2
  name          = "Spoke2SSM-SessionManagerRunShell"
  document_type = "Session"

  content = jsonencode({
    schemaVersion = "1.0"
    description   = "Session Manager preferences for Spoke2"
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
    Name        = "spoke2-ssm-session-prefs"
    environment = "spoke2-log-store"
  }
}
