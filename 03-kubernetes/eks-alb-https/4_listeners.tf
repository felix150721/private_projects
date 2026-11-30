# ==========================================
# STEP 4: HTTPS and HTTP Listeners
# ==========================================
# This creates listeners for your Application Load Balancer
#
# What it does:
# - Creates HTTPS listener on port 443 with your SSL certificate
# - Creates HTTP listener on port 80 that redirects to HTTPS
# - Routes traffic to your target group (EKS nodes)
#
# Prerequisites:
# - STEP 1 complete (Route53 zone)
# - STEP 2 complete (ACM certificate validated)
# - STEP 3 complete (ALB and target group created)
#
# After applying this:
# - HTTPS traffic will be routed to your application
# - HTTP traffic will automatically redirect to HTTPS
# - Ready for STEP 5 (DNS record)
# ==========================================

# HTTPS Listener (Port 443)
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.bookinfo_alb.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate.bookinfo_cert.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.bookinfo_target_group.arn
  }

  tags = {
    Name        = "${var.stack_name}-https-listener"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }

  depends_on = [
    aws_acm_certificate_validation.bookinfo
  ]
}

# HTTP Listener (Port 80) - Redirects to HTTPS
resource "aws_lb_listener" "http_redirect" {
  load_balancer_arn = aws_lb.bookinfo_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }

  tags = {
    Name        = "${var.stack_name}-http-redirect-listener"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
