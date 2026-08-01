# reactjs

Hosts a Vite + React 18 SPA on S3 Static Website Hosting. Two routes (`/` and `/about`) prove that client-side navigation works.

## Layout

```
app/                      # Vite + React source
├── package.json
├── tsconfig.json
├── vite.config.ts
├── index.html
└── src/
    ├── main.tsx          # BrowserRouter + <Routes>
    └── pages/
        ├── Landing.tsx   # "/"
        └── About.tsx     # "/about"

terraform/                # single Terraform root
├── versions.tf
├── backend.tf            # state key = reactjs/terraform.tfstate
├── variables.tf
├── s3_site.tf            # bucket + website config + public-read policy
└── outputs.tf

.github/
├── docs/
└── workflows/deploy.yml  # builds and syncs to S3 on push
scripts/destroy.sh
```

## Docs

- [01 — Overview](.github/docs/01-overview.md)
- [02 — Usage](.github/docs/02-usage.md)
- [Resources](.github/docs/resources.md)
