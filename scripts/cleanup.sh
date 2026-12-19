#!/usr/bin/env bash
# PURPOSE: Print a cautious cleanup checklist; it intentionally does not delete resources.
set -euo pipefail
cat <<'EOF'
Cleanup is intentionally MANUAL to avoid accidental deletion.
1. Export data, back up Elasticsearch and confirm snapshots are usable.
2. Remove Kubernetes workloads/PVCs ONLY after confirming retention requirements.
3. Review terraform plan -destroy in terraform/environments/dev.
4. Execute terraform destroy ONLY when you intend to delete ALL managed resources.
5. Check orphaned EBS volumes, ELBs, EIPs, NAT gateways, S3 buckets and ECR images.
EOF
