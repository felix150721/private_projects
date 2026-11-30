📖 Overview

This AWS Systems Manager (SSM) with VPC endpoint allows to access EC2 instances in private subnets over WSS_TLS tunnel without additional complex security group, NAT Gateway, Internet Gateway and bastion host in public subnet.

![aws_ssm](assets/ssm-update.png)

✅ **Architecture Overview**

![aws_ssm](assets/aws-ssm-vpcendpoint.png)

    1 VPC
    
    2 Private Subnets (no internet access)

    2 EC2 Instances (one in each private subnet)

    No Internet Gateway (IGW)

    No NAT Gateway

    Access via AWS SSM Session Manager

✅ Require three VPC endpoints to be complete AWS SSM as per below.

    1- com.amazonaws.region.ssm - Core SSM service

        Instance registration

        Parameter Store access

        Basic SSM operations

    2- com.amazonaws.region.ssmmessages - Session Manager communication

            Required for Session Manager interactive sessions - handles real-time communication between your terminal and the EC2 instance.

    3- com.amazonaws.region.ec2messages - EC2 instance communication

            Required for Run Command operations - handles command execution and response data.



✅ Important notes: 
When you setup SSM implementation wiht VPC endpoints, remember to enabl the following DNS options.

    private_dns_enabled = true
    enable_dns_hostnames = true
    enable_dns_support = true


**🛠️ Steps to Implement**

1. Create a VPC

    CIDR block: e.g., 10.0.0.0/16

2. Create Two Private Subnets

    Subnet A: 10.0.155.0/24

    Subnet B: 10.0.156.0/24

    Subnet C: 10.0.157.0/24

    Ensure no route to IGW and NAT GW in route tables.

3.  Create EC2 Instances

    Attach each instance to each private subnets.
    Do not assign public IPs.

Create and Attach IAM Role for EC2

    EC2 instances need permissions to interact with SSM services. 
    IAM roles are more secure than storing credentials on instances.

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

You need to create these three VPC endpoints in your private VPC:

Required Endpoints:

    com.amazonaws.region.ssm
    com.amazonaws.region.ssmmessages
    com.amazonaws.region.ec2messages

2. Security Group for VPC Endpoints

Ingress Rules:
- Type: HTTPS (443)
- Source: From EC2 instance from private subnets
- Action: Allow

No need to allow other taffic to VPC endpoint inbound.

Outbound Rules:
- Type: All Traffic
- Destination: 0.0.0.0/0
- Action: Allow

3. IAM Role for EC2 Instances

Create an IAM role with the policies:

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



Attach this role to all your EC2 instances.
4. Security Group for EC2 Instances

Inbound Rules:
- Not required specific rules needed for SSM.

Outbound Rules:
- Type: HTTPS (443)
- Destination: VPC endpoint security group or VPC CIDR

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

On your EC2 instance, check ssm service and connection establishment if you can access it.

![aws_ssm](./assets/verifiy_ssm_service_connection.png)


On your host, check ssmm service and connection establishment if you can access it.

![aws_ssm](./assets/on_host_verifiy_ssm_service_connection.png)


###To destory all resources 

>> terraform destroy --auto-approve
