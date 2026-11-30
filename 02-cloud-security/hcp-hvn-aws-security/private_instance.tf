# #############################################################
# # SSM Private Instance 01
# #############################################################

resource "aws_instance" "ssm_private_instance" {
  provider                    = aws.spoke01_aws
  ami                         = data.aws_ami.custom_ubuntu_vault.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.spoke01_private_subnet.id
  iam_instance_profile        = aws_iam_instance_profile.session_manager_profile.name
  vpc_security_group_ids      = [aws_security_group.session_manager_sg.id]
  associate_public_ip_address = false

  tags = {
    Name = "private-instance"
  }
}
