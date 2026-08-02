# IaC Reigns Supreme

> [!IMPORTANT]
>
> I asked Opus 4.7 to write the code for me and I am modifying and validating it. So bare with me and if you like to know what prompted it you can find it [here](./docs/prompt.md)

A learning repo that walks through provisioning infrastructure with Terraform, from a plain "hello world" EC2 all the way to a SageMaker-backed LLM app.

## Branches

| Branch                          | What it demonstrates                                                    |
| ------------------------------- | ----------------------------------------------------------------------- |
| `main`                          | Bootstrap: shared Terraform state bucket + GitHub OIDC IAM role         |
| `hello-world`                   | Plain EC2 running Nginx serving a hello-world page                      |
| `reactjs`                       | ReactJS SPA hosted on S3 static website hosting                         |
| `dockerized-reactjs`            | Vite SSR React app in a Docker container on EC2, semantic-release + ECR |
| `dockerized-nestjs`             | NestJS GraphQL API in Docker on EC2, semantic-release + ECR             |
| `dockerized-nestjs-reactjs`     | Fullstack: two EC2s (backend + frontend), Elastic IP, ECR               |
| `dockerized-rest-api-in-python` | FastAPI in Docker on EC2, uv + Makefile, semantic-release + ECR         |
| `simple-llm-powered-app`        | SageMaker Llama-3.2-1B + PydanticAI GraphQL app                         |

## AWS + Terraform

1. [Overview](./docs/AWS/01-overview.md)
2. [AWS account setup](./docs/AWS/02-aws-setup.md)
3. [Bootstrap Terraform stack](./docs/AWS/03-bootstrap.md)
4. [Working with feature branches](./docs/AWS/04-feature-branches.md)
