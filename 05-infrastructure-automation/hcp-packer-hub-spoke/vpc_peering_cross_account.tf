#############################################################
# Cross-Account VPC Peering: Spoke1 (Requester) <-> Log-Center (Accepter)
#############################################################
# Note: Spoke1 has full administrator access, so no IAM role needed in Spoke1
# Only the Log-Center (Accepter) needs an IAM role for cross-account access

# IAM Role for Accepter Account with Trust Policy
resource "aws_iam_role" "log_vpc_peering_accepter" {
  provider = aws.log_center
  name = "VPCPeeringAccepterRole"

  # Trust policy - allows Requester Account to assume this role
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = [
            "arn:aws:iam::${data.aws_caller_identity.spoke1_account_id.account_id}:root",
            "arn:aws:iam::${data.aws_caller_identity.spoke2_account_id.account_id}:root"
          ]
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# IAM Policy for Accepter - Accept and manage peering connections
resource "aws_iam_role_policy" "log_vpc_peering_accepter_policy" {
  provider = aws.log_center
  name = "logVPCPeeringAccepterPolicy"
  role = aws_iam_role.log_vpc_peering_accepter.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:AcceptVpcPeeringConnection",
          "ec2:DescribeVpcPeeringConnections",
          "ec2:DescribeVpcs",
          "ec2:DescribeRouteTables",
          "ec2:CreateRoute",
          "ec2:DeleteRoute",
          "ec2:ReplaceRoute",
          "ec2:ModifyVpcPeeringConnectionOptions"
        ]
        Resource = "*"
      }
    ]
  })
}

#### VPC Peering Connection Between Spoke1 and Log Center

resource "aws_vpc_peering_connection" "spoke1_to_log" {
  provider    = aws.spoke1
  vpc_id      = aws_vpc.spoke1_vpc.id
  peer_vpc_id = aws_vpc.log_vpc.id
  
  # For cross-region or cross-account peering, specify peer region/account
  peer_region = data.aws_region.log_current.id  # Required for cross-region
  peer_owner_id = data.aws_caller_identity.log_account_id.account_id  # Only if cross-account
  
  auto_accept = false  
  
  tags = {
    Name = "vpc-peering-spoke1-to-log"
  }
}

# Accept the peering connection from the log side
resource "aws_vpc_peering_connection_accepter" "log_accept" {
  provider                  = aws.log_center
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke1_to_log.id
  auto_accept               = true
  
  tags = {
    Name = "vpc-peering-log-accepter"
  }
}

#### Routing Between Spoke1 and Log Center
### Routing Spoke1 to Log
resource "aws_route" "spoke1_to_log_rt01" {
  provider                  = aws.spoke1
  route_table_id            = aws_route_table.spoke1_private_rtb01.id
  destination_cidr_block    = var.log_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke1_to_log.id
}

### Routing Log to Spoke1
resource "aws_route" "log_to_spoke1_rt01" {
  provider                  = aws.log_center
  route_table_id            = aws_route_table.log_private_rtb01.id
  destination_cidr_block    = var.spoke1_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke1_to_log.id
}

#### VPC Peering Connection Between Spoke2 and Log Center

resource "aws_vpc_peering_connection" "spoke2_to_log" {
  provider    = aws.spoke2
  vpc_id      = aws_vpc.spoke2_vpc.id
  peer_vpc_id = aws_vpc.log_vpc.id
  
  # For cross-region or cross-account peering, specify peer region/account
  peer_region = data.aws_region.log_current.id  # Required for cross-region
  peer_owner_id = data.aws_caller_identity.log_account_id.account_id  # Only if cross-account
  
  auto_accept = false  
  
  tags = {
    Name = "vpc-peering-spoke1-to-log"
  }
}

# Accept the peering connection from the log side
resource "aws_vpc_peering_connection_accepter" "log_accept_for_spoke2" {
  provider                  = aws.log_center
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke2_to_log.id
  auto_accept               = true
  
  tags = {
    Name = "spoke2-vpc-peering-log-accepter"
  }
}

#### Routing Between Spoke2 and Log Center
### Routing Spoke2 to Log
resource "aws_route" "spoke2_to_log_rt01" {
  provider                  = aws.spoke2
  route_table_id            = aws_route_table.spoke2_private_rtb01.id
  destination_cidr_block    = var.log_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke2_to_log.id
}

### Routing Log to Spoke2
resource "aws_route" "log_to_spoke2_rt01" {
  provider                  = aws.log_center
  route_table_id            = aws_route_table.log_private_rtb01.id
  destination_cidr_block    = var.spoke2_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke2_to_log.id
}
