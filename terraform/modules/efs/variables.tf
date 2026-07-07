variable "project_name" {
  description = "backstage-valcann-teste"
  type        = string
}

variable "private_subnet_ids" {
  description = "IDs das subnets privadas onde os mount targets serão criados (um por subnet/AZ)."
  type        = list(string)
}

variable "efs_security_group_id" {
  description = "ID do Security Group que libera NFS (2049) a partir das tasks ECS — já criado no módulo vpc."
  type        = string
}

# ── Access point do Postgres ─────────────────────────────────────────────────
variable "postgres_access_point_path" {
  description = "Caminho dentro do EFS exposto pelo access point do Postgres."
  type        = string
  default     = "/postgres-data"
}

variable "postgres_uid" {
  description = "UID com que o container do Postgres roda (imagem oficial postgres:* usa 999)."
  type        = number
  default     = 999
}

variable "postgres_gid" {
  description = "GID com que o container do Postgres roda (imagem oficial postgres:* usa 999)."
  type        = number
  default     = 999
}

# ── Backup ────────────────────────────────────────────────────────────────────
variable "enable_backup" {
  description = "Habilita o backup automático do AWS Backup para o file system. Como o Postgres roda sem RDS, o EFS é o único lugar onde os dados existem — recomendado manter true."
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
