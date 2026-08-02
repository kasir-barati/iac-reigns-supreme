# Overview

Every step lives on its own feature branch which you will need to test independently. For AWS you'll need to first [bootstrap](../../bootstrap/) your AWS infra and then provision the rest which will be handled as part of the CI/CD pipeline (here it would be GitHub Actions).

## Ground rules

- **Region:** `eu-central-1` everywhere.
  > 💡 Note
  >
  > You can change this in the [`variables.tf`](../../../bootstrap/variables.tf) and if you did that then you need to do the rest of changes in the same region.
- **State:** every feature branch stores its [Terraform state](https://developer.hashicorp.com/terraform/language/state) in S3 bucket created by the bootstrap stack. State locking uses Terraform's native S3 lock files (Terraform ≥ 1.10).
- **Auth:** [GitHub Actions authenticates to AWS via OIDC](https://awsfundamentals.com/blog/github-actions-to-aws) — no long-lived access keys. Local runs use AWS IAM Identity Center (SSO) — never the root user.
- **Cost:** every branch prefers Free-Tier services (`t3.micro`, `S3`, `ECR`, `IAM`). Anything that costs money is called out in that branch's `.github/docs/AWS/resources.md`.
- **Trunk-based:** branches are never merged into each other or into main. They exist purely so each pattern lives in isolation. `main` only ever contains the bootstrap stack. In short if you want to test/use them please create a new repo, copypaste the branch and push it to main. Also keep in mind you would still need to bootstrap either manually or use the [bootstrap](../../../bootstrap/).
- **Single Terraform root per branch:** every feature branch replaces the Terraform root entirely — you'll never see two Terraform roots in the same working tree. This is intentional, you have to separate your bootstrap Terraform from your app's Terraform.
- **Docker on EC2, no [ECS](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/Welcome.html)/[EKS](https://docs.aws.amazon.com/eks/latest/userguide/what-is-eks.html):** every containerised app runs on plain EC2. GitHub Actions uses SSM to pull the new image and restart the container.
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

- If you have not set up AWS on your machine yet: [AWS account setup](02-aws-setup.md).
- If your account is ready and you want to run the bootstrap: [Bootstrap Terraform stack](03-bootstrap.md).
- Then explore the feature branches — each has its own `.github/docs/`.
