**📖 Overview**

This project demonstrate to understand vpc-peering connection between different AWS region across AWS account.

**✅ Architecture Overview**
![vpc-peering-across-account](./assets/update-backend-route-table.png)

**⚙️ Prerequisites**
```bash
- Two AWS account (frontend and backend)
- IAM users or roles wtih appropriate permissions
- AWS CLI
- Terraform (IaC)
- Git
```
_**🔒 Creat IAM role with appropriate policy attachments on Frontend site**_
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
- Two AWS VPCs on each AWS account(frontend VPC and backend VPC)
- One public subnet and three private subnets on each VPCs
- One bastion-host on ecah public subnet
- Three private instances on private subnets
- Need appropriate security group
- Internet gateway and NAT gateway with EIP
- VPC peering and route table
```
**VPC CIDR Blocks**
```bash
- frontend VPC = 10.10.0.0/16
- backend VPC  = 192.10.0.0/16
```

**Frontend subnets**
```bash
- public subnet  = "10.10.7.0/24"
- privat subnets = "10.10.253.0/24", "10.10.254.0/24", "10.10.255.0/24"
```
**Backend subnets**
```bash
- public subnet  = "192.10.7.0/24"
- privat subnets = "192.10.253.0/24", "192.10.254.0/24", "192.10.255.0/24"
```
**Route tables**
```bash
- One public route table on each public subnet of frontend and backend
- One dedicated private route per private subnet on each VPC
```

**Routing configuration for public and private route tables of frontend VPC**

**Frontend public routes**

![fe-pub--rtb](./assets/frontend-route-table.png)

**Frontend Private Routes**

![fe-pri-rtb-1](./assets/update-frontend-private-route-1.png.png )

![fe-pri-rtb-2](./assets/update-frontend-route-table-2.png)

![fe-pri-rtb-3](./assets/update-frontend-route-table-3.png)

**Routing configuration for public and private route tables of backend VPC**

**Backend public routes**

![be-pub-rtb](./assets/update-be-public.png)

**Backend Private Routes**

![be-pri-rtb-1](./assets/update-be-private-route-1.png)

![be-pri-rtb-2](./assets/update-be-private-route-2.png)

![be-pri-rtb-3](./assets/update-be-route-table-3.png)

**🔒 Security group for frontend instances**
```bash
For frontend bastion host:

inbound   : allow ping and ssh to fe-bastion-host from public through internet gateway
outbound  : allow all traffic to internet through internet gateway
outbound  : allow ping and ssh to fe-instance-01 
```

```bash
For fe-instance-01:

inbound   : allow ping and ssh from frontend bastion host instance
outbound  : allow all traffic to public internet through nat gateway
outbound  : allow ping and ssh to fe-instance-02 and fe-instacne-03
```

```bash
For fe-instance-02:

inbound   : allow ping and ssh from fe-instacne-01 
outbound  : allow ping and ssh to be-instance-02 through vpc-peering-connection
```

```bash
For fe-instance-03:

inbound   : allow ping and ssh from fe-instacne-01 
outbound  : allow ping and ssh to be-instance-03 through vpc-peering-connection
```

**🔒 Security group for backend instances**
```bash
For backend bastion host:

inbound   : allow ping and ssh to be-bastion-host from public through internet gateway
outbound  : allow all traffic to internet through internet gateway
outbound  : allow ping and ssh to be-instance-01 
```

```bash
For be-instance-01:

inbound   : allow ping and ssh from backend bastion host instance
outbound  : allow all traffic to public internet through nat gateway
outbound  : allow ping and ssh to be-instance-02 and be-instacne-03
```

```bash
For be-instance-02:

inbound   : allow ping and ssh from be-instacne-01 
outbound  : allow ping and ssh to fe-instance-02 through vpc-peering-connection
```

```bash
For be-instance-03:

inbound   : allow ping and ssh from be-instacne-01 
outbound  : allow ping and ssh to fe-instance-03 through vpc-peering-connection
```
⚙️ Terraform deployment steps

```bash
- terraform init                ==>> To initialize terraform backends
- terraform plan                ==>> To check and confirm resource which we want to apply
- terrform apply --auto approve ==>> It helps to run and create resources on providers
```
**🎯 Proof results based on route table and security group**

_**There are instances list which have been running on frontend VPC.**___

![fe-instances](./assets/fe-instance-lists.png)

**_There are instances list which have been running on backend VPC._**

![be-instances](./assets/be-instance-list.png)

_**⭐ Testing communication for fronted instacnes**_

**_1.  Access fe-bastion host via ssh_**

![fe-bastion](./assets/access-to-fe-bastion-host-1.png)

**_2. fe-bastion-host tests connection to public internet and fe-instance-01 and try to access fe-instance-01 via ssh_**

![fe-instance-01](./assets/fe-bastion.png)

_**3. fe-instacne-01 can ping frontend private instances and can access those instances via ssh**_

![fe-instance-01-1](./assets/fe-instance-01-1.png)

![fe-instance-01-2](./assets/fe-instance01-2.png)

_**4. fe-instance-02 should be ping to be-instance-02 and access it via ssh**_

![fe-instance-02](./assets/fe-instance-02-1.png)

_**5. fe-instance-03 should be ping to be-instance-03 and can access it by ssh**_

![fe-instane-03](./assets/fe-instance-03-1.png)

_**We can test ping and ssh for backend instacnes above steps as per security group and route repectively.**_

_**⚠️ Clean up all resources after complete tasks**_

```bash
-   terraform destroy --auto-approve
```



