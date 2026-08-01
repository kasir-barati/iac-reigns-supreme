# dockerized-reactjs

Vite + React with **server-side rendering** delivered from a Docker container running on plain EC2. GitHub Actions uses semantic-release to bump `package.json`, build the image, tag it with the new version, push both `:VERSION` and `:latest` to ECR, and tell the EC2 to pull and restart via SSM.

## Layout

```
app/
├── package.json          # source of truth for the release version
├── .releaserc.json       # semantic-release config (releases from this branch)
├── Dockerfile            # multi-stage build; CMD is `node server.js`
├── .dockerignore
├── vite.config.ts
├── index.html            # SSR template with <!--ssr-outlet--> and <!--initial-data-->
├── server.js             # Express: vite middleware in dev, prebuilt bundle in prod
└── src/
    ├── App.tsx           # <Routes> — Landing + Employee
    ├── entry-server.tsx  # StaticRouter renderer
    ├── entry-client.tsx  # BrowserRouter hydrate
    ├── types.ts
    └── pages/
        ├── Landing.tsx
        └── Employee.tsx

terraform/
├── versions.tf
├── backend.tf
├── variables.tf
├── data.tf
├── ecr.tf                # repo + lifecycle policy (keeps last 5 tags)
├── iam_ec2.tf            # instance role: SSM + ECR read-only
├── security_group.tf     # HTTP only
├── ec2.tf                # AL2023, docker, systemd unit, ECR credential helper
└── outputs.tf

.github/
├── docs/
└── workflows/release.yml  # semantic-release → build → push → SSM restart
scripts/destroy.sh
```

## Docs

- [01 — Overview](.github/docs/01-overview.md)
- [02 — Usage](.github/docs/02-usage.md)
- [03 — Release pipeline](.github/docs/03-release-pipeline.md)
- [Resources](.github/docs/resources.md)
