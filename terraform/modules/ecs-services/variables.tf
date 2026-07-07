variable "project_name" {
  description = "backstage-valcann-teste"
  type        = string
}

variable "aws_region" {
  description = "Região AWS (usada na configuração de logs awslogs)."
  type        = string
  default     = "us-east-1"
}

# ── Cluster / rede ────────────────────────────────────────────────────────────
variable "cluster_id" {
  type = string
}

variable "execution_role_arn" {
  description = "ARN da execution role compartilhada, criada no módulo ecs-cluster."
  type        = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "sg_ecs_id" {
  description = "SG das tasks 'gerais' do ECS (recebe 7007 do ALB; também é o SG de origem liberado pelo SG do Postgres e pelo SG do EFS)."
  type        = string
}

variable "sg_postgres_id" {
  description = "SG do Postgres (aceita 5432 vindo de sg_ecs)."
  type        = string
}

# ── Imagem / ECR ──────────────────────────────────────────────────────────────
variable "ecr_repository_url" {
  type = string
}

variable "image_tag" {
  description = "Tag da imagem do Backstage a ser implantada (o workflow do GitHub Actions publica :latest e :<sha>)."
  type        = string
  default     = "latest"
}

# ── EFS (Postgres) ────────────────────────────────────────────────────────────
variable "efs_file_system_id" {
  type = string
}

variable "efs_file_system_arn" {
  type = string
}

variable "efs_access_point_id" {
  type = string
}

variable "efs_access_point_arn" {
  type = string
}

# ── Secrets ───────────────────────────────────────────────────────────────────
variable "secret_arn" {
  description = "ARN do secret do Postgres (username/password/dbname)."
  type        = string
}

# ── ALB ───────────────────────────────────────────────────────────────────────
variable "alb_target_group_arn" {
  type = string
}

# ── Sizing ────────────────────────────────────────────────────────────────────
variable "backstage_cpu" {
  type    = string
  default = "512"
}

variable "backstage_memory" {
  type    = string
  default = "1024"
}

variable "postgres_cpu" {
  type    = string
  default = "512"
}

variable "postgres_memory" {
  type    = string
  default = "1024"
}

variable "postgres_image" {
  description = "Imagem Docker oficial do Postgres (uid/gid 999, alinhado ao access point do EFS)."
  type        = string
  default     = "postgres:16-alpine"
}

# uid/gid com que o container do Postgres roda de fato (containerDefinitions[].user).
# TEM que bater com var.postgres_uid/postgres_gid usados no módulo efs para
# criar o access point — se divergirem, volta o erro de permissão no mount.
variable "postgres_uid" {
  type    = number
  default = 999
}

variable "postgres_gid" {
  type    = number
  default = 999
}

variable "log_retention_days" {
  type    = number
  default = 14
}

variable "tags" {
  type    = map(string)
  default = {}
}
