# Outputs
output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.ssm_private_instance.id
}

output "instance_private_ip" {
  description = "Private IP of the EC2 instance"
  value       = aws_instance.ssm_private_instance.private_ip
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.peering-vpc.id
}

output "subnet_id" {
  description = "Subnet ID"
  value       = aws_subnet.private-subnet.id
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.main.bucket
}

output "ssm_connect_command" {
  description = "AWS Systems Manager Session Manager command to connect"
  value       = "aws ssm start-session --target ${aws_instance.ssm_private_instance.id}"
}

# output "test_s3_commands" {
#   description = "Commands to test S3 access from EC2"
#   value       = <<-EOT
#     # List all buckets
#     aws s3 ls

#     # List bucket contents
#     aws s3 ls s3://${aws_s3_bucket.s3-storage.id}/

#     # Upload a test file
#     echo "Hello from EC2" > test.txt
#     aws s3 cp test.txt s3://${aws_s3_bucket.s3-storage.id}/

#     # Download the file
#     aws s3 cp s3://${aws_s3_bucket.main.id}/test.txt downloaded.txt
#   EOT
# }

output "note" {
  description = "Important information"
  value       = "Instance has NO internet access. Use AWS Systems Manager Session Manager to connect. AWS CLI works via VPC endpoints."
}