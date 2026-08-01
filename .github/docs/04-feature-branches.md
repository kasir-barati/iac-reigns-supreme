# 04 — Working with feature branches

## Layout

Every feature branch starts from the same commit — `c4822d61065c69dbb3bf5e0dfe5177d4d66dfb20` — and replaces the Terraform root entirely. When you check out a feature branch you will see:

```
<repo root>/
├── .github/
│   ├── workflows/           # CI for this branch only
│   └── docs/                # Docs for this branch only
├── scripts/
│   └── destroy.sh
├── terraform/               # The branch's Terraform root
│   ├── versions.tf
│   ├── backend.tf           # Points at s3://.../<branch-name>/terraform.tfstate
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
└── app/                     # Application source (if any)
```

There is exactly one Terraform root per branch. `main` is the exception — it only has `bootstrap/`.

## Terraform workflow

```bash
export AWS_PROFILE=iac-reigns-supreme
aws sso login --profile iac-reigns-supreme

cd terraform
terraform init      # first time only, or after changing providers
terraform apply     # review the plan, type "yes"
```

State locking uses S3 native lock files (Terraform ≥ 1.10). No DynamoDB table is required.

## CI workflow

Each branch has one or two GitHub Actions workflows:

- **`terraform.yml`** — provisions infra. Triggered manually via `workflow_dispatch` in most branches so you decide when to spin things up and down.
- **`release.yml`** — runs semantic-release. Triggered on push to that branch. It builds the Docker image, pushes to ECR, and SSMs the EC2 to pull `:latest`.

Feature branches self-trigger — a push to `dockerized-nestjs` triggers `release.yml` on that branch. Branches never merge into main.

## Cleaning up

Each branch has `scripts/destroy.sh` that:

1. Empties any S3 buckets that Terraform manages (versions + delete markers).
2. Runs `terraform destroy -auto-approve`. ECR repos are declared with `force_delete = true` so they drop even if images still exist.

Run it whenever you're done experimenting. See each branch's `.github/docs/resources.md` for the exact cost you'll save.

## Version pinning

- Terraform ≥ 1.10
- AWS provider `~> 5.70`
- Node.js 20 LTS + pnpm 9
- Python 3.12 + uv
- Docker builds target `linux/amd64` (matches EC2 x86_64)
- Amazon Linux 2023 for every EC2

These are set explicitly in each branch's Terraform + workflows.
