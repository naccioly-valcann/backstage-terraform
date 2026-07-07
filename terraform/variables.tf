# terraform/variables.tf

# ── Provider ──────────────────────────────────────────────────────────────────
variable "aws_profile" {
  description = "Nome do profile AWS CLI local a usar (ex.: definido em ~/.aws/config). Null (padrão) faz o provider cair na cadeia padrão de credenciais (env vars, role da instância, etc.). Defina no seu terraform.tfvars local (fora do git) — não versione o nome do profile aqui, pois normalmente carrega o ID da conta."
  type        = string
  default     = null
}

# ── Rede existente (opcional) ────────────────────────────────────────────────
# Deixe tudo com o valor padrão (null / []) para o Terraform criar a rede do
# zero. Para reaproveitar uma rede já existente na conta, informe os três
# valores abaixo (vpc_id + as duas listas de subnets).
variable "existing_vpc_id" {
  description = "ID de uma VPC já existente a ser reaproveitada. Se null (padrão), a rede é criada do zero."
  type        = string
  default     = null
}

variable "existing_public_subnet_ids" {
  description = "IDs das subnets públicas já existentes (obrigatório quando existing_vpc_id é informado)."
  type        = list(string)
  default     = []
}

variable "existing_private_subnet_ids" {
  description = "IDs das subnets privadas já existentes (obrigatório quando existing_vpc_id é informado)."
  type        = list(string)
  default     = []
}

# ── ECR ────────────────────────────────────────────────────────────────────────
variable "github_actions_role_arn" {
  description = "ARN da IAM role assumida pelo GitHub Actions via OIDC (criada manualmente no guia, Parte 3.3). Se informado, o módulo ecr restringe push ao repositório a essa role via repository policy. Se null, nenhuma restrição extra é aplicada (acesso continua regido pela IAM policy já anexada à role)."
  type        = string
  default     = null
}
