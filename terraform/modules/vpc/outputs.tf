# ── VPC ─────────────────────────────────────────────────────────────────────
output "vpc_id" {
  description = "ID da VPC (criada pelo módulo ou reaproveitada via existing_vpc_id)"
  value       = local.vpc_id
}

output "vpc_cidr" {
  description = "Bloco CIDR da VPC"
  value       = local.vpc_cidr_effective
}

output "vpc_created" {
  description = "true se o módulo criou a VPC, false se reaproveitou uma rede existente"
  value       = local.create_vpc
}

# ── Subnets ──────────────────────────────────────────────────────────────────
output "public_subnet_ids" {
  description = "IDs das subnets públicas (para o ALB)"
  value       = local.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs das subnets privadas (para ECS, PostgreSQL, EFS)"
  value       = local.private_subnet_ids
}

# ── Security Groups ───────────────────────────────────────────────────────────
output "sg_alb_id" {
  description = "ID do Security Group do ALB"
  value       = aws_security_group.alb.id
}

output "sg_ecs_id" {
  description = "ID do Security Group das tasks ECS"
  value       = aws_security_group.ecs.id
}

output "sg_postgres_id" {
  description = "ID do Security Group do PostgreSQL"
  value       = aws_security_group.postgres.id
}

output "sg_efs_id" {
  description = "ID do Security Group do EFS"
  value       = aws_security_group.efs.id
}

# ── NAT / IGW ────────────────────────────────────────────────────────────────
# null quando a rede é reaproveitada (esses recursos não existem no módulo).
output "nat_gateway_id" {
  description = "ID do NAT Gateway"
  value       = local.create_vpc ? aws_nat_gateway.this[0].id : null
}

output "internet_gateway_id" {
  description = "ID do Internet Gateway"
  value       = local.create_vpc ? aws_internet_gateway.this[0].id : null
}
