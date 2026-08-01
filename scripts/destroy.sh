#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$(cd "${SCRIPT_DIR}/../terraform" && pwd)"

cd "${TF_DIR}"

# ECR repo has force_delete = true so terraform destroy handles it.
terraform destroy -auto-approve
