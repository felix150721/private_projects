
resource "aws_ecr_repository" "cluster-01-ecr" {
  for_each = var.repository_names # Create ECR repositories for each name in the set

  name                 = "${var.ecr_prefix}/${each.value}"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = false

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name = "${var.ecr_prefix}/${each.value}"
  }
}