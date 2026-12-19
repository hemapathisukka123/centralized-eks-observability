#!/usr/bin/env bash
# PURPOSE: Automate one repeatable step in prerequisites, Terraform provisioning, image publishing, Kubernetes deployment or verification.
set -euo pipefail
: "${KUBE_CONTEXT:?Set KUBE_CONTEXT}"
kubectl --context "$KUBE_CONTEXT" get nodes -o wide
kubectl --context "$KUBE_CONTEXT" get pods -A
kubectl --context "$KUBE_CONTEXT" get elasticsearch,kibana,apmserver -n observability || true
kubectl --context "$KUBE_CONTEXT" get pvc -n observability || true
