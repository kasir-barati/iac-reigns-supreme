# 01 — Overview

This repository is a hands-on tour of AWS + Terraform. It is structured as one bootstrap stack on `main` plus a set of feature branches, each demonstrating one deployment pattern.

## Ground rules

- **Region:** `eu-central-1` everywhere.
- **State:** every feature branch stores its Terraform state in a shared S3 bucket created by the bootstrap stack. State locking uses Terraform's native S3 lock files (Terraform ≥ 1.10).
- **Auth:** GitHub Actions authenticates to AWS via OIDC — no long-lived access keys. Local runs use AWS IAM Identity Center (SSO) — never the root user.
- **Cost:** every branch prefers Free-Tier services (`t3.micro`, `S3`, `ECR`, `IAM`). Anything that costs money is called out in that branch's `.github/docs/resources.md`.
- **Trunk-based:** branches are never merged into each other or into main. They exist purely so each pattern lives in isolation. `main` only ever contains the bootstrap stack.
- **Single Terraform root per branch:** every feature branch replaces the Terraform root entirely — you'll never see two Terraform roots in the same working tree.
- **Docker on EC2, no ECS/EKS:** every containerised app runs on plain EC2. GitHub Actions uses SSM to pull the new image and restart the container.
- **No SSH:** security groups only open HTTP. Administrative access happens via SSM Session Manager.

## High-level flow

```
                     ┌────────────────────────────────────────────┐
                     │              GitHub repository             │
                     │  kasir-barati/iac-reigns-supreme           │
                     └────────────────────────────────────────────┘
                                        │
                             OIDC token │
                                        ▼
                     ┌────────────────────────────────────────────┐
                     │   IAM role: github-actions-iac-reigns-*    │
                     │        (created by the bootstrap)          │
                     └────────────────────────────────────────────┘
                                        │
                          Terraform ────┼──── SSM send-command
                                        │
                                        ▼
                     ┌────────────────────────────────────────────┐
                     │           AWS account (eu-central-1)       │
                     │  S3 · EC2 · ECR · IAM · SSM · SageMaker    │
                     └────────────────────────────────────────────┘
```

## What to read next

- If you have not set up AWS on your machine yet: [02 — AWS account setup](02-aws-setup.md).
- If your account is ready and you want to run the bootstrap: [03 — Bootstrap Terraform stack](03-bootstrap.md).
- Then explore the feature branches — each has its own `.github/docs/`.
