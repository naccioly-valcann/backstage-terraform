variable "project_name" {
  description = "backstage-valcann-teste"
  type        = string
}

variable "enable_container_insights" {
  description = "Habilita Container Insights (métricas detalhadas por task/container). Custo extra de CloudWatch Metrics."
  type        = bool
  default     = false
}

variable "secret_arn" {
  description = "ARN do secret do Postgres (módulo secrets) — a execution role precisa ler esse secret para injetar POSTGRES_USER/PASSWORD/DB via secrets[] na task definition."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
