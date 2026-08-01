# iac-reigns-supreme

A learning repo that walks through provisioning AWS infrastructure with Terraform, from a plain "hello world" EC2 all the way to a SageMaker-backed LLM app. Every step lives on its own feature branch that starts from commit `c4822d61065c69dbb3bf5e0dfe5177d4d66dfb20`.

## Branches

| Branch                          | What it demonstrates                                                    |
| ------------------------------- | ----------------------------------------------------------------------- |
| `main`                          | Bootstrap: shared Terraform state bucket + GitHub OIDC IAM role         |
| `hello-world`                   | Plain EC2 running Nginx serving a hello-world page                      |
| `reactjs`                       | React SPA hosted on S3 static website hosting                           |
| `dockerized-reactjs`            | Vite SSR React app in a Docker container on EC2, semantic-release + ECR |
| `dockerized-nestjs`             | NestJS GraphQL API in Docker on EC2, semantic-release + ECR             |
| `dockerized-nestjs-reactjs`     | Fullstack: two EC2s (backend + frontend), Elastic IP, ECR               |
| `dockerized-rest-api-in-python` | FastAPI in Docker on EC2, uv + Makefile, semantic-release + ECR         |
| `simple-llm-powered-app`        | SageMaker Llama-3.2-1B + PydanticAI GraphQL app                         |

## Read these first

1. [01 — Overview](.github/docs/01-overview.md)
2. [02 — AWS account setup](.github/docs/02-aws-setup.md)
3. [03 — Bootstrap Terraform stack](.github/docs/03-bootstrap.md)
4. [04 — Working with feature branches](.github/docs/04-feature-branches.md)
