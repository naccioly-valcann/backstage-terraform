variable "project_name" {
  description = "backstage-valcann-teste"
  type        = string
}

variable "repository_name" {
  description = "Nome do repositório ECR. Já existe na conta (criado manualmente via guia-github-pipeline-ecr.md, Parte 3.1) — o módulo importa, não recria."
  type        = string
  default     = "backstage-valcann"
}

variable "image_tag_mutability" {
  description = "MUTABLE permite sobrescrever a tag 'latest' a cada push (necessário com o workflow atual, que empurra :latest e :sha). IMMUTABLE exige remover a tag latest do pipeline."
  type        = string
  default     = "MUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability deve ser MUTABLE ou IMMUTABLE."
  }
}

variable "scan_on_push" {
  description = "Scan de vulnerabilidades automático a cada push de imagem."
  type        = bool
  default     = true
}

variable "untagged_image_expiry_days" {
  description = "Dias até expirar imagens sem tag (sobras de build) via lifecycle policy."
  type        = number
  default     = 3
}

variable "max_tagged_image_count" {
  description = "Número máximo de imagens tagueadas mantidas no repositório; o excedente mais antigo expira."
  type        = number
  default     = 15
}

variable "pull_principal_arns" {
  description = "ARNs de roles/usuários autorizados a dar pull (ex.: execution role do ECS, criada no módulo ecs-cluster)."
  type        = list(string)
  default     = []
}

variable "push_principal_arns" {
  description = "ARNs de roles/usuários autorizados a dar push (ex.: role OIDC do GitHub Actions)."
  type        = list(string)
  default     = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
