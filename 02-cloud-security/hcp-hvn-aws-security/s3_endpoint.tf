#############################################################
# S3 Gateway Endpoint - Spoke01 VPC
#############################################################
#This allows the EC2 instance in Account B to access S3
resource "aws_vpc_endpoint" "s3_spoke01" {
  provider          = aws.spoke01_aws
  vpc_id            = aws_vpc.spoke01-vpc.id
  service_name      = "com.amazonaws.${var.spoke01_region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    aws_route_table.spoke01_rtb_01.id
  ]

  tags = {
    Name        = "spoke01-s3-gateway-endpoint"
    environment = "S3 GW Endpoint For Cross-Account Access"
  }
}
