resource "local_file" "ssm_outputs" {
  content = jsonencode({
    instance_ids = {
      instance01 = aws_instance.frontend_private_instance01.id
      instance02 = aws_instance.frontend_private_instance02.id
      instance03 = aws_instance.frontend_private_instance03.id
    }
    session_manager_role_arn = aws_iam_role.session_manager_role.arn
    vpc_endpoints = {
      ssm          = aws_vpc_endpoint.ssm.id
      # ssm_messages = aws_vpc_endpoint.ssm_messages.id
      # ec2_messages = aws_vpc_endpoint.ec2_messages.id
    }
    session_manager_commands = {
      instance01 = "aws ssm start-session --target ${aws_instance.frontend_private_instance01.id}"
      instance02 = "aws ssm start-session --target ${aws_instance.frontend_private_instance02.id}"
      instance03 = "aws ssm start-session --target ${aws_instance.frontend_private_instance03.id}"
    }
  })
  filename = "/home/test/Desktop/ACE/aws_projects/aws_ssm/terraform_outputs.json"
}