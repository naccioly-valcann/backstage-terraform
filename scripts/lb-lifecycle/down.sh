#!/usr/bin/env bash
# Derruba (fora do Terraform) as tasks do backstage e o ALB/target
# group/listeners. Tanto o service do backstage quanto o do postgres só são
# escalados a 0 (services continuam existindo, dado do postgres fica
# intacto no EFS). Idempotente: pode rodar de novo mesmo se já estiver tudo
# parado.
#
# Ordem (inversa da criação, por causa de dependências da AWS):
#   1. service backstage  -> desired_count=0
#   2. service postgres   -> desired_count=0
#   3. listeners (http/https) -> delete
#   4. target group       -> delete
#   5. load balancer      -> delete
set -euo pipefail
export MSYS_NO_PATHCONV=1
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

log "== down: $PROJECT_NAME =="

if service_exists "$ECS_CLUSTER" "$BACKSTAGE_SERVICE_NAME"; then
  log "Escalando '$BACKSTAGE_SERVICE_NAME' para 0 tasks..."
  "${AWS[@]}" ecs update-service \
    --cluster "$ECS_CLUSTER" --service "$BACKSTAGE_SERVICE_NAME" \
    --desired-count 0 >/dev/null
  "${AWS[@]}" ecs wait services-stable \
    --cluster "$ECS_CLUSTER" --services "$BACKSTAGE_SERVICE_NAME"
else
  log "Service '$BACKSTAGE_SERVICE_NAME' já não existe, ok."
fi

if service_exists "$ECS_CLUSTER" "$POSTGRES_SERVICE_NAME"; then
  log "Escalando '$POSTGRES_SERVICE_NAME' para 0 tasks..."
  "${AWS[@]}" ecs update-service \
    --cluster "$ECS_CLUSTER" --service "$POSTGRES_SERVICE_NAME" \
    --desired-count 0 >/dev/null
  "${AWS[@]}" ecs wait services-stable \
    --cluster "$ECS_CLUSTER" --services "$POSTGRES_SERVICE_NAME"
else
  log "Service '$POSTGRES_SERVICE_NAME' já não existe, ok."
fi

ALB_ARN="$(alb_arn_by_name)"
if [[ -n "$ALB_ARN" && "$ALB_ARN" != "None" ]]; then
  log "ALB encontrado: $ALB_ARN"

  LISTENER_ARNS=$("${AWS[@]}" elbv2 describe-listeners \
    --load-balancer-arn "$ALB_ARN" --query 'Listeners[].ListenerArn' --output text)
  for larn in $LISTENER_ARNS; do
    log "Deletando listener $larn..."
    "${AWS[@]}" elbv2 delete-listener --listener-arn "$larn"
  done

  log "Deletando load balancer $ALB_ARN..."
  "${AWS[@]}" elbv2 delete-load-balancer --load-balancer-arn "$ALB_ARN"
  "${AWS[@]}" elbv2 wait load-balancers-deleted --load-balancer-arns "$ALB_ARN" || true
else
  log "ALB '$ALB_NAME' já não existe, ok."
fi

TG_ARN="$(tg_arn_by_name)"
if [[ -n "$TG_ARN" && "$TG_ARN" != "None" ]]; then
  log "Deletando target group $TG_ARN..."
  "${AWS[@]}" elbv2 delete-target-group --target-group-arn "$TG_ARN"
else
  log "Target group '$TARGET_GROUP_NAME' já não existe, ok."
fi

log "== down concluído. Tasks de backstage e ALB fora do ar; services (backstage e postgres) preservados. =="
