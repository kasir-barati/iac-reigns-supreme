# 01 — Overview

## Backend

- NestJS with `@nestjs/platform-express` + `@nestjs/swagger`.
- `GET /users` returns 10 hardcoded users.
- `GET /users/:id` returns the matching user or a placeholder with the requested ID.
- Swagger UI at `/api/docs`. Enables CORS (`origin: true`) so the frontend can call it cross-origin.

## Frontend

- Vite + React 18 + React Router 6.
- Two routes:
  - `/` — table of users. Rows are clickable.
  - `/users/:id` — details for a single user.
- `VITE_API_URL` is baked into the JS bundle at build time via `--build-arg`.
- Runtime = `vite preview`. Zero-dep static server included with Vite. Good enough for a demo.

## Why the Elastic IP

The frontend build embeds the backend URL in the compiled JS. If the backend's IP changed on every EC2 stop/start, the frontend would need a rebuild every time. The EIP costs nothing while attached to a running instance; it's the cheapest way to have a stable address.

If the *frontend* IP changes, that's fine — users just get a new URL, nothing breaks internally.

## Two workflows, one branch

- `release-backend.yml` — triggered when files in `backend/` change (via `paths:` filter). Uses `.releaserc.json` in `backend/` with `tagFormat: backend-vX.Y.Z` so its tags don't collide with frontend releases.
- `release-frontend.yml` — mirror image. Reads the backend EIP (`aws ec2 describe-addresses --filters ...`) before building, injects it as `VITE_API_URL`.

Both workflows do the same SSM-restart trick as the other Dockerized branches.

## First-run ordering

1. `terraform apply` — creates ECR + IAM + SG + both EC2s + EIP.
2. Push a `feat:` commit that touches `backend/` → backend release runs.
3. Push a `feat:` commit that touches `frontend/` → frontend release runs and picks up the backend EIP.

If you push both in the same PR, both workflows run in parallel; the frontend workflow blocks on the backend EIP being present, which is created during `terraform apply` — so the ordering is really "TF apply first, then app releases in any order."
