#!/usr/bin/env bash
# PURPOSE: Apply Elastic data/UI/APM custom resources to the dedicated Mumbai observability EKS cluster.
# ECK must already be installed by kubernetes/eck/install.sh.
set -euo pipefail

: "${KUBE_CONTEXT:?Set KUBE_CONTEXT to the dedicated Mumbai observability context}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# Create namespace and encrypted gp3 StorageClass before the Elasticsearch StatefulSet.
kubectl --context "$KUBE_CONTEXT" apply -f "$ROOT/kubernetes/namespaces/namespaces.yaml"
kubectl --context "$KUBE_CONTEXT" apply -f "$ROOT/kubernetes/elasticsearch/storageclass.yaml"

# ECK reconciles these custom resources into StatefulSets/Deployments and internal services.
kubectl --context "$KUBE_CONTEXT" apply -f "$ROOT/kubernetes/elasticsearch/elasticsearch.yaml"
kubectl --context "$KUBE_CONTEXT" apply -f "$ROOT/kubernetes/kibana/kibana.yaml"
kubectl --context "$KUBE_CONTEXT" apply -f "$ROOT/kubernetes/apm-server/apm-server.yaml"

# Show reconciliation status; this does not prove telemetry ingestion is configured.
kubectl --context "$KUBE_CONTEXT" get elasticsearch,kibana,apmserver -n observability
