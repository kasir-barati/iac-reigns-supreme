# 01 — Overview

## The moving parts

- **`app/`** — a Vite + React application with **SSR**. Express is the runtime. On requests for `/employee/:id`, the server fetches `https://dummy.restapiexample.com/api/v1/employee/:id`, injects the payload into the HTML, renders the page via `renderToString(<StaticRouter>...)`, and streams it back. The client then hydrates with `hydrateRoot(<BrowserRouter>...)`. React Router works both on the server (static router) and the client (browser router).
- **Docker image** — multi-stage Node 20 alpine. Build stage runs `npm run build` which produces both `dist/client` (browser bundle + `index.html`) and `dist/server` (SSR entry). Runtime stage installs only production deps, copies `dist/`, `server.js` and `index.html`, and runs `node server.js` on port 3000.
- **ECR** — Terraform creates the repository with `force_delete = true` and a lifecycle policy that keeps only the 5 most recent tagged images and expires untagged images after 1 day.
- **EC2** — a single `t3.micro` running Amazon Linux 2023. `user_data` installs Docker + `amazon-ecr-credential-helper`, writes a systemd unit `dockerized-reactjs.service` that `docker run`s the container, and enables it. Port 80 on the host → port 3000 in the container.
- **Release** — GitHub Actions workflow on push to this branch:
  1. `semantic-release` calculates the next version from Conventional Commits, updates `package.json`, tags, and pushes back to this branch.
  2. Docker image is built, tagged `:VERSION` and `:latest`, pushed to ECR.
  3. Workflow finds the EC2 instance by tag (`Name=dockerized-reactjs-app`) and runs `systemctl restart dockerized-reactjs.service` via SSM. The systemd unit's `ExecStartPre` pulls `:latest`.

## Why SSR here

For a two-page demo an SPA is enough — but the whole point of the branch is showing how to run an actual Node process inside Docker on EC2. Also, doing the employee fetch on the server means the first HTML the browser sees already contains the data, so there's no visible loading state.

## Why not Nginx

For static-only sites Nginx is fine (see the `reactjs` branch). But SSR needs a Node process anyway. Adding Nginx in front doubles the moving parts for zero win. Express serves both the SSR-rendered HTML and the static asset bundle.

## Auth to the outside world

- Anonymous HTTP on port 80 from anywhere. No SSH.
- The container fetches `https://dummy.restapiexample.com` outbound — allowed by default egress rules.
- The instance profile only carries `AmazonSSMManagedInstanceCore` and `AmazonEC2ContainerRegistryReadOnly`. No secrets, no keys.
