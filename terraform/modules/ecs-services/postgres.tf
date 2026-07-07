resource "aws_cloudwatch_log_group" "postgres" {
  name              = "/ecs/${var.project_name}/postgres"
  retention_in_days = var.log_retention_days

  tags = merge(local.common_tags, { Name = "${var.project_name}-postgres-logs" })
}

resource "aws_iam_role" "postgres_task" {
  name               = "${var.project_name}-postgres-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume.json

  tags = merge(local.common_tags, { Name = "${var.project_name}-postgres-task" })
}

data "aws_iam_policy_document" "postgres_efs_access" {
  statement {
    effect = "Allow"

    actions = [
      "elasticfilesystem:ClientMount",
      "elasticfilesystem:ClientWrite",
    ]

    resources = [var.efs_file_system_arn]

    condition {
      test     = "StringEquals"
      variable = "elasticfilesystem:AccessPointArn"
      values   = [var.efs_access_point_arn]
    }
  }
}

resource "aws_iam_role_policy" "postgres_efs_access" {
  name   = "${var.project_name}-postgres-efs-access"
  role   = aws_iam_role.postgres_task.id
  policy = data.aws_iam_policy_document.postgres_efs_access.json
}

resource "aws_ecs_task_definition" "postgres" {
  family                   = "${var.project_name}-postgres"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.postgres_cpu
  memory                   = var.postgres_memory
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = aws_iam_role.postgres_task.arn

  # Monta o access point do EFS (uid/gid 999, path /postgres-data) direto em
  # /var/lib/postgresql/data. PGDATA aponta para uma subpasta dentro do mount
  # (não a raiz) para evitar o problema conhecido do Postgres com o diretório
  # "lost+found" que o EFS cria em volumes montados na raiz.
  volume {
    name = "postgres-data"

    efs_volume_configuration {
      file_system_id     = var.efs_file_system_id
      transit_encryption = "ENABLED"

      authorization_config {
        access_point_id = var.efs_access_point_id
        iam             = "ENABLED"
      }
    }
  }

  container_definitions = jsonencode([
    {
      name      = "postgres"
      image     = var.postgres_image
      essential = true

      user = "${var.postgres_uid}:${var.postgres_gid}"

      portMappings = [
        {
          name          = "postgres"
          containerPort = 5432
          protocol      = "tcp"
        }
      ]

      environment = [
        { name = "PGDATA", value = "/var/lib/postgresql/data/pgdata" }
      ]

      secrets = [
        { name = "POSTGRES_USER", valueFrom = "${var.secret_arn}:username::" },
        { name = "POSTGRES_PASSWORD", valueFrom = "${var.secret_arn}:password::" },
        { name = "POSTGRES_DB", valueFrom = "${var.secret_arn}:dbname::" },
      ]

      mountPoints = [
        {
          sourceVolume  = "postgres-data"
          containerPath = "/var/lib/postgresql/data"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.postgres.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "postgres"
        }
      }
    }
  ])

  tags = merge(local.common_tags, { Name = "${var.project_name}-postgres" })
}

resource "aws_ecs_service" "postgres" {
  name            = "postgres"
  cluster         = var.cluster_id
  task_definition = aws_ecs_task_definition.postgres.arn
  desired_count   = 1

  enable_execute_command = true

  # Singleton stateful: NUNCA pode haver 2 instâncias montando o mesmo
  # diretório de dados no EFS ao mesmo tempo (o próprio Postgres se recusaria
  # a subir por causa do lock de postmaster.pid, mas evitamos a corrida por
  # completo). min=0/max=100 força o ECS a derrubar a task antiga por
  # completo antes de subir a nova em vez do rolling update padrão.
  deployment_minimum_healthy_percent = 0
  deployment_maximum_percent         = 100

  network_configuration {
    subnets = var.private_subnet_ids
    # sg_postgres: aceita 5432 vindo de sg_ecs.
    # sg_ecs: precisa estar aqui também porque o SG do mount target do EFS só
    # libera NFS (2049) para origem = sg_ecs (ver modules/vpc/security_groups.tf).
    security_groups  = [var.sg_postgres_id, var.sg_ecs_id]
    assign_public_ip = false
  }

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.this.arn

    service {
      port_name      = "postgres"
      discovery_name = "postgres"

      client_alias {
        port     = 5432
        dns_name = "postgres"
      }
    }
  }

  tags = merge(local.common_tags, { Name = "${var.project_name}-postgres-service" })
}
