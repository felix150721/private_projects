# ==========================================
# STEP 1: Route53 Hosted Zone
# ==========================================
# This creates a DNS zone in AWS Route53 for your domain
#
# What it does:
# - Creates a hosted zone for repozinmoe.click
# - Gives you 4 nameservers that you need to configure at your registrar
#
# After applying this:
# 1. Copy the 4 nameservers from the output
# 2. Go to where you bought repozinmoe.click
# 3. Update the nameservers to the 4 AWS nameservers
# 4. Wait 1-24 hours for DNS propagation
# ==========================================

resource "aws_route53_zone" "main_zone" {
  name    = var.route53_zone_name
  comment = "Managed by Terraform - Hosted zone for ${var.route53_zone_name}"

  tags = {
    Name        = "${var.stack_name}-hosted-zone"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}