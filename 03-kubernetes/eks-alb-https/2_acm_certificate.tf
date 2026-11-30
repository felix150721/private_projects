# ==========================================
# STEP 2: ACM SSL/TLS Certificate
# ==========================================
# This creates a free SSL certificate from AWS Certificate Manager
#
# What it does:
# - Requests an SSL certificate for bookinfo.repozinmoe.click
# - Creates DNS validation records automatically in Route53
# - Waits for certificate to be validated (5-30 minutes)
#
# Prerequisites:
# - STEP 1 must be complete
# - DNS must be propagated (nameservers updated at registrar)
#
# After applying this:
# - Certificate will be validated automatically
# - You'll get a certificate ARN
# - Ready for STEP 3 (Load Balancer)
# ==========================================

# Request SSL Certificate
resource "aws_acm_certificate" "bookinfo_cert" {
  domain_name       = var.domain_name
  validation_method = "DNS"

  tags = {
    Name        = "${var.stack_name}-bookinfo-cert"
    Environment = "Production"
    Application = "Bookinfo"
    ManagedBy   = "Terraform"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Create DNS validation records automatically
resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.bookinfo_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type   #dvo stands for “domain validation option”
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = aws_route53_zone.main_zone.zone_id
}

# Wait for certificate validation (this can take 5-30 minutes)
resource "aws_acm_certificate_validation" "bookinfo" {
  certificate_arn         = aws_acm_certificate.bookinfo_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]

  timeouts {
    create = "30m"
  }
}