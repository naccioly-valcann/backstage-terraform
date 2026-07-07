output "cluster_id" {
  description = "ID do cluster ECS"
  value       = aws_ecs_cluster.this.id
}

output "cluster_name" {
  description = "Nome do cluster ECS"
  value       = aws_ecs_cluster.this.name
}

output "cluster_arn" {
  description = "ARN do cluster ECS"
  value       = aws_ecs_cluster.this.arn
}

output "execution_role_arn" {
  description = "ARN da execution role compartilhada pelas task definitions (Backstage + Postgres)"
  value       = aws_iam_role.execution.arn
}
