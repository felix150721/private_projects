
variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.36"
}

variable "cluster_role_arn" {
  type = string
}

variable "node_role_arn" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "cluster_admin_principal_arn" {
  type = string
}

variable "public_access_cidrs" {
  type = list(string)

#   validation {
#     condition = (
#       length(var.public_access_cidrs) > 0 &&
#       alltrue([
#         for cidr in var.public_access_cidrs :
#         can(cidrhost(cidr, 0)) &&
#         cidr != "0.0.0.0/0"
#       ])
#     )
#     error_message = "Provide trusted CIDR ranges, not 0.0.0.0/0."
#   }
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "tags" {
  type    = map(string)
  default = {}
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
