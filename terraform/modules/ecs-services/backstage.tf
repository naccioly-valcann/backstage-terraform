resource "aws_cloudwatch_log_group" "backstage" {
  name              = "/ecs/${var.project_name}/backstage"
  retention_in_days = var.log_retention_days

  tags = merge(local.common_tags, { Name = "${var.project_name}-backstage-logs" })
}

resource "aws_ecs_task_definition" "backstage" {
  family                   = "${var.project_name}-backstage"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.backstage_cpu
  memory                   = var.backstage_memory
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = aws_iam_role.backstage_task.arn

  container_definitions = jsonencode([
    {
      name      = "backstage"
      image     = "${var.ecr_repository_url}:${var.image_tag}"
      essential = true

      portMappings = [
        {
          name          = "backstage"
          containerPort = 7007
          protocol      = "tcp"
        }
      ]

      # POSTGRES_HOST = "postgres": resolvido via Service Connect (client_alias
      # criado no service do Postgres), não é um hostname DNS clássico — só
      # funciona porque este service também tem service_connect_configuration
      # habilitado (ver abaixo).
      environment = [
        { name = "POSTGRES_HOST", value = "postgres" },
        { name = "POSTGRES_PORT", value = "5432" },
      ]

      secrets = [
        { name = "POSTGRES_USER", valueFrom = "${var.secret_arn}:username::" },
        { name = "POSTGRES_PASSWORD", valueFrom = "${var.secret_arn}:password::" },
        { name = "POSTGRES_DB", valueFrom = "${var.secret_arn}:dbname::" },
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.backstage.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "backstage"
        }
      }
    }
  ])

  tags = merge(local.common_tags, { Name = "${var.project_name}-backstage" })
}

resource "aws_ecs_service" "backstage" {
  name            = "backstage"
  cluster         = var.cluster_id
  task_definition = aws_ecs_task_definition.backstage.arn
  desired_count   = 1

  enable_execute_command = true

  # Backend do Backstage pode levar um tempo pra terminar de inicializar os
  # plugins — dá folga antes do ALB começar a considerar falha de health check.
  health_check_grace_period_seconds = 90

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.sg_ecs_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.alb_target_group_arn
    container_name    = "backstage"
    container_port    = 7007
  }

  # Habilitado só como client (sem bloco service{}) — precisa disso pra
  # conseguir resolver o alias "postgres" exposto pelo service do Postgres.
  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.this.arn
  }

  # Sobe depois do Postgres pra evitar o Backstage falhar logo na primeira
  # tentativa de conexão com o banco ainda não disponível (não é bloqueante,
  # o app já tem retry de conexão, mas evita ruído nos logs/alarms iniciais).
  depends_on = [aws_ecs_service.postgres]

  tags = merge(local.common_tags, { Name = "${var.project_name}-backstage-service" })
}
