output "alb_arn" {
  description = "ARN do Load Balancer"
  value       = aws_lb.this.arn
}

output "alb_dns_name" {
  description = "DNS name do ALB — vira o valor de ALB_HOSTNAME no app-config.production.yaml"
  value       = aws_lb.this.dns_name
}

output "alb_zone_id" {
  description = "Zone ID do ALB (útil para criar um alias Route53 depois, se houver domínio próprio)"
  value       = aws_lb.this.zone_id
}

output "target_group_arn" {
  description = "ARN do target group do Backstage — referenciado no load_balancer{} da task definition/service no ecs-services"
  value       = aws_lb_target_group.backstage.arn
}

output "listener_arn" {
  description = "ARN do listener HTTP:80"
  value       = aws_lb_listener.http.arn
}
