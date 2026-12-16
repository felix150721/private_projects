output "vpc_id" {
  value = aws_vpc.cluster-01-vpc.id
}

output "vpc_cidr" {
  value = aws_vpc.cluster-01-vpc.cidr_block
}

output "internet_gateway_id" {
  value = aws_internet_gateway.cluster-01-igw.id
}

output "public_subnet_ids" {
  value = aws_subnet.cluster-01-public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.cluster-01-private[*].id
}

output "nat_eip_public_ip" {
  value = aws_eip.cluster-01-eip.public_ip
}

output "nat_gateway_id" {
  value = aws_nat_gateway.cluster-01-nat.id
}

output "public_route_table_id" {
  value = aws_route_table.cluster-01-public-rt.id
}

output "private_route_table_id" {
  value = aws_route_table.cluster-01-private-rt.id
}

