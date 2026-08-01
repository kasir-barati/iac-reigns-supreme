# dockerized-rest-api-in-python

FastAPI + `uv` + a small `Makefile`. Same deployment pattern as the Node.js branches: ECR + EC2 + SSM. Config comes from SSM Parameter Store (via `pydantic-settings`) in production, from `.env` locally.

## Layout

```
app/
├── pyproject.toml          # source of truth for the version (semantic-release bumps this)
├── uv.lock
├── .releaserc.json         # branch = dockerized-rest-api-in-python
├── Makefile                # init / dev / start
├── Dockerfile              # CMD ["make", "start"]
├── compose.yml
├── .dockerignore
├── .env.example
└── src/
    ├── __init__.py
    ├── config.py           # pydantic-settings, reads env vars + .env
    └── main.py             # FastAPI app: /health, /items, /items/{id}, /docs

terraform/
├── versions.tf backend.tf variables.tf data.tf
├── ecr.tf iam_ec2.tf security_group.tf
├── ssm_parameters.tf       # /dockerized-rest-api-in-python/{APP_ENV,LOG_LEVEL}
├── ec2.tf                  # user-data: fetch-env.sh + systemd unit
└── outputs.tf

.github/
├── docs/
└── workflows/release.yml
scripts/destroy.sh
```

## Docs

- [01 — Overview](.github/docs/01-overview.md)
- [02 — Usage](.github/docs/02-usage.md)
- [03 — Config from SSM](.github/docs/03-config-from-ssm.md)
- [Resources](.github/docs/resources.md)
