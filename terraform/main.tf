# terraform/main.tf
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = var.aws_profile
}

module "vpc" {
  source       = "./modules/vpc"
  project_name = "backstage-valcann-teste"

  existing_vpc_id              = var.existing_vpc_id
  existing_public_subnet_ids   = var.existing_public_subnet_ids
  existing_private_subnet_ids  = var.existing_private_subnet_ids
}

module "ecr" {
  source       = "./modules/ecr"
  project_name = "backstage-valcann-teste"

  repository_name = "backstage-valcann"

  # Sem execution role do ECS ainda (vem no módulo ecs-cluster) -> pull
  # liberado só por IAM por enquanto. Push restrito à role do GitHub Actions
  # quando o ARN for informado (ver variables.tf).
  push_principal_arns = var.github_actions_role_arn != null ? [var.github_actions_role_arn] : []
}

module "efs" {
  source       = "./modules/efs"
  project_name = "backstage-valcann-teste"

  private_subnet_ids    = module.vpc.private_subnet_ids
  efs_security_group_id = module.vpc.sg_efs_id

  enable_backup = true
}

module "secrets" {
  source       = "./modules/secrets"
  project_name = "backstage-valcann-teste"

  recovery_window_in_days = 0
}

module "alb" {
  source       = "./modules/alb"
  project_name = "backstage-valcann-teste"

  vpc_id                 = module.vpc.vpc_id
  public_subnet_ids      = module.vpc.public_subnet_ids
  alb_security_group_id  = module.vpc.sg_alb_id
}

module "ecs_cluster" {
  source       = "./modules/ecs-cluster"
  project_name = "backstage-valcann-teste"

  enable_container_insights = false
  secret_arn                 = module.secrets.secret_arn
}

module "ecs_services" {
  source       = "./modules/ecs-services"
  project_name = "backstage-valcann-teste"

  cluster_id          = module.ecs_cluster.cluster_id
  execution_role_arn  = module.ecs_cluster.execution_role_arn

  private_subnet_ids = module.vpc.private_subnet_ids
  sg_ecs_id           = module.vpc.sg_ecs_id
  sg_postgres_id       = module.vpc.sg_postgres_id

  ecr_repository_url = module.ecr.repository_url

  efs_file_system_id    = module.efs.file_system_id
  efs_file_system_arn   = module.efs.file_system_arn
  efs_access_point_id   = module.efs.postgres_access_point_id
  efs_access_point_arn  = module.efs.postgres_access_point_arn

  secret_arn = module.secrets.secret_arn

  alb_target_group_arn = module.alb.target_group_arn

  aws_region = "us-east-1"
}

# ── Importa o repositório ECR criado manualmente (guia-github-pipeline-ecr.md) ──
# O repositório já existe na conta (aws ecr create-repository rodado à mão).
# Este bloco adota o recurso existente no primeiro "terraform apply" em vez
# de tentar criar um novo (o que falharia, pois o nome já está em uso).
# Import blocks só são permitidos no módulo raiz — por isso fica aqui, e não
# dentro de modules/ecr. É seguro manter mesmo após o primeiro apply: uma vez
# que o recurso já está no state, o bloco vira no-op.
import {
  to = module.ecr.aws_ecr_repository.this
  id = "backstage-valcann"
}

# ── Importa os Security Groups que já existem na VPC reaproveitada ──────────
# A VPC apontada em existing_vpc_id já tinha esses 4 SGs de um apply anterior
# deste mesmo projeto (os nomes batem com o padrão gerado pelo módulo) — por
# isso o "create" dava erro de Duplicate. Em vez de criar de novo, buscamos o
# ID atual de cada um via data source (a partir do vpc_id + nome) e importamos
# para o state. Só faz sentido enquanto existing_vpc_id estiver preenchido;
# se um dia voltar para o modo "criar VPC do zero", remova este bloco.
data "aws_security_group" "existing_alb" {
  vpc_id = var.existing_vpc_id

  filter {
    name   = "group-name"
    values = ["backstage-valcann-teste-sg-alb"]
  }
}

data "aws_security_group" "existing_ecs" {
  vpc_id = var.existing_vpc_id

  filter {
    name   = "group-name"
    values = ["backstage-valcann-teste-sg-ecs"]
  }
}

data "aws_security_group" "existing_postgres" {
  vpc_id = var.existing_vpc_id

  filter {
    name   = "group-name"
    values = ["backstage-valcann-teste-sg-postgres"]
  }
}

data "aws_security_group" "existing_efs" {
  vpc_id = var.existing_vpc_id

  filter {
    name   = "group-name"
    values = ["backstage-valcann-teste-sg-efs"]
  }
}

import {
  to = module.vpc.aws_security_group.alb
  id = data.aws_security_group.existing_alb.id
}

import {
  to = module.vpc.aws_security_group.ecs
  id = data.aws_security_group.existing_ecs.id
}

import {
  to = module.vpc.aws_security_group.postgres
  id = data.aws_security_group.existing_postgres.id
}

import {
  to = module.vpc.aws_security_group.efs
  id = data.aws_security_group.existing_efs.id
}