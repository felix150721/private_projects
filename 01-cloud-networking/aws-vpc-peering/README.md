### AWS VPC Peering with terraform ###

In this project, VPC peering helps to connect forntend private host and backend private host.

Project data includes : 

![VPC Architecture](Assets/vpc_peering_diagram.png)

VPC :

    Frontend VPC cidr - 10.0.0.0/16

    Backend VPC cidr - 172.10.0.0/16

Subnets :

    Frontend public subnet - 10.0.1.0/24
    Frontend private subnet - 10.0.100.0/24

    Backend public subnet - 172.10.1.0/24
    Backend private subnet - 172.10.100.0/24

Require route table :

    local - To communicat with VPC

    IGW - To connect outside internet for public subnets

    NAT_GW - To connect outside internet for private subnets through IGW

-----------------------------------------------------------------------------------------------------------------------------------------------------------------

