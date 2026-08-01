# 02 — Usage

## Prerequisites

- Bootstrap on `main` applied.
- `AWS_ROLE_ARN` GitHub secret set.
- Local: `AWS_PROFILE=iac-reigns-supreme` logged in via SSO.
- Node 20, Terraform ≥ 1.10.

## Provision the infra

```bash
cd terraform
terraform init
terraform apply
terraform output graphql_url
```

The GraphQL endpoint won't respond until the first release completes — the systemd unit is enabled but not started (no image in ECR yet).

## Local development

```bash
cd app
npm install
npm run start:dev
```

Then open `http://localhost:3000/graphql` — you'll get Apollo's embedded landing page. Try:

```graphql
query {
  healthcheck { version ready }
}

mutation {
  createUser(input: { name: "Ada", email: "ada@example.com" }) {
    id name email
  }
}

query {
  user(id: "<uuid from previous mutation>") { id name email }
}
```

## Local Docker test

```bash
cd app
docker build --platform linux/amd64 -t dockerized-nestjs:local .
docker run --rm -p 3000:3000 dockerized-nestjs:local
curl -s http://localhost:3000/graphql \
  -H 'content-type: application/json' \
  -d '{"query":"{ healthcheck { version ready } }"}'
```

## Release

Push a Conventional Commit to `dockerized-nestjs`:

```bash
git commit -m "feat: initial release"
git push origin dockerized-nestjs
```

## Open the API

`terraform output graphql_url` → open in a browser. The Apollo landing page lets you fire the queries and mutation above.

## Destroy

```bash
./scripts/destroy.sh
```
