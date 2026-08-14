output "app_service_name" {
  value = aws_ecs_service.app.name
}

output "postgres_service_name" {
  value = aws_ecs_service.postgres.name
}

output "app_task_definition_arn" {
  value = aws_ecs_task_definition.app.arn
}

output "postgres_task_definition_arn" {
  value = aws_ecs_task_definition.postgres.arn
}

output "service_connect_namespace_arn" {
  value = aws_service_discovery_http_namespace.this.arn
}

output "app_log_group_name" {
  value = aws_cloudwatch_log_group.app.name
}

output "postgres_log_group_name" {
  value = aws_cloudwatch_log_group.postgres.name
}
