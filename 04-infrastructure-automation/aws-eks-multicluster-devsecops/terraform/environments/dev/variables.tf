variable "eks_cluster_role_arn" {
  description = "ARN of the IAM role assumed by the EKS control plane"
  type        = string
  default     = "arn:aws:iam::122610519603:role/ecommerce-dev-eks-cluster-role"
}

variable "eks_node_role_arn" {
  description = "ARN of the IAM role used by EKS worker nodes"
  type        = string
  default     = "arn:aws:iam::122610519603:role/ecommerce-dev-eks-node-role"
}

variable "cluster_admin_principal_arn" {
  description = "IAM role/user ARN granted Kubernetes cluster-admin access (not an STS session ARN)"
  type        = string
  default     = "arn:aws:iam::122610519603:user/demo-microservices"
}

variable "eks_public_access_cidrs" {
  description = "Trusted CIDR ranges allowed to reach the public EKS API endpoint"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enable_coredns_addon" {
  type    = bool
  default = false
}

variable "enable_kube_proxy_addon" {
  type    = bool
  default = false
}

variable "enable_vpc_cni_addon" {
  type    = bool
  default = false
}

