
resource "aws_ecr_repository" "this" {
  for_each = var.repository_names # Create ECR repositories for each name in the set

  name = each.value # Set the repository name to the current value in the iteration

  image_tag_mutability = "IMMUTABLE" # Set image tag mutability to IMMUTABLE to prevent overwriting existing tags

  image_scanning_configuration {
    scan_on_push = true # Enable basic vulnerability scanning on image push
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  force_delete = false

  tags = merge(var.tags, {
    Name = each.value
  })
}
