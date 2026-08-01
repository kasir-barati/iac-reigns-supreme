# 03 — Bootstrap Terraform stack

The bootstrap stack lives in [`../../bootstrap/`](../../bootstrap/) on the `main` branch. It creates two things:

1. An **S3 bucket** (`iac0reigns0supreme-terraform-state-bucket-kasir-barati`) that every feature branch uses as its Terraform backend.
2. An **IAM role** (`github-actions-iac-reigns-supreme`) that GitHub Actions assumes via OIDC — no static AWS credentials leave AWS.

Bootstrap state itself is stored **locally** (`bootstrap/terraform.tfstate`). It has to be — you can't store state in a bucket that does not yet exist. The `.gitignore` at the repo root already excludes it.

## Files

```
bootstrap/
├── versions.tf              # Terraform + provider versions
├── variables.tf             # Region, GitHub owner/repo, bucket name
├── s3_state.tf              # Shared Terraform-state bucket
├── iam_github_oidc.tf       # OIDC provider + IAM role for GitHub Actions
└── outputs.tf               # Bucket name, role ARN, region, account id
```

## First run (local)

```bash
export AWS_PROFILE=iac-reigns-supreme
aws sso login --profile iac-reigns-supreme

cd bootstrap
terraform init
terraform apply
```

Copy the `github_actions_role_arn` output into the `AWS_ROLE_ARN` GitHub Actions secret (see [02 — AWS setup](02-aws-setup.md)).

## What Terraform creates

### The state bucket

- Versioned (so accidental state deletions are recoverable).
- SSE-S3 encrypted at rest.
- All public access blocked.
- `force_destroy = false` — you cannot accidentally `terraform destroy` your way into losing every branch's state.

### The OIDC provider and role

- OIDC provider trusts `token.actions.githubusercontent.com`.
- Role trust policy accepts any workflow in `kasir-barati/iac-reigns-supreme` (matched by the `sub` claim `repo:kasir-barati/iac-reigns-supreme:*`).
- Role has `AdministratorAccess` attached.

**Why AdministratorAccess?** This is a demo repo that will spin up EC2, ECR, IAM, SSM, S3, and SageMaker across seven branches. Enumerating a least-privilege policy that covers all of them is disproportionate work for the learning goal. Production infrastructure should scope this down per-workflow.

## State layout in the bucket

Every feature branch uses its own key so they cannot clobber each other:

```
s3://iac0reigns0supreme-terraform-state-bucket-kasir-barati/
├── hello-world/terraform.tfstate
├── reactjs/terraform.tfstate
├── dockerized-reactjs/terraform.tfstate
├── dockerized-nestjs/terraform.tfstate
├── dockerized-nestjs-reactjs/terraform.tfstate
├── dockerized-rest-api-in-python/terraform.tfstate
└── simple-llm-powered-app/terraform.tfstate
```

Each branch declares this itself with a `backend "s3"` block.

## Destroy

Only run this if you have already destroyed every feature branch's stack.

```bash
./scripts/destroy.sh
```

The script empties the versioned state bucket (all versions and delete markers) and then runs `terraform destroy -auto-approve`.

## Cost

| Resource                         | Type       | Estimated hourly cost (EUR) |
| -------------------------------- | ---------- | --------------------------- |
| Terraform state S3 bucket        | S3         | ≈ €0.00003 (few KB stored)  |
| GitHub OIDC provider             | IAM        | Free                        |
| IAM role                         | IAM        | Free                        |

Practically zero. Free tier covers 5 GB of S3.
