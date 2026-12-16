output "repository_urls" {
  value = {
    for name, repo in aws_ecr_repository.cluster-01-ecr :
    name => repo.repository_url
  }
}

output "repository_arns" {
  value = {
    for name, repo in aws_ecr_repository.cluster-01-ecr :
    name => repo.arn
  }
}