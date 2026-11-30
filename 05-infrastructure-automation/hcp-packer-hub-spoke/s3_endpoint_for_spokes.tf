#############################################################
# S3 Interface Endpoint For Cross Region on Spoke1
#############################################################
resource "aws_vpc_endpoint" "spoke1_s3_intendpoint" {
  provider          = aws.spoke1
  vpc_id            = aws_vpc.spoke1_vpc.id
  service_name      = "com.amazonaws.${var.spoke1_region}.s3"
  vpc_endpoint_type = "Interface"
  subnet_ids        = [aws_subnet.spoke1_private_subnet01.id]
  security_group_ids = [aws_security_group.spoke1_vpc_endpoint_sg.id]
  # enable private DNS so that s3.<region>.amazonaws.com resolves to the endpoint
  private_dns_enabled = true
  tags = {
    Name        = "s3-interface-endpoint"
    environment = "S3 interface endpoint For Access Logs"
  }
}

#############################################################
# S3 Interface Endpoint For Cross Region on Spoke2
#############################################################
resource "aws_vpc_endpoint" "spoke2_s3_intendpoint" {
  provider          = aws.spoke2
  vpc_id            = aws_vpc.spoke2_vpc.id
  service_name      = "com.amazonaws.${var.spoke2_region}.s3"
  vpc_endpoint_type = "Interface"
  subnet_ids        = [aws_subnet.spoke2_private_subnet01.id]
  security_group_ids = [aws_security_group.spoke2_vpc_endpoint_sg.id]
  # enable private DNS so that s3.<region>.amazonaws.com resolves to the endpoint
  private_dns_enabled = true
  tags = {
    Name        = "s3-interface-endpoint"
    environment = "S3 interface endpoint For Access Logs"
  }
}