resource "tls_private_key" "frontend_ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

locals {
  private_key_filename = "key-ssh"
}

resource "aws_key_pair" "frontend_public_keypair" {
  key_name   = local.private_key_filename
  public_key = tls_private_key.frontend_ssh.public_key_openssh
}


resource "local_file" "frontend_private_key" {
  content  = tls_private_key.frontend_ssh.private_key_openssh
  filename = "${path.root}/ssh/${local.private_key_filename}-private.pem"

  provisioner "local-exec" {
    command = "chmod 400 ${path.root}/ssh/${local.private_key_filename}-private.pem"
  }
}