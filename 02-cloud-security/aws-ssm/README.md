📖 Overview

This AWS Systems Manager (SSM) using VPC endpoint setup provides access to EC2 instances in private subnets via a WSS_TLS tunnel without requiring extra, more complicated infrastructure like security groups, NAT Gateways, Internet Gateways or a bastion host in a public subnet.

## Problem

EC2 instances in private subnets cannot be reached via the internet. Systems administrators still need to be able to access and manage these instances, and the other methods used to do so add increased risk and overhead to maintain the resources (such as public IPs, bastion hosts or NAT gateways).

## Solution

Configure AWS Systems Manager Session Manager via VPC endpoints for `ssm`, `ssmmessages`, and `ec2messages`. Grant the IAM role `AmazonSSMManagedInstanceCore` to the instances and enable private DNS on the endpoints. Create security groups for the endpoints allowing HTTPS traffic from the instances. Systems administrators can then start sessions with the private instances using SSM without the need for an internet gateway, NAT gateway or bastion host.

![aws_ssm](assets/ssm-update.png)

✅ **Architecture Overview**

![aws_ssm](assets/aws-ssm-vpcendpoint.png)

    1 VPC
    
    2 Private Subnets (without access to internet)

    2 EC2 Instances (one per private subnet)

    No Internet Gateway (IGW)

    No NAT Gateway

    Connection established using AWS SSM Session Manager

✅ Complete the AWS SSM implementation using the three VPC endpoints below.

    1- com.amazonaws.region.ssm - Core SSM service

        Used for instance registration

        Allows access to Parameter Store

        Allows for execution of basic SSM operations

    2- com.amazonaws.region.ssmmessages - Session Manager communication

        Used for setting up Session Manager sessions to communicate with the EC2 instance in real time

    3- com.amazonaws.region.ec2messages - EC2 instance communication

        Allows execution of commands and retrieving responses



✅ Note the following:
When you create VPC endpoints for SSM make sure to enable the following DNS settings:

    private_dns_enabled = true
    enable_dns_hostnames = true
    enable_dns_support = true


**🛠️ Steps to Implement**

1. Create a VPC

    Example CIDR block: 10.0.0.0/16

2. Create Two Private Subnets

    Subnet A: 10.0.155.0/24

    Subnet B: 10.0.156.0/24

    Subnet C: 10.0.157.0/24

    Check route tables to ensure no route exists to the internet gateway (IGW) or NAT gateway (NAT GW).

3. Create EC2 Instances

    Attach EC2 instances to the private subnets.
    Do not assign public IPs.

Create and Attach IAM Role for EC2

    EC2 instances must be granted permission to communicate with SSM services.
    It is more secure to use an IAM role than to provide the access key on the EC2 instance.

    {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Service": "ec2.amazonaws.com"
            },
            "Action": "sts:AssumeRole"
        }
        ]
    }



Step-by-Step Setup:
1. Create VPC Endpoints

Create three VPC endpoints as shown below in the VPC where the private instances exist.

Endpoints:

    com.amazonaws.region.ssm
    com.amazonaws.region.ssmmessages
    com.amazonaws.region.ec2messages

2. Security Group for VPC Endpoints

Ingress Rules:
- Type: HTTPS (443)
- Source: EC2 instance within private subnet
- Action: Allow

Allowing any other inbound traffic is not required.

Outbound Rules:
- Type: All Traffic
- Destination: 0.0.0.0/0
- Action: Allow

3. IAM Role for EC2 Instances

Create an IAM role using the policy:

    AmazonSSMManagedInstanceCore

    {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "ssm:DescribeAssociation",
                "ssm:GetDeployablePatchSnapshotForInstance",
                "ssm:GetDocument",
                "ssm:DescribeDocument",
                "ssm:GetManifest",
                "ssm:GetParameter",
                "ssm:GetParameters",
                "ssm:ListAssociations",
                "ssm:ListInstanceAssociations",
                "ssm:PutInventory",
                "ssm:PutComplianceItems",
                "ssm:PutConfigurePackageResult",
                "ssm:UpdateAssociationStatus",
                "ssm:UpdateInstanceAssociationStatus",
                "ssm:UpdateInstanceInformation"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "ssmmessages:CreateControlChannel",
                "ssmmessages:CreateDataChannel",
                "ssmmessages:OpenControlChannel",
                "ssmmessages:OpenDataChannel"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "ec2messages:AcknowledgeMessage",
                "ec2messages:DeleteMessage",
                "ec2messages:FailMessage",
                "ec2messages:GetEndpoint",
                "ec2messages:GetMessages",
                "ec2messages:SendReply"
            ],
            "Resource": "*"
        }
        ]
    }



Assign this role to each EC2 instance.
4. Security Group for EC2 Instances

Inbound Rules:
- No inbound rules are required for SSM.

Outbound Rules:
- Type: HTTPS (443)
- Destination: Security group of VPC Endpoint or VPC CIDR

5. Install AWS CLI (if not already installed):

# Configure AWS credentials and terraform process

aws configure --profile="my_profile"

6. Terraform process

>> terraform init   #Run the below terraform cmd to check, download and install backend provider plug-ins.

>> terrafom plan    #Verify how many resources will build before applying.

>> terraform apply  #Build resources on related provider which we created.

7. Start Session:
aws ssm start-session --target instacne-id --profile="my_profile"


Verification Steps:

On your EC2 instance, confirm if you are able to connect to the SSM service.

![aws_ssm](./assets/verifiy_ssm_service_connection.png)


From your host machine verify you can connect to SSM service.

![aws_ssm](./assets/on_host_verifiy_ssm_service_connection.png)


### To clean up all created resources:

>> terraform destroy --auto-approve