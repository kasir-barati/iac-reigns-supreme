# 02 — Usage

## Prerequisites

- Bootstrap on `main` applied.
- `AWS_ROLE_ARN` GitHub secret set.
- Local: `AWS_PROFILE=iac-reigns-supreme` logged in via SSO.
- `uv` installed locally (`curl -LsSf https://astral.sh/uv/install.sh | sh`).

## Provision the infra

```bash
cd terraform
terraform init
terraform apply
terraform output swagger_url
```

The systemd unit is enabled but not started (no image in ECR yet).

## Local development

```bash
cd app
make init       # creates .env, uv sync
make dev        # uvicorn --reload
```

Open http://localhost:8000/docs.

## Local docker-compose test

```bash
cd app
docker compose up --build
curl -s http://localhost:8000/health
```

## Release

Push a Conventional Commit to `dockerized-rest-api-in-python`:

```bash
git commit -m "feat: initial release"
git push origin dockerized-rest-api-in-python
```

## Open the API

```bash
cd terraform
terraform output swagger_url    # http://<ip>/docs
```

## Destroy

```bash
./scripts/destroy.sh
```
