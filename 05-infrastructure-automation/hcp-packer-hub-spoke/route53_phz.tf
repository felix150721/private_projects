#############################################################
# Route53 Private Hosted Zone
# DNS resolution for S3 Interface Endpoint
#############################################################

resource "aws_route53_zone" "s3_private_zone" {
  count    = var.create_private_hosted_zone ? 1 : 0
  provider = aws.log_center
  name     = "s3.${var.log_region}.amazonaws.com"

  # Create as a private hosted zone tied to the log VPC
  vpc {
    vpc_id = aws_vpc.log_vpc.id
  }

  tags = {
    Name        = "log-s3-private-zone"
    environment = "Log Center"
  }
}

# Authorize spoke1 and spoke2 VPCs (in their respective accounts) to be associated
# with this private hosted zone. These authorizations must be created in the
# hosted-zone owner account (log_center).
resource "aws_route53_vpc_association_authorization" "authorize_spoke1" {
  count    = var.create_private_hosted_zone ? 1 : 0
  provider = aws.log_center
  zone_id  = aws_route53_zone.s3_private_zone[0].zone_id
  vpc_id   = aws_vpc.spoke1_vpc.id
  vpc_region = var.spoke1_region
}

resource "aws_route53_vpc_association_authorization" "authorize_spoke2" {
  count    = var.create_private_hosted_zone ? 1 : 0
  provider = aws.log_center
  zone_id  = aws_route53_zone.s3_private_zone[0].zone_id
  vpc_id   = aws_vpc.spoke2_vpc.id
  vpc_region = var.spoke2_region
}

# In the spoke accounts, actually associate the zone to the VPCs. These
# resources run with the spoke providers and will succeed because the
# hosted zone owner created the authorizations above.
resource "aws_route53_zone_association" "spoke1_association" {
  count    = var.create_private_hosted_zone ? 1 : 0
  provider = aws.spoke1
  zone_id  = aws_route53_zone.s3_private_zone[0].zone_id
  vpc_id   = aws_vpc.spoke1_vpc.id
}

resource "aws_route53_zone_association" "spoke2_association" {
  count    = var.create_private_hosted_zone ? 1 : 0
  provider = aws.spoke2
  zone_id  = aws_route53_zone.s3_private_zone[0].zone_id
  vpc_id   = aws_vpc.spoke2_vpc.id
}

# Route53 record pointing to S3 Interface Endpoint in backend VPC
resource "aws_route53_record" "log_s3_endpoint" {
  count    = var.create_private_hosted_zone ? 1 : 0
  provider = aws.log_center
  zone_id  = aws_route53_zone.s3_private_zone[0].zone_id
  name     = "s3.${var.log_region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.spoke1_s3_intendpoint.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.spoke1_s3_intendpoint.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}

# Wildcard record for bucket-style URLs
resource "aws_route53_record" "s3_endpoint_wildcard" {
  count    = var.create_private_hosted_zone ? 1 : 0
  provider = aws.log_center
  zone_id  = aws_route53_zone.s3_private_zone[0].zone_id
  name     = "*.s3.${var.log_region}.amazonaws.com"
  type     = "A"

  alias {
    # point wildcard to spoke2 s3 interface endpoint dns
    name                   = aws_vpc_endpoint.spoke2_s3_intendpoint.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.spoke2_s3_intendpoint.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}

