# 02 — Usage

## Prerequisites

- Bootstrap on `main` has been applied.
- `AWS_ROLE_ARN` GitHub Actions secret is set.
- Local: `AWS_PROFILE=iac-reigns-supreme` logged in via SSO.
- Node.js 20 and Terraform ≥ 1.10 locally.

## Provision the bucket

```bash
cd terraform
terraform init
terraform apply
terraform output website_endpoint
```

## Build and deploy locally (optional — CI does this too)

```bash
cd app
npm install --include=optional
npm run build

BUCKET="$(cd ../terraform && terraform output -raw bucket_name)"
aws s3 sync dist "s3://${BUCKET}" --delete
```

## Deploy via GitHub Actions

Push to the `reactjs` branch. `.github/workflows/deploy.yml` will:

1. Assume the OIDC role.
2. Install deps and build with Vite.
3. Read the bucket name from Terraform state.
4. `aws s3 sync app/dist s3://<bucket> --delete`.

## Try it

Open the website endpoint from `terraform output`. Click the "About" link — the URL changes to `/about` and React re-renders. Refresh the page: S3 returns `index.html` (from the `error_document` rule), and React Router picks up `/about` again.

## Destroy

```bash
./scripts/destroy.sh
```

Empties the bucket first (versioning is off so there are no versions to purge), then `terraform destroy`.
