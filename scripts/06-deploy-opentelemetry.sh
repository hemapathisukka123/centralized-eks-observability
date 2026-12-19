#!/usr/bin/env bash
# PURPOSE: Automate one repeatable step in prerequisites, Terraform provisioning, image publishing, Kubernetes deployment or verification.
set -euo pipefail
: "${KUBE_CONTEXT:?Set KUBE_CONTEXT to target context}"
: "${REGION:?Set REGION to mumbai or frankfurt}"
case "$REGION" in mumbai|frankfurt) ;; *) echo 'Invalid REGION' >&2; exit 1;; esac
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
kubectl --context "$KUBE_CONTEXT" apply -f "$ROOT/kubernetes/namespaces/namespaces.yaml"
kubectl --context "$KUBE_CONTEXT" apply -f "$ROOT/kubernetes/security/service-accounts.yaml"
kubectl --context "$KUBE_CONTEXT" apply -f "$ROOT/kubernetes/opentelemetry/common/collector-config.yaml"
kubectl --context "$KUBE_CONTEXT" apply -f "$ROOT/kubernetes/opentelemetry/$REGION"
echo 'DEBUG exporter only. No data reaches Elasticsearch until a secure exporter is configured.'
