# ── Namespace do ECS Service Connect ─────────────────────────────────────────
# Namespace "API calls only" (HTTP namespace do Cloud Map) — é o tipo
# recomendado para Service Connect, já que a resolução real acontece via o
# proxy Envoy injetado em cada task, não via DNS clássico do Route53.
# O Backstage participa só como client (resolve o alias "postgres"); o
# Postgres participa como client + server (expõe o alias "postgres:5432").
resource "aws_service_discovery_http_namespace" "this" {
  name        = "${var.project_name}.internal"
  description = "Namespace do ECS Service Connect para comunicação interna entre os services do cluster."

  tags = merge(local.common_tags, { Name = "${var.project_name}-service-connect-ns" })
}
