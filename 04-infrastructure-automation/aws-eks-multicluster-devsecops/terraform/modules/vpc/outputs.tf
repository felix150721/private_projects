
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "VPC CIDR"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value = [
    for az in var.availability_zones :
    aws_subnet.public[az].id
  ]
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value = [
    for az in var.availability_zones :
    aws_subnet.private[az].id
  ]
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs"
  value = {
    for az, nat in aws_nat_gateway.main :
    az => nat.id
  }
}
