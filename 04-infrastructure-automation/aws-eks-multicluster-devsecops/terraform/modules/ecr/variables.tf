
variable "repository_names" {
  description = "Names of ECR repositories"
  type        = set(string)
}

variable "tags" {
  description = "Common AWS resource tags"
  type        = map(string)
  default     = {}
}
