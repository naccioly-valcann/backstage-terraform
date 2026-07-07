# ── Security Group: ALB ──────────────────────────────────────────────────────
# Recebe tráfego HTTP/HTTPS da internet.
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-sg-alb"
  vpc_id      = local.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Saida irrestrita"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-sg-alb" })
}

# ── Security Group: ECS Tasks (Backstage) ────────────────────────────────────
# Aceita tráfego na porta 7007 somente vindo do ALB.
resource "aws_security_group" "ecs" {
  name        = "${var.project_name}-sg-ecs"
  vpc_id      = local.vpc_id

  ingress {
    description     = "Backstage porta 7007 via ALB"
    from_port       = 7007
    to_port         = 7007
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Saida irrestrita (ECR pull, Secrets Manager, etc.)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-sg-ecs" })
}

# ── Security Group: PostgreSQL ───────────────────────────────────────────────
# Aceita conexões na porta 5432 somente vindo das tasks ECS.
resource "aws_security_group" "postgres" {
  name        = "${var.project_name}-sg-postgres"
  vpc_id      = local.vpc_id

  ingress {
    description     = "PostgreSQL via ECS"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs.id]
  }

  egress {
    description = "Saida irrestrita"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-sg-postgres" })
}

# ── Security Group: EFS ──────────────────────────────────────────────────────
# Permite tráfego NFS (porta 2049) somente vindo das tasks ECS.
resource "aws_security_group" "efs" {
  name        = "${var.project_name}-sg-efs"
  vpc_id      = local.vpc_id

  ingress {
    description     = "NFS via ECS"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs.id]
  }

  egress {
    description = "Saida irrestrita"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-sg-efs" })
}
