**📖 Overview**

This project explores vpc-peering connections established between different AWS regions across different AWS accounts.

## Problem

Frontend and backend workloads are placed in separate AWS accounts and regions. By default there is no connectivity between the private instances of these separate VPCs. To allow communication between these private instances, we do not want to publicly expose them to reduce security risk.

## Solution

Use Terraform to establish private connectivity between the VPCs:

- Create and accept a cross-account, cross-region VPC peering connection.
- Add routes to the peering subnet CIDR blocks in both VPCs.
- Allow the intended traffic through security group rules.

Private instances within their respective VPCs will now be able to connect to each other using private IP addresses.

**✅ Architecture Overview**
![vpc-peering-across-account](./assets/update-backend-route-table.png)

**⚙️ Prerequisites**
```bash
- Two AWS accounts (frontend and backend)
- IAM roles/users on frontend and backend account with required permission.
- AWS CLI
- Terraform (IaC)
- Git
```
_**🔒 Create IAM role with appropriate policy attachments on Frontend site**_
```bash
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Action": "ec2:*",
            "Effect": "Allow",
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": "elasticloadbalancing:*",
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": "cloudwatch:*",
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": "autoscaling:*",
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": "iam:CreateServiceLinkedRole",
            "Resource": "*",
            "Condition": {
                "StringEquals": {
                    "iam:AWSServiceName": [
                        "autoscaling.amazonaws.com",
                        "ec2scheduled.amazonaws.com",
                        "elasticloadbalancing.amazonaws.com",
                        "spot.amazonaws.com",
                        "spotfleet.amazonaws.com",
                        "transitgateway.amazonaws.com"
                    ]
                }
            }
        }
    ]
}
```
```bash
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "AmazonVPCFullAccess",
            "Effect": "Allow",
            "Action": [
                "ec2:AcceptVpcPeeringConnection",
                "ec2:AcceptVpcEndpointConnections",
                "ec2:AllocateAddress",
                "ec2:AssignIpv6Addresses",
                "ec2:AssignPrivateIpAddresses",
                "ec2:AssociateAddress",
                "ec2:AssociateDhcpOptions",
                "ec2:AssociateRouteTable",
                "ec2:AssociateSecurityGroupVpc",
                "ec2:AssociateSubnetCidrBlock",
                "ec2:AssociateVpcCidrBlock",
                "ec2:AttachClassicLinkVpc",
                "ec2:AttachInternetGateway",
                "ec2:AttachNetworkInterface",
                "ec2:AttachVpnGateway",
                "ec2:AuthorizeSecurityGroupEgress",
                "ec2:AuthorizeSecurityGroupIngress",
                "ec2:CreateCarrierGateway",
                "ec2:CreateCustomerGateway",
                "ec2:CreateDefaultSubnet",
                "ec2:CreateDefaultVpc",
                "ec2:CreateDhcpOptions",
                "ec2:CreateEgressOnlyInternetGateway",
                "ec2:CreateFlowLogs",
                "ec2:CreateInternetGateway",
                "ec2:CreateLocalGatewayRouteTableVpcAssociation",
                "ec2:CreateNatGateway",
                "ec2:CreateNetworkAcl",
                "ec2:CreateNetworkAclEntry",
                "ec2:CreateNetworkInterface",
                "ec2:CreateNetworkInterfacePermission",
                "ec2:CreateRoute",
                "ec2:CreateRouteTable",
                "ec2:CreateSecurityGroup",
                "ec2:CreateSubnet",
                "ec2:CreateTags",
                "ec2:CreateVpc",
                "ec2:CreateVpcEndpoint",
                "ec2:CreateVpcEndpointConnectionNotification",
                "ec2:CreateVpcEndpointServiceConfiguration",
                "ec2:CreateVpcPeeringConnection",
                "ec2:CreateVpnConnection",
                "ec2:CreateVpnConnectionRoute",
                "ec2:CreateVpnGateway",
                "ec2:DeleteCarrierGateway",
                "ec2:DeleteCustomerGateway",
                "ec2:DeleteDhcpOptions",
                "ec2:DeleteEgressOnlyInternetGateway",
                "ec2:DeleteFlowLogs",
                "ec2:DeleteInternetGateway",
                "ec2:DeleteLocalGatewayRouteTableVpcAssociation",
                "ec2:DeleteNatGateway",
                "ec2:DeleteNetworkAcl",
                "ec2:DeleteNetworkAclEntry",
                "ec2:DeleteNetworkInterface",
                "ec2:DeleteNetworkInterfacePermission",
                "ec2:DeleteRoute",
                "ec2:DeleteRouteTable",
                "ec2:DeleteSecurityGroup",
                "ec2:DeleteSubnet",
                "ec2:DeleteTags",
                "ec2:DeleteVpc",
                "ec2:DeleteVpcEndpoints",
                "ec2:DeleteVpcEndpointConnectionNotifications",
                "ec2:DeleteVpcEndpointServiceConfigurations",
                "ec2:DeleteVpcPeeringConnection",
                "ec2:DeleteVpnConnection",
                "ec2:DeleteVpnConnectionRoute",
                "ec2:DeleteVpnGateway",
                "ec2:DescribeAccountAttributes",
                "ec2:DescribeAddresses",
                "ec2:DescribeAvailabilityZones",
                "ec2:DescribeCarrierGateways",
                "ec2:DescribeClassicLinkInstances",
                "ec2:DescribeCustomerGateways",
                "ec2:DescribeDhcpOptions",
                "ec2:DescribeEgressOnlyInternetGateways",
                "ec2:DescribeFlowLogs",
                "ec2:DescribeInstances",
                "ec2:DescribeInternetGateways",
                "ec2:DescribeIpv6Pools",
                "ec2:DescribeLocalGatewayRouteTables",
                "ec2:DescribeLocalGatewayRouteTableVpcAssociations",
                "ec2:DescribeKeyPairs",
                "ec2:DescribeMovingAddresses",
                "ec2:DescribeNatGateways",
                "ec2:DescribeNetworkAcls",
                "ec2:DescribeNetworkInterfaceAttribute",
                "ec2:DescribeNetworkInterfacePermissions",
                "ec2:DescribeNetworkInterfaces",
                "ec2:DescribePrefixLists",
                "ec2:DescribeRouteTables",
                "ec2:DescribeSecurityGroupReferences",
                "ec2:DescribeSecurityGroupRules",
                "ec2:DescribeSecurityGroups",
                "ec2:DescribeSecurityGroupVpcAssociations",
                "ec2:DescribeStaleSecurityGroups",
                "ec2:DescribeSubnets",
                "ec2:DescribeTags",
                "ec2:DescribeVpcAttribute",
                "ec2:DescribeVpcClassicLink",
                "ec2:DescribeVpcClassicLinkDnsSupport",
                "ec2:DescribeVpcEndpointConnectionNotifications",
                "ec2:DescribeVpcEndpointConnections",
                "ec2:DescribeVpcEndpoints",
                "ec2:DescribeVpcEndpointServiceConfigurations",
                "ec2:DescribeVpcEndpointServicePermissions",
                "ec2:DescribeVpcEndpointServices",
                "ec2:DescribeVpcPeeringConnections",
                "ec2:DescribeVpcs",
                "ec2:DescribeVpnConnections",
                "ec2:DescribeVpnGateways",
                "ec2:DetachClassicLinkVpc",
                "ec2:DetachInternetGateway",
                "ec2:DetachNetworkInterface",
                "ec2:DetachVpnGateway",
                "ec2:DisableVgwRoutePropagation",
                "ec2:DisableVpcClassicLink",
                "ec2:DisableVpcClassicLinkDnsSupport",
                "ec2:DisassociateAddress",
                "ec2:DisassociateRouteTable",
                "ec2:DisassociateSecurityGroupVpc",
                "ec2:DisassociateSubnetCidrBlock",
                "ec2:DisassociateVpcCidrBlock",
                "ec2:EnableVgwRoutePropagation",
                "ec2:EnableVpcClassicLink",
                "ec2:EnableVpcClassicLinkDnsSupport",
                "ec2:GetSecurityGroupsForVpc",
                "ec2:ModifyNetworkInterfaceAttribute",
                "ec2:ModifySecurityGroupRules",
                "ec2:ModifySubnetAttribute",
                "ec2:ModifyVpcAttribute",
                "ec2:ModifyVpcEndpoint",
                "ec2:ModifyVpcEndpointConnectionNotification",
                "ec2:ModifyVpcEndpointServiceConfiguration",
                "ec2:ModifyVpcEndpointServicePermissions",
                "ec2:ModifyVpcPeeringConnectionOptions",
                "ec2:ModifyVpcTenancy",
                "ec2:MoveAddressToVpc",
                "ec2:RejectVpcEndpointConnections",
                "ec2:RejectVpcPeeringConnection",
                "ec2:ReleaseAddress",
                "ec2:ReplaceNetworkAclAssociation",
                "ec2:ReplaceNetworkAclEntry",
                "ec2:ReplaceRoute",
                "ec2:ReplaceRouteTableAssociation",
                "ec2:ResetNetworkInterfaceAttribute",
                "ec2:RestoreAddressToClassic",
                "ec2:RevokeSecurityGroupEgress",
                "ec2:RevokeSecurityGroupIngress",
                "ec2:UnassignIpv6Addresses",
                "ec2:UnassignPrivateIpAddresses",
                "ec2:UpdateSecurityGroupRuleDescriptionsEgress",
                "ec2:UpdateSecurityGroupRuleDescriptionsIngress"
            ],
            "Resource": "*"
        }
    ]
}
```

**🚀 Required AWS Resources**
```bash
- Two AWS VPCs on each AWS account (frontend VPC and backend VPC)
- One public subnet and three private subnets per VPC
- One bastion-host on each public subnet
- Three private instances on private subnets
- Appropriate security groups
- Internet and NAT gateway with EIP
- VPC peering and route tables
```
**VPC CIDR Blocks**
```bash
- frontend VPC = 10.10.0.0/16
- backend VPC  = 192.10.0.0/16
```

**Frontend subnets**
```bash
- public subnet  = "10.10.7.0/24"
- private subnets = "10.10.253.0/24", "10.10.254.0/24", "10.10.255.0/24"
```
**Backend subnets**
```bash
- public subnet  = "192.10.7.0/24"
- private subnets = "192.10.253.0/24", "192.10.254.0/24", "192.10.255.0/24"
```
**Route tables**
```bash
- One public route table per public subnet in frontend and backend VPC
- One private route table per private subnet in both frontend and backend VPC
```

**Routing configuration for public and private route tables in frontend VPC**

**Frontend public routes**

![fe-pub--rtb](./assets/frontend-route-table.png)

**Frontend Private Routes**

![fe-pri-rtb-1](./assets/update-frontend-private-route-1.png.png )

![fe-pri-rtb-2](./assets/update-frontend-route-table-2.png)

![fe-pri-rtb-3](./assets/update-frontend-route-table-3.png)

**Routing configuration for public and private route tables in backend VPC**

**Backend public routes**

![be-pub-rtb](./assets/update-be-public.png)

**Backend Private Routes**

![be-pri-rtb-1](./assets/update-be-private-route-1.png)

![be-pri-rtb-2](./assets/update-be-private-route-2.png)

![be-pri-rtb-3](./assets/update-be-route-table-3.png)

**🔒 Security group for frontend instances**
```bash
For frontend bastion host:

inbound   : allow ping and ssh to fe-bastion-host from any public IP using the Internet Gateway
outbound  : allow all traffic to internet using the Internet Gateway
outbound  : allow ping and ssh to fe-instance-01 
```

```bash
For fe-instance-01:

inbound   : allow ping and ssh from the frontend bastion host
outbound  : allow all traffic to public internet using the NAT Gateway
outbound  : allow ping and ssh to fe-instance-02 and fe-instacne-03
```

```bash
For fe-instance-02:

inbound   : allow ping and ssh from fe-instacne-01 
outbound  : allow ping and ssh to be-instance-02 through the vpc peering connection
```

```bash
For fe-instance-03:

inbound   : allow ping and ssh from fe-instacne-01 
outbound  : allow ping and ssh to be-instance-03 through the vpc peering connection
```

**🔒 Security group for backend instances**
```bash
For backend bastion host:

inbound   : allow ping and ssh to be-bastion-host from any public IP using the Internet Gateway
outbound  : allow all traffic to internet using the Internet Gateway
outbound  : allow ping and ssh to be-instance-01 
```

```bash
For be-instance-01:

inbound   : allow ping and ssh from the backend bastion host
outbound  : allow all traffic to public internet using the NAT Gateway
outbound  : allow ping and ssh to be-instance-02 and be-instacne-03
```

```bash
For be-instance-02:

inbound   : allow ping and ssh from be-instacne-01 
outbound  : allow ping and ssh to fe-instance-02 through the vpc peering connection
```

```bash
For be-instance-03:

inbound   : allow ping and ssh from be-instacne-01 
outbound  : allow ping and ssh to fe-instance-03 through the vpc peering connection
```
⚙️ Terraform deployment steps

```bash
- terraform init                ==>> To initialize terraform backend
- terraform plan                ==>> To generate execution plan to check configuration of resources
- terrform apply --auto approve ==>> To deploy infrastructure across multiple resources providers
```
**🎯 Verification based on route tables and security groups**

_**These are EC2 instances on frontend VPC.**___

![fe-instances](./assets/fe-instance-lists.png)

**_These are EC2 instances on backend VPC._**

![be-instances](./assets/be-instance-list.png)

_**⭐ Testing communication on front-end instances**_

**_1. SSH access to fe-bastion host_**

![fe-bastion](./assets/access-to-fe-bastion-host-1.png)

**_2. Ping public IP from fe-bastion-host, and ping and SSH to fe-instance-01_**

![fe-instance-01](./assets/fe-bastion.png)

_**3. Ping and SSH to private frontend instances from fe-instance-01**_

![fe-instance-01-1](./assets/fe-instance-01-1.png)

![fe-instance-01-2](./assets/fe-instance01-2.png)

_**4. Ping and SSH to be-instance-02 from fe-instance-02**_

![fe-instance-02](./assets/fe-instance-02-1.png)

_**5. Ping and SSH to be-instance-03 from fe-instance-03**_

![fe-instane-03](./assets/fe-instance-03-1.png)

_**Steps for ping and SSH to backend instances as configured in security groups and route tables, can be verified in a similar fashion.**_

_**⚠️ Delete all resources once finished**_

```bash
-   terraform destroy --auto-approve
```
