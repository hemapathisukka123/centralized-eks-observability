#!/usr/bin/env bash
# PURPOSE: Initialize and validate Terraform, format all Terraform modules, and create a reviewable plan.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
terraform fmt -check -recursive "$ROOT/terraform"
cd "$ROOT/terraform/environments/dev"
terraform init
terraform validate
terraform plan -out=tfplan
echo "Review the plan above. Apply only after approval with: terraform apply tfplan"
