variable "project_name" {
  description = "backstage-valcann-teste"
  type        = string
}

variable "aws_region" {
  type        = string
  default     = "us-east-1"
}

# ── Rede existente (opcional) ────────────────────────────────────────────────
# Se existing_vpc_id for informado, o módulo NÃO cria VPC, subnets, IGW, EIP,
# NAT Gateway nem route tables — apenas referencia os recursos já existentes.
# Os Security Groups continuam sendo criados normalmente dentro dessa VPC.
variable "existing_vpc_id" {
  description = "ID de uma VPC já existente a ser reaproveitada. Se null (padrão), o módulo cria a rede do zero."
  type        = string
  default     = null
}

variable "existing_public_subnet_ids" {
  description = "IDs das subnets públicas já existentes e já roteadas (obrigatório quando existing_vpc_id é informado)."
  type        = list(string)
  default     = []
}

variable "existing_private_subnet_ids" {
  description = "IDs das subnets privadas já existentes e já roteadas (obrigatório quando existing_vpc_id é informado)."
  type        = list(string)
  default     = []
}

# ── Rede nova (usada apenas quando existing_vpc_id == null) ─────────────────
variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "availability_zones" {
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "tags" {
  type        = map(string)
  default     = {}
}

# ── Validação cruzada ─────────────────────────────────────────────────────────
# Quando existing_vpc_id é informado, as listas de subnets existentes também
# precisam ser informadas (a rede inteira já existe e já está roteada).
check "existing_network_inputs" {
  assert {
    condition = var.existing_vpc_id == null || (
      length(var.existing_public_subnet_ids) > 0 &&
      length(var.existing_private_subnet_ids) > 0
    )
    error_message = "Quando existing_vpc_id é informado, existing_public_subnet_ids e existing_private_subnet_ids também devem ser informados (não podem ficar vazios)."
  }
}
