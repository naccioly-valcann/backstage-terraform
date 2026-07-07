# backstage-valcann-teste — Infraestrutura Terraform

Infraestrutura AWS para hospedar um [Backstage](https://backstage.io) em ECS Fargate, provisionada via Terraform.

## Arquitetura

- **VPC** — cria rede do zero ou reaproveita uma VPC/subnets já existentes na conta (ver `existing_vpc_id`).
- **ECR** — repositório da imagem Docker do Backstage.
- **EFS** — armazenamento persistente do Postgres (access point com POSIX/IAM).
- **Secrets Manager** — credenciais do Postgres (usuário/senha gerados via `random_password`).
- **ALB** — internet-facing, target group com health check em `/.backstage/health/v1/liveness`.
- **ECS Cluster + Services (Fargate)** — services de `postgres` e `backstage`, descoberta interna via ECS Service Connect.

Domínio custom (`backstage.nathaccioly.online`), certificado ACM e listener HTTPS no ALB foram criados **manualmente no console AWS** (não gerenciados por este Terraform) — ver seção abaixo.

Diagrama completo: `arquitetura-aws-backstage-valcann.svg`.

## Uso

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # ajuste os valores
terraform init
terraform plan
terraform apply
```

`terraform.tfvars` é ignorado pelo git — nunca versionar (contém IDs de conta/rede).

### Principais variáveis (`variables.tf`)

| Variável | Default | Descrição |
|---|---|---|
| `aws_profile` | `null` | Profile AWS CLI local. Null usa a cadeia padrão de credenciais. |
| `existing_vpc_id` | `null` | Se informado, reaproveita VPC/subnets existentes em vez de criar do zero. |
| `existing_public_subnet_ids` / `existing_private_subnet_ids` | `[]` | Obrigatórias quando `existing_vpc_id` é informado. |
| `github_actions_role_arn` | `null` | Restringe push no ECR à role OIDC do GitHub Actions. |

### Outputs úteis

`alb_dns_name`, `ecs_cluster_name`, `backstage_service_name`, `postgres_service_name`, `backstage_log_group_name`, `postgres_log_group_name`.

## Domínio, TLS e deploy da aplicação

- Hosted zone (Route 53) e certificado (ACM, DNS-validated) para `nathaccioly.online` foram criados manualmente no console.
- Listener HTTPS (443) do ALB e o registro `A`/alias do subdomínio também foram configurados manualmente.
- CI/CD da aplicação (build da imagem, push no ECR, deploy no ECS) roda via GitHub Actions no repositório da aplicação Backstage — ver `guia-github-pipeline-ecr.md`.

## Segurança

- Nenhum segredo (senha, chave, token) é versionado — credenciais do Postgres vivem só no Secrets Manager.
- `.gitignore` bloqueia `terraform.tfvars`, `*.tfstate*` e `.terraform/`.
