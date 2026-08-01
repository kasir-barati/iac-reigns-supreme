#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$(cd "${SCRIPT_DIR}/../terraform" && pwd)"

cd "${TF_DIR}"

BUCKET="$(terraform output -raw bucket_name 2>/dev/null || true)"
if [[ -n "${BUCKET}" ]]; then
  echo ">>> Emptying s3://${BUCKET}"
  aws s3 rm "s3://${BUCKET}" --recursive || true
fi

terraform destroy -auto-approve
