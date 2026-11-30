### Request peering connection to AWS
resource "hcp_aws_network_peering" "hcp_aws_peering" {
  hvn_id          = hcp_hvn.aws_hcp_vault_hvn.hvn_id
  peering_id      = "vpc-requester"
  peer_vpc_id     = aws_vpc.spoke01-vpc.id
  peer_account_id = aws_vpc.spoke01-vpc.owner_id #(aws sts get-caller-identity --profile project-admin)
  peer_vpc_region = var.hcp_region

}

### Accept connection request on AWS

resource "aws_vpc_peering_connection_accepter" "accepter_aws_vpc_from_hvn_vpc" {
  provider                  = aws.spoke01_aws
  vpc_peering_connection_id = hcp_aws_network_peering.hcp_aws_peering.provider_peering_id
  #hcp_aws_network_peering.resource of hcp_aws_network_peering.provider_peering_id
  auto_accept               = true

  tags = {
    Name        = "peering-vpc-accepter"
    environment = "vault-access"
  }
}

### VPC Peering Route hvn => aws
resource "hcp_hvn_route" "hvn_to_aws_vpc_route" {
  hvn_link         = hcp_hvn.aws_hcp_vault_hvn.self_link
  hvn_route_id     = "hvn-to-aws-vpc-route"
  destination_cidr = var.spoke01-vpc-cidr
  target_link      = hcp_aws_network_peering.hcp_aws_peering.self_link
}

### VPC Peering Route aws => hcp
resource "aws_route" "route_to_hvn" {
  provider          = aws.spoke01_aws
  route_table_id            = aws_route_table.spoke01_rtb_01.id
  destination_cidr_block    = hcp_hvn.aws_hcp_vault_hvn.cidr_block
  vpc_peering_connection_id = hcp_aws_network_peering.hcp_aws_peering.provider_peering_id

  depends_on = [aws_vpc_peering_connection_accepter.accepter_aws_vpc_from_hvn_vpc]
}

