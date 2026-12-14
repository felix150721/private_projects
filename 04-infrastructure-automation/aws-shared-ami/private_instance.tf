# #############################################################
# # SSM Private Instance 01
# #############################################################

resource "aws_instance" "spoke01_ssm_private_instance" {
  provider                    = aws.spoke01_aws
  ami                         = aws_ami_copy.spoke01_regional_copy.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.spoke01_private_subnet.id
  iam_instance_profile        = aws_iam_instance_profile.spoke01_session_manager_profile.name
  vpc_security_group_ids      = [aws_security_group.spoke01_session_manager_sg.id]
  associate_public_ip_address = false

  tags = {
    Name = "private-instance"
  }
}

# #############################################################
# # SSM Private Instance 02
# #############################################################

resource "aws_instance" "spoke02_ssm_private_instance" {
  provider                    = aws.spoke02_aws
  ami                         = aws_ami_copy.spoke02_regional_copy.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.spoke02_private_subnet.id
  iam_instance_profile        = aws_iam_instance_profile.spoke02_session_manager_profile.name
  vpc_security_group_ids      = [aws_security_group.spoke02_session_manager_sg.id]
  associate_public_ip_address = false

  tags = {
    Name = "private-instance"
  }
}
