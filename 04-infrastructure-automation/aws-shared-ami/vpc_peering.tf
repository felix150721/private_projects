### Request peering connection to AWS Spoke01
resource "hcp_aws_network_peering" "spoke01_hcp_aws_peering" {
  hvn_id          = hcp_hvn.aws_hcp_vault_hvn.hvn_id
  peering_id      = "vpc-requester"
  peer_vpc_id     = aws_vpc.spoke01-vpc.id
  peer_account_id = aws_vpc.spoke01-vpc.owner_id #(aws sts get-caller-identity --profile project-admin)
  peer_vpc_region = var.spoke01_region

}

### Accept connection request on AWS Spoke01

resource "aws_vpc_peering_connection_accepter" "spoke01_accepter_aws_vpc_from_hvn_vpc" {
  provider                  = aws.spoke01_aws
  vpc_peering_connection_id = hcp_aws_network_peering.spoke01_hcp_aws_peering.provider_peering_id
  #hcp_aws_network_peering.resource of hcp_aws_network_peering.provider_peering_id
  auto_accept               = true

  tags = {
    Name        = "branch01-peering-vpc-accepter"
    environment = "vault-access"
  }
}

### Request peering connection to AWS Spoke02
resource "hcp_aws_network_peering" "spoke02_hcp_aws_peering" {
  hvn_id          = hcp_hvn.aws_hcp_vault_hvn.hvn_id
  peering_id      = "vpc-requester-spoke02"
  peer_vpc_id     = aws_vpc.spoke02-vpc.id
  peer_account_id = aws_vpc.spoke02-vpc.owner_id #(aws sts get-caller-identity --profile project-admin)
  peer_vpc_region = var.spoke02_region

}

### Accept connection request on AWS Spoke02

resource "aws_vpc_peering_connection_accepter" "spoke02_accepter_aws_vpc_from_hvn_vpc" {
  provider                  = aws.spoke02_aws
  vpc_peering_connection_id = hcp_aws_network_peering.spoke02_hcp_aws_peering.provider_peering_id
  #hcp_aws_network_peering.resource of hcp_aws_network_peering.provider_peering_id
  auto_accept               = true

  tags = {
    Name        = "branch02-peering-vpc-accepter"
    environment = "vault-access"
  }
}

#--------------------------------------------------------------------------------------------------------------------------

### VPC Peering Route hvn => aws spoke01
resource "hcp_hvn_route" "hvn_to_aws_spoke01_vpc_route" {
  hvn_link         = hcp_hvn.aws_hcp_vault_hvn.self_link
  hvn_route_id     = "hvn-to-aws-spoke01-vpc-route"
  destination_cidr = var.spoke01-vpc-cidr
  target_link      = hcp_aws_network_peering.spoke01_hcp_aws_peering.self_link
}

### VPC Peering Route aws spoke01 => hcp
resource "aws_route" "spoke01_route_to_hvn" {
  provider          = aws.spoke01_aws
  route_table_id            = aws_route_table.spoke01_rtb_01.id
  destination_cidr_block    = hcp_hvn.aws_hcp_vault_hvn.cidr_block
  vpc_peering_connection_id = hcp_aws_network_peering.spoke01_hcp_aws_peering.provider_peering_id

  depends_on = [aws_vpc_peering_connection_accepter.spoke01_accepter_aws_vpc_from_hvn_vpc]
}

### VPC Peering Route hvn => aws spoke02
resource "hcp_hvn_route" "hvn_to_aws_spoke02_vpc_route" {
  hvn_link         = hcp_hvn.aws_hcp_vault_hvn.self_link
  hvn_route_id     = "hvn-to-aws-spoke02-vpc-route"
  destination_cidr = var.spoke02-vpc-cidr
  target_link      = hcp_aws_network_peering.spoke02_hcp_aws_peering.self_link
}

### VPC Peering Route aws spoke02 => hcp
resource "aws_route" "spoke02_route_to_hvn" {
  provider          = aws.spoke02_aws
  route_table_id            = aws_route_table.spoke02_rtb_01.id
  destination_cidr_block    = hcp_hvn.aws_hcp_vault_hvn.cidr_block
  vpc_peering_connection_id = hcp_aws_network_peering.spoke02_hcp_aws_peering.provider_peering_id

  depends_on = [aws_vpc_peering_connection_accepter.spoke02_accepter_aws_vpc_from_hvn_vpc]
}
