#!/usr/bin/env bash
# PURPOSE: Apply Kibana ALB Ingress with the caller's public IPv4 CIDR allowlist.
set -euo pipefail
: "${KUBE_CONTEXT:?Set KUBE_CONTEXT (example: observability)}"
: "${ADMIN_PUBLIC_CIDR:?Set ADMIN_PUBLIC_CIDR to your public IPv4 CIDR, e.g. 198.51.100.25/32}"
if [[ ! "$ADMIN_PUBLIC_CIDR" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}/32$ ]]; then
  echo "ADMIN_PUBLIC_CIDR must be a single IPv4 address with /32." >&2
  exit 1
fi
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
sed "s|REPLACE_WITH_YOUR_PUBLIC_IP/32|${ADMIN_PUBLIC_CIDR}|g" "$ROOT/kubernetes/kibana/ingress.yaml" > "$tmp"
kubectl --context "$KUBE_CONTEXT" apply -f "$tmp"
echo "Waiting for ALB hostname..."
kubectl --context "$KUBE_CONTEXT" -n observability get ingress kibana-alb --watch
