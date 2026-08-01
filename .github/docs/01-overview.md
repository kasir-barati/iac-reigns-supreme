# 01 — Overview

## The application

- Python 3.12 + FastAPI. Uvicorn is the ASGI server.
- Three routes:
  - `GET /health` — returns status, version (from `pyproject.toml`), and current env.
  - `GET /items` — three hardcoded items.
  - `GET /items/{id}` — item lookup, 404 on miss.
- Swagger UI at `/docs`, ReDoc at `/redoc`.
- Config comes through `pydantic-settings` (`Settings` class in `src/config.py`). Values are read from env vars, falling back to `.env` locally (in production the `.env` file does not exist inside the container).

## The Makefile

Only three targets, on purpose:

- `make init` — creates a `.env` from `.env.example` (once) and `uv sync`s deps. Local use only.
- `make dev` — `uv run uvicorn --reload`. Local use.
- `make start` — `uv run uvicorn` without reload. Used by the Docker `CMD`.

Docker calls `make start`, so the same command starts the app locally (`make start`) and in production (containerised). One source of truth.

## The image

Multi-arch Python 3.12 slim base. Installs a pinned `uv` at build time, `uv sync --frozen --no-dev`, copies source, and `CMD ["make", "start"]`.

## The pipeline

- `.releaserc.json` uses `@semantic-release/exec` to rewrite the `version = "…"` line in `pyproject.toml`, then `@semantic-release/git` commits it back.
- No `@semantic-release/npm` — Python has no equivalent auto-bump plugin, `sed` is enough.
- Docker image is tagged with the new version; `:VERSION` and `:latest` are pushed to ECR.
- Deploy job finds the EC2 by tag, `aws ssm send-command` restarts the systemd unit which re-pulls `:latest`.
