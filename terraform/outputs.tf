# terraform/outputs.tf

output "alb_dns_name" {
  description = "URL de acesso à Alfaia (http://<isto>)"
  value       = module.alb.alb_dns_name
}

output "ecs_cluster_name" {
  value = module.ecs_cluster.cluster_name
}

output "app_service_name" {
  value = module.ecs_services.app_service_name
}

output "postgres_service_name" {
  value = module.ecs_services.postgres_service_name
}

output "app_log_group_name" {
  value = module.ecs_services.app_log_group_name
}

output "postgres_log_group_name" {
  value = module.ecs_services.postgres_log_group_name
}
