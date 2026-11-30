#------------------------------------------------------------------------------
# Consolidated Outputs for All IPs
#------------------------------------------------------------------------------
output "all_frontend_private_ips" {
  description = "All frontend private instance IP addresses"
  value = [
    aws_instance.fe_private_instance_01.private_ip,
    aws_instance.fe_private_instance_02.private_ip,
    aws_instance.fe_private_instance_03.private_ip
  ]
}

output "all_backend_private_ips" {
  description = "All backend private instance IP addresses"
  value = [
    aws_instance.be_private_instance_01.private_ip,
    aws_instance.be_private_instance_02.private_ip,
    aws_instance.be_private_instance_03.private_ip
  ]
}

output "all_public_ips" {
  description = "All public IP addresses from frontend and backend public instances"
  value = concat(
    aws_instance.fe_public_instances[*].public_ip
    # aws_instance.be_public_instances[*].public_ip
  )
}

output "all_private_ips" {
  description = "All private IP addresses from all instances"
  value = concat(
    aws_instance.fe_public_instances[*].private_ip,
    [
      aws_instance.fe_private_instance_01.private_ip,
      aws_instance.fe_private_instance_02.private_ip,
      aws_instance.fe_private_instance_03.private_ip
    ],
    aws_instance.be_public_instances[*].private_ip,
    [
      aws_instance.be_private_instance_01.private_ip,
      aws_instance.be_private_instance_02.private_ip,
      aws_instance.be_private_instance_03.private_ip
    ]
  )
}