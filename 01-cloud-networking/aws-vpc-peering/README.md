### AWS VPC Peering with terraform ###

In this project we use VPC peering to connect the private host in the frontend to the private host in the backend.

## Problem

Hosts in the frontend are in a different VPC to those in the backend. By default private hosts in different VPCs cannot communicate with each other using their private IPs as VPCs use their own private IP address ranges and have their own route tables.

## Solution

Use Terraform to establish a VPC peering connection between the frontend and backend VPCs. After creating the connection, update the public and private route tables in each VPC to include the peer VPC CIDR block. Then update the security groups to allow the required cross VPC communication.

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