### Request peering connection to AWS
resource "hcp_aws_network_peering" "hcp_aws_peering" {
  hvn_id          = hcp_hvn.aws_hcp_vault_hvn.hvn_id
  peering_id      = "vpc-requester"
  peer_vpc_id     = aws_vpc.peering-vpc.id
  peer_account_id = aws_vpc.peering-vpc.owner_id
  peer_vpc_region = var.region

}

### Accept connection request on AWS

resource "aws_vpc_peering_connection_accepter" "accepter_aws_vpc_from_hvn_vpc" {
  vpc_peering_connection_id = hcp_aws_network_peering.hcp_aws_peering.provider_peering_id
  auto_accept               = true

  tags = {
    Name        = "peering-vpc-accepter"
    environment = "vault-access"
  }
}

### VPC Peering Route 
resource "hcp_hvn_route" "hvn_to_aws_vpc_route" {
  hvn_link         = hcp_hvn.aws_hcp_vault_hvn.self_link
  hvn_route_id     = "hvn--to-aws-vpc-route"
  destination_cidr = aws_vpc.peering-vpc.cidr_block
  target_link      = hcp_aws_network_peering.hcp_aws_peering.self_link
}

resource "aws_route" "route_to_hvn" {
  route_table_id            = aws_route_table.private-rtb.id
  destination_cidr_block    = hcp_hvn.aws_hcp_vault_hvn.cidr_block
  vpc_peering_connection_id = hcp_aws_network_peering.hcp_aws_peering.provider_peering_id

  depends_on = [aws_vpc_peering_connection_accepter.accepter_aws_vpc_from_hvn_vpc]
}

