# 02 — Usage

## Prerequisites

- Bootstrap on `main` is applied.
- `AWS_ROLE_ARN` GitHub secret is set.
- Local: `AWS_PROFILE=iac-reigns-supreme` logged in via SSO.
- Node 20, Terraform ≥ 1.10, Docker locally if you want to test the image.

## Provision the infrastructure

```bash
cd terraform
terraform init
terraform apply
```

Outputs:

- `ecr_repository_url` — where the image lives.
- `instance_id`
- `public_ip` and `url`.

The instance's systemd unit is enabled but the container is not started yet, because on first `apply` there is no image in ECR. Push a commit to trigger the release workflow, or manually run `workflow_dispatch` on `release.yml`.

## Local development

```bash
cd app
npm install --include=optional
npm run dev
```

Open `http://localhost:3000`. Vite provides HMR for the client side; the SSR entry is re-loaded on every request via `vite.ssrLoadModule`.

## Local Docker test

```bash
cd app
docker build --platform linux/amd64 -t dockerized-reactjs:local .
docker run --rm -p 3000:3000 dockerized-reactjs:local
```

Then `curl -s http://localhost:3000/employee/1 | head -c 400` — the response HTML should already contain the employee's name.

## Release

Push a Conventional Commit to the `dockerized-reactjs` branch:

```bash
git commit -m "feat: initial release"
git push origin dockerized-reactjs
```

The workflow will run semantic-release → build → push → SSM restart. Watch it in the Actions tab.

## Open the app

```bash
cd terraform
terraform output url
```

Landing shows a link to Employee #1. Click it — the URL changes to `/employee/1`. Refresh the page — because it's SSR, the browser gets an already-rendered page.

## Destroy

```bash
./scripts/destroy.sh
```
