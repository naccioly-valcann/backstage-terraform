#!/usr/bin/env bash
# Funções compartilhadas por up.sh e down.sh.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.env"

AWS=(aws --profile "$AWS_PROFILE" --region "$AWS_REGION")

log() { echo "[lb-lifecycle] $*" >&2; }

alb_arn_by_name() {
  "${AWS[@]}" elbv2 describe-load-balancers --names "$ALB_NAME" \
    --query 'LoadBalancers[0].LoadBalancerArn' --output text 2>/dev/null || true
}

tg_arn_by_name() {
  "${AWS[@]}" elbv2 describe-target-groups --names "$TARGET_GROUP_NAME" \
    --query 'TargetGroups[0].TargetGroupArn' --output text 2>/dev/null || true
}

service_exists() {
  local cluster="$1" service="$2"
  local status
  status=$("${AWS[@]}" ecs describe-services --cluster "$cluster" --services "$service" \
    --query 'services[0].status' --output text 2>/dev/null || echo "MISSING")
  [[ "$status" == "ACTIVE" ]]
}
