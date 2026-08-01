# dockerized-nestjs-reactjs

Fullstack demo:

- `backend/` — NestJS REST API with `GET /users` and `GET /users/{id}`. Swagger UI at `/api/docs`.
- `frontend/` — Vite + React app that lists users in a table and navigates to a details page.
- Two EC2 instances, one per app. Backend has an Elastic IP so its address is stable — the frontend's `VITE_API_URL` is baked into the JS bundle at build time.

## Layout

```
backend/
├── package.json .releaserc.json Dockerfile
├── tsconfig.json nest-cli.json
└── src/
    ├── main.ts app.module.ts
    ├── user.dto.ts
    ├── users.service.ts
    └── users.controller.ts

frontend/
├── package.json .releaserc.json Dockerfile
├── tsconfig.json vite.config.ts index.html
└── src/
    ├── main.tsx api.ts
    └── pages/{UsersList,UserDetail}.tsx

terraform/                                 # single Terraform root
├── versions.tf backend.tf variables.tf data.tf
├── ecr.tf iam_ec2.tf security_group.tf
├── ec2.tf                                 # 2 instances + EIP for backend
└── outputs.tf

.github/
├── docs/
└── workflows/
    ├── release-backend.yml                # triggers on backend/** changes
    └── release-frontend.yml               # triggers on frontend/** changes
scripts/destroy.sh
```

## Docs

- [01 — Overview](.github/docs/01-overview.md)
- [02 — Usage](.github/docs/02-usage.md)
- [Resources](.github/docs/resources.md)
