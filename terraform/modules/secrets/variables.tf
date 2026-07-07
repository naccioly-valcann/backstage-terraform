variable "project_name" {
  description = "backstage-valcann-teste"
  type        = string
}

variable "db_username" {
  description = "Usuário do Postgres. Usado tanto para inicializar o container (POSTGRES_USER) quanto pela conexão do Backstage."
  type        = string
  default     = "backstage"
}

variable "db_name" {
  description = "Nome do banco de dados (POSTGRES_DB) usado pelo Backstage."
  type        = string
  default     = "backstage"
}

variable "recovery_window_in_days" {
  description = "Dias de retenção antes da exclusão definitiva do secret (0 = exclusão imediata, sem período de graça). 0 enquanto o ambiente ainda está em iteração; considere 7-30 em produção estável."
  type        = number
  default     = 0
}

variable "allowed_read_principal_arns" {
  description = "ARNs de roles/usuários autorizados a ler o secret (ex.: execution role do ECS, criada no módulo ecs-cluster)."
  type        = list(string)
  default     = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
