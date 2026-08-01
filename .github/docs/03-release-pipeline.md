# 03 — Release pipeline

## Semantic-release

`.releaserc.json` lives in `app/` and:

- Only runs on the `dockerized-reactjs` branch (feature branches never merge to `main`, so this is where releases happen).
- Uses Conventional Commits for version calculation (`feat:` → minor, `fix:` → patch, `feat!:` or `BREAKING CHANGE:` → major).
- `@semantic-release/npm` bumps `package.json` but **does not** publish to npm (`npmPublish: false`).
- `@semantic-release/git` commits the version bump back to the branch.
- `@semantic-release/exec` writes `NEXT_VERSION=x.y.z` into `$GITHUB_ENV` so downstream steps can tag the Docker image.
- `@semantic-release/github` creates a GitHub Release with the changelog.

The version in `package.json` is the single source of truth. The Docker image tag matches it exactly.

## GitHub Actions permissions

The `release` job in `.github/workflows/release.yml` needs:

- `id-token: write` — for OIDC → AWS.
- `contents: write` — for semantic-release to push the version bump commit.
- `issues: write`, `pull-requests: write` — semantic-release uses these for release notes.

Uses the default `GITHUB_TOKEN` — no PAT needed.

## Ordering

```
push commit
   │
   ▼
┌────────────────────────────────────────────┐
│  release job                               │
│   1. checkout with full history            │
│   2. install semantic-release              │
│   3. assume AWS_ROLE_ARN via OIDC          │
│   4. ecr-login                             │
│   5. semantic-release (bumps + commits)    │
│   6. docker build --platform linux/amd64   │
│   7. docker push :VERSION and :latest      │
└────────────────────────────────────────────┘
   │  (if new_release_published)
   ▼
┌────────────────────────────────────────────┐
│  deploy job                                │
│   1. find EC2 by tag Name=…-app            │
│   2. aws ssm send-command:                 │
│      systemctl restart dockerized-reactjs  │
│   3. ssm wait command-executed             │
└────────────────────────────────────────────┘
```

The systemd unit's `ExecStartPre` calls `docker pull …:latest`, so restarting the service is enough to roll the container.

## Terraform is not re-run per release

Terraform provisions the ECR repo, EC2, IAM, and SG **once**. Each release only touches ECR (pushing an image) and EC2 (restarting the container). Nothing changes in Terraform state, so `terraform apply` is not needed.

If you change infrastructure (e.g. add memory to EC2), run `terraform apply` locally.
