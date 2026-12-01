AWS SSM Project 02 : Using NAT Gateway and Internet Gateway instead of VPC endpoints

📖 Overview

This project demostrates how we can access EC2 instance in private subnets over AWS System Manager through IGW and NAT GW.

## Problem

EC2 instances in private subnets need to communicate with the public AWS Systems Manager service endpoints to register and establish Session Manager sessions. These instances have no public IP addresses, and this project does not use VPC endpoints for SSM.

## Solution

Use a NAT Gateway in a public subnet, with that subnet connected to the internet through an Internet Gateway. Route outbound traffic from the private subnets through the NAT Gateway, attach the `AmazonSSMManagedInstanceCore` role to the EC2 instances, and allow outbound HTTPS traffic. Administrators can then connect with Session Manager while the instances remain in private subnets without public IP addresses.

✅ Architecture Overview

![ssm_no_endpoint](./assets/ssm_without_vpcendpoints.drawio.png)

⚙️ Prerequisites

```bash
-   Install Terraform.

-   Install AWS cli and configure profile with access key and secret.

-   Install AWS Session Manager Plug-in on host PC.

-   Install Gitlab
```
---

🚀 How to deploy this project

```bash
-   git clone https://gitlab.com/zinmoe-tech/aws_projects.git
-   cd git/aws_projects/ssm_without_vpcendpoints

```
---
###Deploy infrastructure by Terraform

```bash
# Initialize Terraform backends
terraform init

# Review planned changes
terraform plan

# Deploy infrastructure
terraform apply -auto-approve

```
---

### To connect to private EC2 01

```bash
aws ssm start-session --target  i-08ddd0f8769fbb854 --profile="terraform_access"

Starting session with SessionId: terraform_access-euzkb4x8879cuhe7n9xk3nhofi
$ hostname
ip-10-0-50-19
$ ip addr
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute 
       valid_lft forever preferred_lft forever
2: enX0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 9001 qdisc fq_codel state UP group default qlen 1000
    link/ether 06:6f:ac:78:e7:57 brd ff:ff:ff:ff:ff:ff
    inet 10.0.50.19/24 metric 100 brd 10.0.50.255 scope global dynamic enX0
       valid_lft 3194sec preferred_lft 3194sec
    inet6 fe80::46f:acff:fe78:e757/64 scope link 
       valid_lft forever preferred_lft forever
$ curl -I https://google.com                                                                                     
HTTP/2 301 
location: https://www.google.com/
content-type: text/html; charset=UTF-8
content-security-policy-report-only: object-src 'none';base-uri 'self';script-src 'nonce-CTLfPkIyiCqJHSPBSc088g' 'strict-dynamic' 'report-sample' 'unsafe-eval' 'unsafe-inline' https: http:;report-uri https://csp.withgoogle.com/csp/gws/other-hp
date: Wed, 17 Sep 2025 19:44:27 GMT
expires: Fri, 17 Oct 2025 19:44:27 GMT
cache-control: public, max-age=2592000
server: gws
content-length: 220
x-xss-protection: 0
x-frame-options: SAMEORIGIN
alt-svc: h3=":443"; ma=2592000,h3-29=":443"; ma=2592000

$ 
```
---











