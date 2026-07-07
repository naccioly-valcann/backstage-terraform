data "aws_iam_policy_document" "ssm_exec" {
  statement {
    effect = "Allow"

    actions = [
      "ssmmessages:CreateControlChannel",
      "ssmmessages:CreateDataChannel",
      "ssmmessages:OpenControlChannel",
      "ssmmessages:OpenDataChannel",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role" "backstage_task" {
  name               = "${var.project_name}-backstage-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume.json

  tags = merge(local.common_tags, { Name = "${var.project_name}-backstage-task" })
}

resource "aws_iam_role_policy" "backstage_ssm_exec" {
  name   = "${var.project_name}-backstage-ssm-exec"
  role   = aws_iam_role.backstage_task.id
  policy = data.aws_iam_policy_document.ssm_exec.json
}

resource "aws_iam_role_policy" "postgres_ssm_exec" {
  name   = "${var.project_name}-postgres-ssm-exec"
  role   = aws_iam_role.postgres_task.id
  policy = data.aws_iam_policy_document.ssm_exec.json
}
