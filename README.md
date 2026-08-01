# dockerized-nestjs

A minimal NestJS **code-first GraphQL** API running in Docker on plain EC2.

## GraphQL surface

```graphql
type Healthcheck {
  version: String!
  ready:   Boolean!
}

type User {
  id:    ID!
  name:  String!
  email: String!
}

input CreateUserInput {
  name:  String!
  email: String!
}

type Query {
  healthcheck:      Healthcheck!
  user(id: ID!):    User!
}

type Mutation {
  createUser(input: CreateUserInput!): User!
}
```

- `healthcheck` returns the version from `package.json` and `ready: true`.
- `user(id)` reads the in-memory map (throws `404 Not Found` if missing).
- `createUser` generates a UUID and stores the user.

## Layout

```
app/
├── package.json           # version = source of truth
├── .releaserc.json        # branch = dockerized-nestjs
├── tsconfig.json
├── nest-cli.json
├── Dockerfile
├── .dockerignore
└── src/
    ├── main.ts            # bootstrap
    ├── app.module.ts      # ApolloDriver + landing page
    ├── app.resolver.ts
    ├── app.service.ts
    └── app.types.ts

terraform/                 # ECR + EC2 + IAM + SG (same pattern as dockerized-reactjs)
├── versions.tf backend.tf variables.tf data.tf
├── ecr.tf iam_ec2.tf security_group.tf ec2.tf
└── outputs.tf

.github/
├── docs/
└── workflows/release.yml
scripts/destroy.sh
```

## Docs

- [01 — Overview](.github/docs/01-overview.md)
- [02 — Usage](.github/docs/02-usage.md)
- [Resources](.github/docs/resources.md)
