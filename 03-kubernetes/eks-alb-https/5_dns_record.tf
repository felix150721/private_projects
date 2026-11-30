# ==========================================
# STEP 5: Route53 DNS A Record
# ==========================================
# This creates a DNS A record pointing your domain to the ALB
#
# What it does:
# - Creates an A record (Alias) in Route53
# - Points your domain (bookinfo.repozinmoe.click) to the ALB
# - Uses Route53 alias record (no charge for queries)
#
# Prerequisites:
# - STEP 1 complete (Route53 zone)
# - STEP 2 complete (ACM certificate validated)
# - STEP 3 complete (ALB created)
# - STEP 4 complete (Listeners configured)
#
# After applying this:
# - Your domain will resolve to the ALB
# - Wait 5-15 minutes for DNS propagation
# - Ready for STEP 6 (Security rules)
# ==========================================

# Route53 A Record - Points domain to ALB
resource "aws_route53_record" "bookinfo_record" {
  zone_id = aws_route53_zone.main_zone.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_lb.bookinfo_alb.dns_name
    zone_id                = aws_lb.bookinfo_alb.zone_id
    evaluate_target_health = true
  }
}

