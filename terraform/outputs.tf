# terraform/outputs.tf

output "alb_dns_name" {
  description = "URL de acesso ao Backstage (http://<isto>)"
  value       = module.alb.alb_dns_name
}

output "ecs_cluster_name" {
  value = module.ecs_cluster.cluster_name
}

output "backstage_service_name" {
  value = module.ecs_services.backstage_service_name
}

output "postgres_service_name" {
  value = module.ecs_services.postgres_service_name
}

output "backstage_log_group_name" {
  value = module.ecs_services.backstage_log_group_name
}

output "postgres_log_group_name" {
  value = module.ecs_services.postgres_log_group_name
}
