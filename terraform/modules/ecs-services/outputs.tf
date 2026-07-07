output "backstage_service_name" {
  value = aws_ecs_service.backstage.name
}

output "postgres_service_name" {
  value = aws_ecs_service.postgres.name
}

output "backstage_task_definition_arn" {
  value = aws_ecs_task_definition.backstage.arn
}

output "postgres_task_definition_arn" {
  value = aws_ecs_task_definition.postgres.arn
}

output "service_connect_namespace_arn" {
  value = aws_service_discovery_http_namespace.this.arn
}

output "backstage_log_group_name" {
  value = aws_cloudwatch_log_group.backstage.name
}

output "postgres_log_group_name" {
  value = aws_cloudwatch_log_group.postgres.name
}
