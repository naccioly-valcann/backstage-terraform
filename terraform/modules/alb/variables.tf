variable "project_name" {
  description = "backstage-valcann-teste"
  type        = string
}

variable "vpc_id" {
  description = "ID da VPC onde o ALB e o target group vivem."
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs das subnets públicas onde o ALB é provisionado (uma por AZ, no mínimo duas)."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "ID do Security Group do ALB (80/443 liberado, já criado no módulo vpc)."
  type        = string
}

variable "target_port" {
  description = "Porta em que o container do Backstage escuta (definida no Dockerfile: EXPOSE 7007)."
  type        = number
  default     = 7007
}

variable "health_check_path" {
  description = "Path de liveness do backend do Backstage (novo backend system: /.backstage/health/v1/liveness)."
  type        = string
  default     = "/.backstage/health/v1/liveness"
}

variable "health_check_interval" {
  type    = number
  default = 30
}

variable "health_check_timeout" {
  type    = number
  default = 5
}

variable "healthy_threshold" {
  type    = number
  default = 2
}

variable "unhealthy_threshold" {
  type    = number
  default = 3
}

variable "deregistration_delay" {
  description = "Segundos que o target group espera drenar conexões antes de remover uma task (padrão AWS é 300s; reduzido para acelerar deploys)."
  type        = number
  default     = 30
}

variable "idle_timeout" {
  type    = number
  default = 60
}

variable "enable_deletion_protection" {
  description = "Bloqueia terraform destroy / exclusão manual do ALB. false enquanto o ambiente ainda está em iteração."
  type        = bool
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
