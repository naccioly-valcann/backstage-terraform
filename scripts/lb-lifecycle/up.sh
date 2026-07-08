#!/usr/bin/env bash
# Sobe (fora do Terraform) o ALB/target group/listeners e o service ECS do
# backstage. Idempotente: se algo já existir, reaproveita em vez de
# duplicar/falhar.
#
# Ordem:
#   1. load balancer
#   2. target group
#   3. listener http (:80) e, se ACM_CERTIFICATE_ARN estiver preenchido,
#      listener https (:443)
#   4. Route 53: aponta o Alias do domínio custom pro DNS name novo do ALB
#   5. service postgres -> desired_count=1
#   6. service backstage -> create-service (novo, apontando pro TG novo)
set -euo pipefail
# Evita que o Git Bash/MSYS (Windows) reescreva argumentos tipo
# "/.backstage/health/v1/liveness" para paths Windows (ex.:
# "C:/Program Files/Git/.backstage/..."), o que quebra chamadas da AWS CLI
# com paths que começam com '/'. Sem efeito em Linux/Mac.
export MSYS_NO_PATHCONV=1
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

log "== up: $PROJECT_NAME =="

ALB_ARN="$(alb_arn_by_name)"
if [[ -z "$ALB_ARN" || "$ALB_ARN" == "None" ]]; then
  log "Criando ALB '$ALB_NAME'..."
  IFS=',' read -r -a PUB_SUBNETS <<< "$PUBLIC_SUBNET_IDS"
  ALB_ARN=$("${AWS[@]}" elbv2 create-load-balancer \
    --name "$ALB_NAME" \
    --type application \
    --scheme internet-facing \
    --subnets "${PUB_SUBNETS[@]}" \
    --security-groups "$SG_ALB_ID" \
    --tags "Key=Project,Value=$PROJECT_NAME" "Key=ManagedBy,Value=lb-lifecycle-script" \
    --query 'LoadBalancers[0].LoadBalancerArn' --output text)
  "${AWS[@]}" elbv2 wait load-balancer-available --load-balancer-arns "$ALB_ARN"
else
  log "ALB já existe: $ALB_ARN (reaproveitando)"
fi

ALB_DNS_NAME=$("${AWS[@]}" elbv2 describe-load-balancers --load-balancer-arns "$ALB_ARN" \
  --query 'LoadBalancers[0].DNSName' --output text)
ALB_ZONE_ID=$("${AWS[@]}" elbv2 describe-load-balancers --load-balancer-arns "$ALB_ARN" \
  --query 'LoadBalancers[0].CanonicalHostedZoneId' --output text)

TG_ARN="$(tg_arn_by_name)"
if [[ -z "$TG_ARN" || "$TG_ARN" == "None" ]]; then
  log "Criando target group '$TARGET_GROUP_NAME'..."
  TG_ARN=$("${AWS[@]}" elbv2 create-target-group \
    --name "$TARGET_GROUP_NAME" \
    --protocol HTTP \
    --port "$BACKSTAGE_CONTAINER_PORT" \
    --vpc-id "$VPC_ID" \
    --target-type ip \
    --health-check-protocol HTTP \
    --health-check-path "$HEALTH_CHECK_PATH" \
    --matcher HttpCode=200 \
    --healthy-threshold-count 2 \
    --unhealthy-threshold-count 3 \
    --health-check-interval-seconds 30 \
    --health-check-timeout-seconds 5 \
    --tags "Key=Project,Value=$PROJECT_NAME" "Key=ManagedBy,Value=lb-lifecycle-script" \
    --query 'TargetGroups[0].TargetGroupArn' --output text)
  "${AWS[@]}" elbv2 modify-target-group-attributes \
    --target-group-arn "$TG_ARN" \
    --attributes Key=deregistration_delay.timeout_seconds,Value=30 >/dev/null
else
  log "Target group já existe: $TG_ARN (reaproveitando)"
fi

EXISTING_LISTENERS=$("${AWS[@]}" elbv2 describe-listeners --load-balancer-arn "$ALB_ARN" \
  --query 'Listeners[].Port' --output text)

if ! grep -qw '80' <<< "$EXISTING_LISTENERS"; then
  log "Criando listener HTTP :80..."
  "${AWS[@]}" elbv2 create-listener \
    --load-balancer-arn "$ALB_ARN" \
    --protocol HTTP --port 80 \
    --default-actions "Type=forward,TargetGroupArn=$TG_ARN" >/dev/null
else
  log "Listener :80 já existe."
fi

if [[ -n "${ACM_CERTIFICATE_ARN:-}" && "$ACM_CERTIFICATE_ARN" != TODO* ]]; then
  if ! grep -qw '443' <<< "$EXISTING_LISTENERS"; then
    log "Criando listener HTTPS :443..."
    "${AWS[@]}" elbv2 create-listener \
      --load-balancer-arn "$ALB_ARN" \
      --protocol HTTPS --port 443 \
      --certificates "CertificateArn=$ACM_CERTIFICATE_ARN" \
      --ssl-policy ELBSecurityPolicy-2016-08 \
      --default-actions "Type=forward,TargetGroupArn=$TG_ARN" >/dev/null
  else
    log "Listener :443 já existe."
  fi
else
  log "ACM_CERTIFICATE_ARN não preenchido em config.env — pulando listener HTTPS."
fi

if [[ -n "${ROUTE53_HOSTED_ZONE_ID:-}" && "$ROUTE53_HOSTED_ZONE_ID" != TODO* ]]; then
  log "Atualizando registro Route 53 '$ROUTE53_RECORD_NAME' -> $ALB_DNS_NAME..."
  CHANGE_BATCH=$(cat <<JSON
{
  "Changes": [{
    "Action": "UPSERT",
    "ResourceRecordSet": {
      "Name": "$ROUTE53_RECORD_NAME",
      "Type": "A",
      "AliasTarget": {
        "HostedZoneId": "$ALB_ZONE_ID",
        "DNSName": "$ALB_DNS_NAME",
        "EvaluateTargetHealth": true
      }
    }
  }]
}
JSON
)
  "${AWS[@]}" route53 change-resource-record-sets \
    --hosted-zone-id "$ROUTE53_HOSTED_ZONE_ID" \
    --change-batch "$CHANGE_BATCH" >/dev/null
else
  log "ROUTE53_HOSTED_ZONE_ID não preenchido em config.env — pulando atualização de DNS."
fi

log "Escalando '$POSTGRES_SERVICE_NAME' para 1 task..."
"${AWS[@]}" ecs update-service \
  --cluster "$ECS_CLUSTER" --service "$POSTGRES_SERVICE_NAME" \
  --desired-count 1 >/dev/null
"${AWS[@]}" ecs wait services-stable \
  --cluster "$ECS_CLUSTER" --services "$POSTGRES_SERVICE_NAME"

if service_exists "$ECS_CLUSTER" "$BACKSTAGE_SERVICE_NAME"; then
  log "Service '$BACKSTAGE_SERVICE_NAME' já existe — só garantindo desired_count=1."
  "${AWS[@]}" ecs update-service \
    --cluster "$ECS_CLUSTER" --service "$BACKSTAGE_SERVICE_NAME" \
    --desired-count 1 >/dev/null
else
  log "Criando service '$BACKSTAGE_SERVICE_NAME'..."
  "${AWS[@]}" ecs create-service \
    --cluster "$ECS_CLUSTER" \
    --service-name "$BACKSTAGE_SERVICE_NAME" \
    --task-definition "$BACKSTAGE_TASK_FAMILY" \
    --desired-count 1 \
    --launch-type FARGATE \
    --platform-version LATEST \
    --network-configuration "awsvpcConfiguration={subnets=[${PRIVATE_SUBNET_IDS}],securityGroups=[$SG_ECS_ID],assignPublicIp=DISABLED}" \
    --load-balancers "targetGroupArn=$TG_ARN,containerName=$BACKSTAGE_CONTAINER_NAME,containerPort=$BACKSTAGE_CONTAINER_PORT" \
    --health-check-grace-period-seconds 90 \
    --enable-execute-command \
    --service-connect-configuration "enabled=true,namespace=$SERVICE_CONNECT_NAMESPACE_ARN" \
    --tags "key=Project,value=$PROJECT_NAME" "key=ManagedBy,value=lb-lifecycle-script" >/dev/null
fi

"${AWS[@]}" ecs wait services-stable \
  --cluster "$ECS_CLUSTER" --services "$BACKSTAGE_SERVICE_NAME"

log "== up concluído =="
log "ALB DNS: http://$ALB_DNS_NAME"
[[ -n "${ROUTE53_RECORD_NAME:-}" && "$ROUTE53_HOSTED_ZONE_ID" != TODO* ]] && \
  log "Domínio custom: https://$ROUTE53_RECORD_NAME"
