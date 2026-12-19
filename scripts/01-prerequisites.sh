#!/usr/bin/env bash
# PURPOSE: Automate one repeatable step in prerequisites, Terraform provisioning, image publishing, Kubernetes deployment or verification.
set -euo pipefail
for cmd in aws terraform kubectl docker git python3; do command -v "$cmd" >/dev/null && echo "OK $cmd" || echo "MISSING $cmd"; done
aws sts get-caller-identity
