data "aws_iam_policy_document" "this" {
  count = length(var.allowed_read_principal_arns) > 0 ? 1 : 0

  statement {
    sid    = "AllowReadSecret"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = var.allowed_read_principal_arns
    }

    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
    ]

    resources = [aws_secretsmanager_secret.postgres.arn]
  }
}

resource "aws_secretsmanager_secret_policy" "this" {
  count = length(data.aws_iam_policy_document.this) > 0 ? 1 : 0

  secret_arn = aws_secretsmanager_secret.postgres.arn
  policy     = data.aws_iam_policy_document.this[0].json
}
