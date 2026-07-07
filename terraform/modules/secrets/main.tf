locals {
  common_tags = merge(
    {
      Project   = var.project_name
      ManagedBy = "Terraform"
    },
    var.tags
  )
}

# ── Senha aleatória do Postgres ──────────────────────────────────────────────
# Gerada uma vez e guardada no state (como qualquer secret do Terraform).
# Caracteres problemáticos para JSON/shell ficam fora do charset especial.
resource "random_password" "postgres" {
  length           = 32
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "postgres" {
  name                     = "${var.project_name}/postgres"
  description              = "Credenciais do Postgres usadas pelo container do banco e pela conexão do Backstage."
  recovery_window_in_days  = var.recovery_window_in_days

  tags = merge(local.common_tags, { Name = "${var.project_name}-postgres-secret" })
}

resource "aws_secretsmanager_secret_version" "postgres" {
  secret_id = aws_secretsmanager_secret.postgres.id

  secret_string = jsonencode({
    username = var.db_username
    password = random_password.postgres.result
    dbname   = var.db_name
  })
}
