terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region              = var.aws_region
  allowed_account_ids = [var.aws_account_id]
  profile             = var.aws_profile
}

variable "aws_region" {
  type = string
}

variable "aws_profile" {
  type = string
}

variable "aws_account_id" {
  type = string
}

variable "availability_zone" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "public_subnet_cidr" {
  type = string
}

variable "private_subnet_cidr" {
  type = string
}

variable "instance_type" {
  type = string
}

locals {
  name = "ecommerce-gitlab-runner-dev"
}

# Network

resource "aws_vpc" "runner" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${local.name}-vpc" }
}

resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.runner.id
  cidr_block        = var.public_subnet_cidr
  availability_zone = var.availability_zone

  tags = { Name = "${local.name}-public" }
}

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.runner.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = { Name = "${local.name}-private" }
}

resource "aws_internet_gateway" "runner" {
  vpc_id = aws_vpc.runner.id

  tags = { Name = "${local.name}-igw" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.runner.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.runner.id
  }

  tags = { Name = "${local.name}-public" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = { Name = "${local.name}-nat" }
}

resource "aws_nat_gateway" "runner" {
  allocation_id     = aws_eip.nat.id
  subnet_id         = aws_subnet.public.id
  connectivity_type = "public"

  depends_on = [aws_route_table_association.public]

  tags = { Name = "${local.name}-nat" }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.runner.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.runner.id
  }

  tags = { Name = "${local.name}-private" }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# EC2 permissions for Session Manager

resource "aws_iam_role" "runner" {
  name = "ecommerce-gitlab-runner-ssm"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.runner.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "runner" {
  name = local.name
  role = aws_iam_role.runner.name
}

# No inbound rules. The runner initiates outbound connections.

resource "aws_security_group" "runner" {
  name        = local.name
  description = "Outbound access for the GitLab Runner"
  vpc_id      = aws_vpc.runner.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = local.name }
}

# Runner EC2

data "aws_ssm_parameter" "ubuntu" {
  name = "/aws/service/canonical/ubuntu/server/noble/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

resource "aws_instance" "runner" {
  ami                         = data.aws_ssm_parameter.ubuntu.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private.id
  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.runner.id]
  iam_instance_profile        = aws_iam_instance_profile.runner.name

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 25
    encrypted             = true
    delete_on_termination = true
  }

  user_data = <<-EOF
    #!/bin/bash
    set -euo pipefail
    export DEBIAN_FRONTEND=noninteractive

    # ==========================================
    # 1. Install base packages
    # ==========================================
    apt-get update

    apt-get install -y \
      ca-certificates \
      curl \
      docker.io \
      unzip \
      gnupg \
      lsb-release \
      jq \
      git \
      python3

    # ==========================================
    # 2. Install GitLab Runner
    # ==========================================
    curl -fsSL --retry 3 \
      https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh \
      -o /tmp/gitlab-runner-repo.sh

    bash /tmp/gitlab-runner-repo.sh

    apt-get install -y gitlab-runner

    systemctl enable --now docker gitlab-runner

    # ==========================================
    # 3. Install AWS CLI v2
    # ==========================================
    INSTALL_DIR=$(mktemp -d)

    cd "$INSTALL_DIR"

    curl -fsSL --retry 3 \
      https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip \
      -o awscliv2.zip

    unzip -q awscliv2.zip

    ./aws/install --update

    cd /tmp
    rm -rf -- "$INSTALL_DIR"

    # ==========================================
    # 4. Install Terraform
    # ==========================================
    curl -fsSL --retry 3 \
      https://apt.releases.hashicorp.com/gpg \
      | gpg --batch --yes --dearmor \
      -o /usr/share/keyrings/hashicorp-archive-keyring.gpg

    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
      > /etc/apt/sources.list.d/hashicorp.list

    apt-get update
    apt-get install -y terraform

    # ==========================================
    # 5. Install kubectl
    # ==========================================
    INSTALL_DIR=$(mktemp -d)

    cd "$INSTALL_DIR"

    KUBECTL_VERSION=$(curl -fsSL --retry 3 \
      https://dl.k8s.io/release/stable-1.36.txt)

    curl -fsSL --retry 3 \
      "https://dl.k8s.io/release/$KUBECTL_VERSION/bin/linux/amd64/kubectl" \
      -o kubectl

    curl -fsSL --retry 3 \
      "https://dl.k8s.io/release/$KUBECTL_VERSION/bin/linux/amd64/kubectl.sha256" \
      -o kubectl.sha256

    echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check

    install -o root -g root -m 0755 \
      kubectl /usr/local/bin/kubectl

    cd /tmp
    rm -rf -- "$INSTALL_DIR"

    # ==========================================
    # 6. Verify installed tools
    # ==========================================
    echo "=== Installed Tools ==="

    docker --version
    gitlab-runner --version
    aws --version
    terraform version
    kubectl version --client
    python3 --version
    git --version
    jq --version

    echo "Runner tool installation completed"

  EOF

  # The outbound route must be ready before first-boot package installation.
  depends_on = [
    aws_route_table_association.private,
    aws_iam_role_policy_attachment.ssm,
  ]

  tags = { Name = local.name }
}

output "instance_id" {
  value = aws_instance.runner.id
}

output "runner_private_ip" {
  value = aws_instance.runner.private_ip
}