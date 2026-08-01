# 03 — Config from SSM Parameter Store

## Where config comes from

- **Local dev** → `.env` file next to `pyproject.toml`. `.env` is gitignored. Created by `make init`.
- **Production (EC2)** → SSM Parameter Store, path `/dockerized-rest-api-in-python/*`.

Terraform creates the parameters (see `terraform/ssm_parameters.tf`). The EC2 fetches them at container-start time.

## How the EC2 gets them

`user-data` writes a helper script `dockerized-rest-api-in-python-fetch-env.sh`:

```bash
aws ssm get-parameters-by-path \
  --path "/dockerized-rest-api-in-python" \
  --with-decryption \
  --region eu-central-1 \
  --query 'Parameters[].[Name,Value]' --output text |
  awk -F'\t' '{ n = $1; sub(/^.*\//, "", n); print n"="$2 }' > /etc/…/app.env
```

That script runs as `ExecStartPre` of the systemd unit. It writes lines like `APP_ENV=prod` and `LOG_LEVEL=info` into `/etc/dockerized-rest-api-in-python/app.env`. The unit then passes that file to `docker run --env-file …`.

Result: every restart picks up the current parameter values. Change a parameter in AWS, SSM the instance to restart the unit, done — no rebuild.

## Adding a new config value

1. Add a field to `Settings` in `src/config.py`.
2. Add a corresponding `aws_ssm_parameter` in `terraform/ssm_parameters.tf`.
3. `terraform apply`.
4. SSM restart the app to pick it up.

## Why not just `docker run -e KEY=VALUE`

That works, but it means the EC2's systemd unit has to know every value at boot time. Fetching from SSM means:

- Values live in one place (AWS console + Terraform state).
- Rotating a value only needs a restart, not a redeploy.
- The IAM policy on the instance profile is scoped to `parameter/dockerized-rest-api-in-python/*`, so the instance can only read *its* config.

## What about secrets

- Any parameter created with `type = "SecureString"` is KMS-encrypted at rest. Fetching decrypts (the IAM policy allows `ssm:GetParameter` which includes decryption when combined with the default KMS key).
- No secrets are needed for this demo (`APP_ENV`, `LOG_LEVEL` are not sensitive). If you were to add e.g. `DB_PASSWORD`, use `aws_ssm_parameter` with `type = "SecureString"` and `value` populated from `random_password` — never hardcoded.
