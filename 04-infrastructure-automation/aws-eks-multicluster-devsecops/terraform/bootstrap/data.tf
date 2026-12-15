# Retrieve information about the authenticated AWS identity
data "aws_caller_identity" "current" {}


# Retrieve the current AWS partition
data "aws_partition" "current" {}