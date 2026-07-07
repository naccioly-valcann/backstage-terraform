output "secret_arn" {
  description = "ARN do secret (usado na task definition: secrets[].valueFrom = \"<secret_arn>:username::\" etc.)"
  value       = aws_secretsmanager_secret.postgres.arn
}

output "secret_name" {
  description = "Nome do secret no Secrets Manager"
  value       = aws_secretsmanager_secret.postgres.name
}

output "db_username" {
  description = "Usuário do Postgres (não sensível por si só, sem a senha)"
  value       = var.db_username
}

output "db_name" {
  description = "Nome do banco de dados"
  value       = var.db_name
}
