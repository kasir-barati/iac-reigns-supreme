# 02 — Usage

## Prerequisites

- Bootstrap on `main` applied.
- `AWS_ROLE_ARN` GitHub secret set.
- Local: `AWS_PROFILE=iac-reigns-supreme` logged in via SSO.

## Provision the infra

```bash
cd terraform
terraform init
terraform apply
```

Outputs to note:

```
backend_url          = "http://18.185.xxx.xxx"          # stable (EIP)
backend_swagger_url  = "http://18.185.xxx.xxx/api/docs"
frontend_url         = "http://3.68.xxx.xxx"            # may change
```

Both instances start with their systemd units enabled but not running (no images in ECR yet).

## Push the backend

```bash
git add backend/
git commit -m "feat(backend): initial users API"
git push origin dockerized-nestjs-reactjs
```

Wait for the `release-backend` workflow to finish. Then open `terraform output backend_swagger_url` in a browser.

## Push the frontend

```bash
git add frontend/
git commit -m "feat(frontend): users table + detail page"
git push origin dockerized-nestjs-reactjs
```

Wait for `release-frontend`. Open `terraform output frontend_url`. The table loads from the backend and rows are clickable.

## Local development

```bash
# backend
cd backend
npm install
npm run start:dev
# → http://localhost:3000/api/docs

# frontend (separate shell)
cd frontend
npm install --include=optional
VITE_API_URL=http://localhost:3000 npm run dev
# → http://localhost:5173
```

## Destroy

```bash
./scripts/destroy.sh
```
