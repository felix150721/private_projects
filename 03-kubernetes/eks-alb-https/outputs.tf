# ==========================================
# Terraform Outputs - Consolidated
# ==========================================
# This file contains all outputs from the infrastructure
# Organized by category for easy reference
# ==========================================

# ==========================================
# STEP 1: Route53 DNS Zone Outputs
# ==========================================

output "step1_nameservers" {
  description = "Copy these 4 nameservers to your domain registrar"
  value       = aws_route53_zone.main_zone.name_servers
}

output "step1_zone_id" {
  description = "Route53 Zone ID (for reference)"
  value       = aws_route53_zone.main_zone.zone_id
}

output "step1_instructions" {
  description = "What to do next"
  value = <<-EOT

  ==========================================
  STEP 1 COMPLETE: Route53 Zone Created
  ==========================================

  Your domain: ${var.route53_zone_name}
  Zone ID: ${aws_route53_zone.main_zone.zone_id}

  NEXT ACTION REQUIRED:
  1. Copy the 4 nameservers shown in 'step1_nameservers' output
  2. Go to your domain registrar (where you bought ${var.route53_zone_name})
  3. Find DNS/Nameserver settings
  4. Change to "Custom Nameservers"
  5. Paste all 4 nameservers
  6. Save changes

  To verify DNS propagation (takes 1-24 hours):
    dig NS ${var.route53_zone_name} +short

  When you see AWS nameservers (*.awsdns-*.org), you're ready for STEP 2!

  ==========================================
  EOT
}

# ==========================================
# STEP 2: ACM SSL Certificate Outputs
# ==========================================

output "step2_certificate_arn" {
  description = "SSL Certificate ARN"
  value       = aws_acm_certificate.bookinfo_cert.arn
}

output "step2_certificate_status" {
  description = "Certificate validation status"
  value       = aws_acm_certificate.bookinfo_cert.status
}

output "step2_instructions" {
  description = "What to do next"
  value = <<-EOT

  ==========================================
  STEP 2 COMPLETE: SSL Certificate Created
  ==========================================

  Domain: ${var.domain_name}
  Certificate ARN: ${aws_acm_certificate.bookinfo_cert.arn}
  Status: ${aws_acm_certificate.bookinfo_cert.status}

  What happened:
  1. ✅ Requested SSL certificate from AWS Certificate Manager
  2. ✅ Created DNS validation records in Route53
  3. ✅ Waited for certificate validation
  4. ✅ Certificate is now ISSUED and ready to use

  Validation took: 5-30 minutes (automatic)

  NEXT STEP: Apply STEP 3 (Load Balancer)
    terraform apply -target=module.https_3_load_balancer

  ==========================================
  EOT
}

# ==========================================
# STEP 3: Application Load Balancer Outputs
# ==========================================

output "step3_alb_dns_name" {
  description = "ALB DNS Name"
  value       = aws_lb.bookinfo_alb.dns_name
}

output "step3_alb_arn" {
  description = "ALB ARN"
  value       = aws_lb.bookinfo_alb.arn
}

output "step3_target_group_arn" {
  description = "Target Group ARN"
  value       = aws_lb_target_group.bookinfo_target_group.arn
}

output "step3_security_group_id" {
  description = "ALB Security Group ID"
  value       = aws_security_group.alb_sg.id
}

output "step3_instructions" {
  description = "What to do next"
  value = <<-EOT

  ==========================================
  STEP 3 COMPLETE: Load Balancer Created
  ==========================================

  ALB DNS Name: ${aws_lb.bookinfo_alb.dns_name}
  ALB ARN: ${aws_lb.bookinfo_alb.arn}
  Target Group: ${aws_lb_target_group.bookinfo_target_group.arn}

  What happened:
  1. ✅ Created security group (allows HTTP 80 + HTTPS 443)
  2. ✅ Created Application Load Balancer
  3. ✅ Created target group (points to NodePort 30000)
  4. ✅ Attached ${length(data.aws_instances.eks_nodes.ids)} EKS nodes to target group

  Target Health:
  - Targets will be UNHEALTHY until you create NodePort service
  - After kubectl apply -f bookinfo-nodeport.yaml, they'll be HEALTHY

  NEXT STEP: Apply STEP 4 (Listeners)
    This will add HTTPS listener and HTTP redirect

  ==========================================
  EOT
}

# ==========================================
# STEP 4: ALB Listeners Outputs
# ==========================================

output "step4_https_listener_arn" {
  description = "HTTPS Listener ARN"
  value       = aws_lb_listener.https.arn
}

output "step4_http_listener_arn" {
  description = "HTTP Listener ARN"
  value       = aws_lb_listener.http_redirect.arn
}

output "step4_instructions" {
  description = "What to do next"
  value = <<-EOT

  ==========================================
  STEP 4 COMPLETE: Listeners Configured
  ==========================================

  HTTPS Listener: ${aws_lb_listener.https.arn}
  HTTP Listener: ${aws_lb_listener.http_redirect.arn}

  What happened:
  1. ✅ Created HTTPS listener on port 443
  2. ✅ Attached SSL certificate to listener
  3. ✅ Configured traffic routing to target group
  4. ✅ Created HTTP listener on port 80
  5. ✅ Configured automatic redirect (HTTP → HTTPS)

  Security Configuration:
  - TLS Policy: ELBSecurityPolicy-TLS13-1-2-2021-06
  - Supports: TLS 1.3, TLS 1.2
  - Redirect: HTTP 301 (permanent redirect)

  Test Your Listeners:
  # Using ALB DNS (before custom domain)
  curl -I http://${aws_lb.bookinfo_alb.dns_name}/productpage
  # Should return: HTTP/1.1 301 Moved Permanently

  curl -Ik https://${aws_lb.bookinfo_alb.dns_name}/productpage
  # Should return: HTTP/2 200 (but certificate warning - that's normal!)

  Note: Certificate warning is expected when using ALB DNS.
        It will work perfectly with your custom domain in STEP 5!

  NEXT STEP: Apply STEP 5 (DNS Record)
    This will point your domain to the ALB

  ==========================================
  EOT
}

# ==========================================
# STEP 5: DNS Record Outputs
# ==========================================

output "step5_dns_record_name" {
  description = "DNS Record Name"
  value       = aws_route53_record.bookinfo_record.name
}

output "step5_dns_record_fqdn" {
  description = "Fully Qualified Domain Name"
  value       = aws_route53_record.bookinfo_record.fqdn
}

output "step5_alb_dns_target" {
  description = "ALB DNS Name (target)"
  value       = aws_lb.bookinfo_alb.dns_name
}

output "step5_instructions" {
  description = "What to do next"
  value = <<-EOT

  ==========================================
  STEP 5 COMPLETE: DNS Record Created
  ==========================================

  Your Domain: ${var.domain_name}
  Points To: ${aws_lb.bookinfo_alb.dns_name}
  Record Type: A (Alias)

  What happened:
  1. ✅ Created Route53 A record
  2. ✅ Configured alias to ALB
  3. ✅ Enabled health check evaluation
  4. ✅ DNS record is now active

  DNS Propagation:
  - Route53 changes are usually instant (within seconds)
  - Global DNS propagation: 5-15 minutes
  - Your ISP cache: May take up to 1 hour

  Test DNS Resolution:
  # Check if DNS is working
  nslookup ${var.domain_name}

  # Or using dig
  dig ${var.domain_name}

  # Expected result: Should show ALB IP addresses

  # Test with Google DNS (to bypass ISP cache)
  nslookup ${var.domain_name} 8.8.8.8

  Verify DNS Record in AWS:
  aws route53 list-resource-record-sets \
    --hosted-zone-id ${aws_route53_zone.main_zone.zone_id} \
    --query "ResourceRecordSets[?Name=='${var.domain_name}.']"

  IMPORTANT: Wait 5-15 minutes for DNS to propagate globally!

  NEXT STEP: Apply STEP 6 (Security Rules)
    This will allow ALB to communicate with your EKS nodes

  ==========================================
  EOT
}

# ==========================================
# STEP 6: Security Group Rules Outputs
# ==========================================

output "step6_security_rule_id" {
  description = "Security Group Rule ID (Custom SG)"
  value       = aws_security_group_rule.alb_to_nodes.id
}

output "step6_security_rule_eks_managed_id" {
  description = "Security Group Rule ID (EKS-managed SG)"
  value       = aws_security_group_rule.alb_to_eks_managed_nodes.id
}

output "step6_node_security_group" {
  description = "Node Security Group ID (Custom)"
  value       = aws_security_group.cluster_shared_node_sg.id
}

output "step6_eks_managed_security_group" {
  description = "EKS-managed Security Group ID"
  value       = aws_eks_cluster.team_7_cluster.vpc_config[0].cluster_security_group_id
}

output "step6_alb_security_group" {
  description = "ALB Security Group ID"
  value       = aws_security_group.alb_sg.id
}

output "step6_instructions" {
  description = "Final instructions"
  value = <<-EOT

  ==========================================
  STEP 6 COMPLETE: Security Rules Added
  ==========================================

  Security Rule ID (Custom): ${aws_security_group_rule.alb_to_nodes.id}
  Security Rule ID (EKS-managed): ${aws_security_group_rule.alb_to_eks_managed_nodes.id}
  Node Security Group (Custom): ${aws_security_group.cluster_shared_node_sg.id}
  Node Security Group (EKS-managed): ${aws_eks_cluster.team_7_cluster.vpc_config[0].cluster_security_group_id}
  ALB Security Group: ${aws_security_group.alb_sg.id}

  What happened:
  1. ✅ Added ingress rule to custom node security group
  2. ✅ Added ingress rule to EKS-managed security group
  3. ✅ Allowed ALB → Nodes on port 30000 (both security groups)
  4. ✅ Health checks can now reach your application
  5. ✅ Traffic can flow: Internet → ALB → Nodes → Pods

  Security Configuration:
  - Protocol: TCP
  - Port: 30000 (NodePort)
  - Source: ALB Security Group
  - Target: EKS Node Security Groups (both custom and EKS-managed)
  - Direction: Ingress (inbound to nodes)

  ==========================================
  🎉 HTTPS SETUP COMPLETE! 🎉
  ==========================================

  FINAL STEP: Deploy NodePort Service

  You need to replace the old LoadBalancer service with a NodePort service:

  # Delete old LoadBalancer service
  kubectl delete -f bookinfo-loadbalancer.yaml

  # Wait for Classic LoadBalancer to be fully deleted (1-2 minutes)
  # Check in AWS Console: EC2 → Load Balancers

  # Deploy NodePort service
  kubectl apply -f bookinfo-nodeport.yaml

  # Verify NodePort service
  kubectl get svc productpage-nodeport -n bookinfo

  Expected output:
  NAME                    TYPE       CLUSTER-IP      EXTERNAL-IP   PORT(S)          AGE
  productpage-nodeport    NodePort   10.100.x.x      <none>        9080:30000/TCP   10s

  ==========================================
  CHECK TARGET HEALTH
  ==========================================

  After deploying the NodePort service, check if ALB targets are healthy:

  aws elbv2 describe-target-health \
    --target-group-arn ${aws_lb_target_group.bookinfo_target_group.arn}

  Expected Status: healthy

  If unhealthy:
  - Wait 30 seconds (health check interval)
  - Ensure pods are running: kubectl get pods -n bookinfo
  - Ensure NodePort is 30000: kubectl get svc -n bookinfo
  - Check security groups are correct

  ==========================================
  TEST YOUR APPLICATION
  ==========================================

  Wait 5-15 minutes for DNS propagation, then test:

  # Test DNS resolution
  nslookup ${var.domain_name}

  # Test HTTPS (should work!)
  curl -I https://${var.domain_name}/productpage

  Expected:
  HTTP/2 200
  server: istio-envoy
  ...

  # Test HTTP redirect
  curl -I http://${var.domain_name}/productpage

  Expected:
  HTTP/1.1 301 Moved Permanently
  Location: https://${var.domain_name}/productpage

  # Open in browser
  echo "Open: https://${var.domain_name}/productpage"

  You should see:
  ✅ Green padlock (secure connection)
  ✅ Valid SSL certificate
  ✅ No browser warnings
  ✅ Bookinfo application loads perfectly

  ==========================================
  WHAT YOU'VE ACCOMPLISHED
  ==========================================

  ✅ Route53 hosted zone configured
  ✅ ACM SSL certificate issued and validated
  ✅ Application Load Balancer created
  ✅ HTTPS listener with TLS 1.3
  ✅ HTTP → HTTPS automatic redirect
  ✅ Target group pointing to EKS nodes
  ✅ DNS record pointing to ALB
  ✅ Security groups configured
  ✅ Free SSL certificate (auto-renews!)
  ✅ Professional HTTPS setup

  Cost:
  - ACM Certificate: FREE
  - Application Load Balancer: ~$16/month
  - Route53 Hosted Zone: $0.50/month
  - Route53 Queries: ~$0.40/month
  - LCU (usage): ~$5-8/month (light traffic)
  Total: ~$22-25/month

  ==========================================
  MONITORING & MAINTENANCE
  ==========================================

  Check ALB status:
  aws elbv2 describe-load-balancers \
    --load-balancer-arns ${aws_lb.bookinfo_alb.arn}

  Check certificate expiration (auto-renews!):
  aws acm describe-certificate \
    --certificate-arn ${aws_acm_certificate.bookinfo_cert.arn} \
    --region ap-southeast-1

  View CloudWatch metrics:
  - ALB Request Count
  - Target Response Time
  - HTTP 4xx/5xx errors
  - Healthy/Unhealthy host count

  ==========================================
  TROUBLESHOOTING
  ==========================================

  If you get 502 Bad Gateway:
  1. Check target health (see command above)
  2. Ensure NodePort service exists
  3. Verify pods are running
  4. Check security group rules

  If DNS doesn't resolve:
  1. Wait 15 minutes for propagation
  2. Clear your DNS cache: sudo systemd-resolve --flush-caches
  3. Try Google DNS: nslookup ${var.domain_name} 8.8.8.8

  If certificate is invalid:
  1. Ensure you're using your custom domain (not ALB DNS)
  2. Check certificate ARN matches the listener
  3. Verify domain matches certificate

  ==========================================
  CONGRATULATIONS! 🎉
  ==========================================

  Your Bookinfo application is now:
  - ✅ Secured with HTTPS (TLS 1.3)
  - ✅ Accessible at https://${var.domain_name}
  - ✅ Using professional AWS infrastructure
  - ✅ Automatically redirecting HTTP to HTTPS
  - ✅ Protected by a valid SSL certificate

  Your application is production-ready!

  ==========================================
  EOT
}

# ==========================================
# Quick Access Outputs (Summary)
# ==========================================

output "application_url" {
  description = "Primary application URL (HTTPS)"
  value       = "https://${var.domain_name}/productpage"
}

output "alb_endpoint" {
  description = "ALB direct endpoint (for testing)"
  value       = "https://${aws_lb.bookinfo_alb.dns_name}/productpage"
}

output "deployment_summary" {
  description = "Quick deployment summary"
  value = {
    domain                 = var.domain_name
    alb_dns               = aws_lb.bookinfo_alb.dns_name
    certificate_arn       = aws_acm_certificate.bookinfo_cert.arn
    certificate_status    = aws_acm_certificate.bookinfo_cert.status
    target_group_arn      = aws_lb_target_group.bookinfo_target_group.arn
    alb_security_group    = aws_security_group.alb_sg.id
    eks_security_group    = aws_eks_cluster.team_7_cluster.vpc_config[0].cluster_security_group_id
    route53_zone_id       = aws_route53_zone.main_zone.zone_id
  }
}
