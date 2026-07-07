output "repository_url" {
  description = "URL completa do repositório (usada no docker build/push e na task definition do ECS)"
  value       = aws_ecr_repository.this.repository_url
}

output "repository_arn" {
  description = "ARN do repositório ECR"
  value       = aws_ecr_repository.this.arn
}

output "repository_name" {
  description = "Nome do repositório ECR"
  value       = aws_ecr_repository.this.name
}

output "registry_id" {
  description = "ID da registry (account ID) onde o repositório vive"
  value       = aws_ecr_repository.this.registry_id
}
