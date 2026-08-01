# 01 — Overview

Same infra pattern as `dockerized-reactjs`:

- ECR repo (`force_delete = true`, lifecycle policy keeps last 5 images).
- Single `t3.micro` EC2 running Amazon Linux 2023.
- User-data installs Docker + `amazon-ecr-credential-helper` and drops in a systemd unit that runs the container on port 80.
- IAM instance profile has `AmazonSSMManagedInstanceCore` (Session Manager + RunCommand) and `AmazonEC2ContainerRegistryReadOnly` (pull from ECR).
- Security group: TCP/80 inbound from `0.0.0.0/0`, no SSH.

## The application

- `AppModule` wires GraphQL via `@nestjs/apollo` and enables the built-in Apollo landing page (a modern replacement for the deprecated Playground).
- Schema is generated from decorators — code-first. `autoSchemaFile: "schema.gql"` writes the SDL at boot.
- `AppService` reads `package.json` at runtime via `fs.readFileSync`. The Dockerfile copies `package.json` into both build and runtime stages, so `process.cwd()/package.json` resolves inside the container.
- Users live in a `Map<string, User>` — process-local, gone on restart. Fine for a demo.
- `NotFoundException` on missing user IDs is mapped to a GraphQL error with `extensions.code = 'NOT_FOUND'` by NestJS by default; the HTTP status is 200 (GraphQL convention).

## Release pipeline

Same as `dockerized-reactjs`. See [Release pipeline in dockerized-reactjs docs](../../dockerized-reactjs/.github/docs/03-release-pipeline.md) — the mechanics are identical:

1. `semantic-release` bumps `package.json` on the branch.
2. Docker image tagged `:VERSION` + `:latest`, pushed to ECR.
3. `aws ssm send-command` restarts the systemd unit; `ExecStartPre` re-pulls `:latest`.
