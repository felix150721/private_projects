variable "region" {
  default = "ap-southeast-1"
}

variable "instance_count" {
  default = 3
}

provider "aws" {
  region = var.region
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "log_bucket" {
  bucket        = "ec2-logs-${random_id.suffix.hex}"
  force_destroy = true
}

resource "aws_s3_bucket_versioning" "log_versioning" {
  bucket = aws_s3_bucket.log_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "log_lifecycle" {
  bucket = aws_s3_bucket.log_bucket.id

  rule {
    id     = "archive-old-logs"
    status = "Enabled"

    transition {
      days          = 90
      storage_class = "GLACIER"
    }

    expiration {
      days = 365
    }
  }
}

resource "aws_iam_role" "ec2_role" {
  name = "ec2_log_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "ec2_policy" {
  name = "log_to_s3_policy"
  role = aws_iam_role.ec2_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = [
          aws_s3_bucket.log_bucket.arn,
          "${aws_s3_bucket.log_bucket.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2_profile"
  role = aws_iam_role.ec2_role.name
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}

resource "aws_instance" "web" {
  count                = var.instance_count
  ami                  = data.aws_ami.ubuntu.id
  instance_type        = "t3.micro"
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y awscli auditd audispd-plugins

              # Get instance metadata
              INSTANCE_ID=$(ec2-metadata --instance-id | cut -d " " -f 2)
              S3_BUCKET="${aws_s3_bucket.log_bucket.id}"

              # Configure auditd to log all executed commands
              cat >> /etc/audit/rules.d/audit.rules <<'AUDITRULES'
              # Log all command executions
              -a exit,always -F arch=b64 -S execve -k exec_commands
              -a exit,always -F arch=b32 -S execve -k exec_commands
              AUDITRULES

              # Restart auditd to apply rules
              service auditd restart

              # Enable bash history logging for all users
              cat >> /etc/bash.bashrc <<'BASHRC'
              # Log all bash commands with timestamp
              export HISTTIMEFORMAT="%Y-%m-%d %H:%M:%S "
              export HISTSIZE=10000
              export HISTFILESIZE=10000
              shopt -s histappend
              PROMPT_COMMAND="history -a; $PROMPT_COMMAND"
              BASHRC

              # Create log upload script
              cat > /usr/local/bin/upload-logs-to-s3.sh <<'SCRIPT'
              #!/bin/bash
              S3_BUCKET="$1"
              INSTANCE_ID="$2"
              DATE=$(date +%Y-%m-%d)
              TIMESTAMP=$(date +%Y%m%d_%H%M%S)

              # Create temporary directory
              TEMP_DIR="/tmp/log-upload-$$"
              mkdir -p $TEMP_DIR

              # Copy log files to temp directory
              cp /var/log/syslog $TEMP_DIR/syslog_$TIMESTAMP.log 2>/dev/null || true
              cp /var/log/auth.log $TEMP_DIR/auth_$TIMESTAMP.log 2>/dev/null || true
              cp /var/log/kern.log $TEMP_DIR/kern_$TIMESTAMP.log 2>/dev/null || true
              cp /var/log/dpkg.log $TEMP_DIR/dpkg_$TIMESTAMP.log 2>/dev/null || true
              cp /var/log/cloud-init.log $TEMP_DIR/cloud-init_$TIMESTAMP.log 2>/dev/null || true
              cp /var/log/audit/audit.log $TEMP_DIR/audit_$TIMESTAMP.log 2>/dev/null || true
              
              # Export bash history from all users
              for user_home in /home/*; do
                if [ -f "$user_home/.bash_history" ]; then
                  username=$(basename "$user_home")
                  cp "$user_home/.bash_history" $TEMP_DIR/bash_history_${username}_$TIMESTAMP.log 2>/dev/null || true
                fi
              done
              # Root user history
              cp /root/.bash_history $TEMP_DIR/bash_history_root_$TIMESTAMP.log 2>/dev/null || true

              # Create compressed archive
              ARCHIVE_NAME="logs_$${INSTANCE_ID}_$${TIMESTAMP}.tar.gz"
              tar -czf /tmp/$ARCHIVE_NAME -C $TEMP_DIR . 2>/dev/null

              # Upload archive to S3
              if [ -f /tmp/$ARCHIVE_NAME ]; then
                aws s3 cp /tmp/$ARCHIVE_NAME s3://$S3_BUCKET/logs/$INSTANCE_ID/$DATE/$ARCHIVE_NAME
                rm -f /tmp/$ARCHIVE_NAME
              fi

              # Upload individual log files
              for log_file in $TEMP_DIR/*; do
                if [ -f "$log_file" ]; then
                  filename=$(basename "$log_file")
                  aws s3 cp "$log_file" s3://$S3_BUCKET/logs/$INSTANCE_ID/$DATE/individual/$filename
                fi
              done

              # Clean up
              rm -rf $TEMP_DIR

              # Log the upload
              echo "$(date): Logs uploaded to S3" >> /var/log/s3-upload.log
              SCRIPT

              chmod +x /usr/local/bin/upload-logs-to-s3.sh

              # Create cron job to run every minute
              cat > /etc/cron.d/upload-logs-s3 <<CRON
              # Upload logs to S3 every minute
              * * * * * root /usr/local/bin/upload-logs-to-s3.sh ${aws_s3_bucket.log_bucket.id} \$(ec2-metadata --instance-id | cut -d " " -f 2) >> /var/log/s3-upload.log 2>&1
              CRON

              chmod 644 /etc/cron.d/upload-logs-s3

              # Run initial upload
              sleep 30
              /usr/local/bin/upload-logs-to-s3.sh ${aws_s3_bucket.log_bucket.id} $INSTANCE_ID
              EOF

  tags = {
    Name = "ec2-instance-${count.index}"
  }
}

output "s3_bucket_name" {
  value       = aws_s3_bucket.log_bucket.id
  description = "S3 bucket where logs are stored"
}

output "s3_bucket_arn" {
  value       = aws_s3_bucket.log_bucket.arn
  description = "ARN of the S3 bucket"
}

output "instance_ids" {
  value       = aws_instance.web[*].id
  description = "IDs of the created instances"
}

output "instance_profile_name" {
  value       = aws_iam_instance_profile.ec2_profile.name
  description = "IAM instance profile name"
}
