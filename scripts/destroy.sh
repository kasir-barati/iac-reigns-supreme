#!/usr/bin/env bash
# Destroys everything this branch created — SageMaker endpoint included.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$(cd "${SCRIPT_DIR}/../terraform" && pwd)"

cd "${TF_DIR}"

# HF_TOKEN is set via TF_VAR_hf_token for apply; not required for destroy,
# but Terraform still needs the variable to be present so it can render
# the plan. Fall back to empty.
export TF_VAR_hf_token="${TF_VAR_hf_token:-}"

terraform destroy -auto-approve
