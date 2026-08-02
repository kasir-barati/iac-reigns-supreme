# 03 — Bootstrap Terraform stack

The bootstrap stack lives in [`./bootstrap/`](../../../bootstrap/) on the `main` branch. It creates two things:

1. An **S3 bucket** (`iac-reigns-supreme-terraform-state-bucket-kasir-barati`) that every feature branch uses as its Terraform backend.
2. An **IAM role** (`github-actions-iac-reigns-supreme`) that GitHub Actions assumes via OIDC — no static AWS credentials leave AWS.

Bootstrap state itself is stored **locally** (`bootstrap/terraform.tfstate`). It has to be — you can't store state in a bucket that does not yet exist (although I believe we could also create the bucket manually and store it there). The `.gitignore` at the repo root already excludes it.

## Files

```
bootstrap/
├── versions.tf              # Terraform + provider versions
├── variables.tf             # Region, GitHub owner/repo, bucket name
├── s3_state.tf              # Shared Terraform-state bucket
├── iam_github_oidc.tf       # OIDC provider + IAM role for GitHub Actions
└── outputs.tf               # Bucket name, role ARN, region, account id
```

## First Run (Local)

```bash
export AWS_PROFILE=iac-reigns-supreme
aws sso login --profile iac-reigns-supreme

cd bootstrap
terraform init
terraform apply
```

Copy the `github_actions_role_arn` output into the `AWS_ROLE_ARN` GitHub Actions secret (see [AWS setup](./02-aws-setup.md)).

## What Terraform creates

### The state bucket

- All public access to the S3 bucket is blocked which is fine and the is what we want (it is not a static ReactJS app deployed on AWS S3 😆).
- I use `aws_caller_identity` data source, so Terraform queries the AWS Security Token Service (STS) to get three key pieces of information about the current authenticated identity:

  | Attribute  | Description                             | Example                                 |
  | ---------- | --------------------------------------- | --------------------------------------- |
  | account_id | The 12-digit AWS account ID             | "123456789012"                          |
  | arn        | The ARN of the authenticated user/role  | "arn:aws:iam::123456789012:user/devops" |
  | user_id    | The unique ID of the caller             | "AIDA1234567890ABCDEF"                  |

  We are using it here for audit trailing, the account ID is logged as an output.

#### Why Versioning?

- Someone runs `terraform destroy` by mistake 😱.
  - `force_destroy = false` — you cannot accidentally `terraform destroy`.
- You wanna rollback: Find the last good state version, download it, run: `terraform state push restored-state.json`
- Auditing: you can see what was changed when.
- If `terraform apply` fails in the middle of doing its job we can go back to latest working state (same procedure as rollback).

#### Why Encryption?

- State files contain sensitive information that could compromise our entire infrastructure if exposed.
  - They are written in plain JSON files 😁.
  - They can and will contain information such as:
    - Database credentials.
    - API keys and tokens.
    - IP addresses and network configurations.
    - Business logic (database names, bucket names, resource identifiers).
- **For production [Server-Side Encryption](https://docs.aws.amazon.com/AmazonS3/latest/userguide/serv-side-encryption.html) opt for `SSE-KMS` with rotation**. But just to give you an overview over what is possible:
  - AES256: AWS manages the keys.
  - [SSE-KMS](https://docs.aws.amazon.com/kms/latest/developerguide/overview.html): AWS Key Management Service which enables you to manage the keys.
  - SSE-C: Customer-provided keys.

  Encryption in transit vs. at rest:

  | Type       | Protection               | Implemented            |
  | ---------- | ------------------------ | ---------------------- |
  | At Rest    | Protects stored data     | ✓ SSE in S3            |
  | In Transit | Protects during transfer | ✓ HTTPS/TLS (AWS API)  |
  | In Use     | Protects in memory       | ✗ Not feasible         |

  Terraform will encrypt the state before uploading automatically [when `encrypt = true`](https://developer.hashicorp.com/terraform/language/backend/s3#encrypt).

### The OIDC Provider & Role

- OIDC provider trusts `token.actions.githubusercontent.com`.
- Role trust policy accepts any workflow in `kasir-barati/iac-reigns-supreme` (matched by the `sub` claim `repo:kasir-barati/iac-reigns-supreme:*`).
- Role has `AdministratorAccess` attached.

**Why AdministratorAccess?** This is a demo repo that will spin up EC2, ECR, IAM, SSM, S3, and SageMaker across seven branches. Enumerating a least-privilege policy that covers all of them is disproportionate work for the learning goal. Production infrastructure should scope this down per-workflow.

## State layout in the bucket

Every feature branch uses its own key so they cannot clobber each other:

```
s3://iac-reigns-supreme-terraform-state-bucket-kasir-barati/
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
