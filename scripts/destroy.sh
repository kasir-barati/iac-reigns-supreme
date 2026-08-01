#!/usr/bin/env bash
# Destroy the bootstrap stack.
# WARNING: this deletes the shared Terraform state bucket. Every feature
# branch's terraform state is stored inside it — destroy those first!
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BOOTSTRAP_DIR="$(cd "${SCRIPT_DIR}/../bootstrap" && pwd)"

cd "${BOOTSTRAP_DIR}"

BUCKET_NAME="$(terraform output -raw state_bucket_name 2>/dev/null || true)"

if [[ -n "${BUCKET_NAME}" ]]; then
  echo ">>> Emptying state bucket ${BUCKET_NAME} (all versions + delete markers)"
  aws s3api list-object-versions --bucket "${BUCKET_NAME}" \
    --output json --query '{Objects: Versions[].{Key:Key,VersionId:VersionId}}' \
    | jq '. + {Quiet: true}' \
    > /tmp/state-bucket-versions.json || echo '{"Objects":[],"Quiet":true}' > /tmp/state-bucket-versions.json

  if [[ "$(jq '.Objects | length' /tmp/state-bucket-versions.json)" -gt 0 ]]; then
    aws s3api delete-objects --bucket "${BUCKET_NAME}" --delete file:///tmp/state-bucket-versions.json
  fi

  aws s3api list-object-versions --bucket "${BUCKET_NAME}" \
    --output json --query '{Objects: DeleteMarkers[].{Key:Key,VersionId:VersionId}}' \
    | jq '. + {Quiet: true}' \
    > /tmp/state-bucket-markers.json || echo '{"Objects":[],"Quiet":true}' > /tmp/state-bucket-markers.json

  if [[ "$(jq '.Objects | length' /tmp/state-bucket-markers.json)" -gt 0 ]]; then
    aws s3api delete-objects --bucket "${BUCKET_NAME}" --delete file:///tmp/state-bucket-markers.json
  fi
fi

echo ">>> Running terraform destroy"
terraform destroy -auto-approve
