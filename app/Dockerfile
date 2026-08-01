# syntax=docker/dockerfile:1.7
FROM python:3.12-slim AS runner

# uv is a very fast Rust-based Python package manager. We install a pinned
# version via the official installer so the image is reproducible.
ENV UV_VERSION=0.5.14
RUN apt-get update && apt-get install -y --no-install-recommends curl make ca-certificates \
 && curl -LsSf https://astral.sh/uv/${UV_VERSION}/install.sh | sh \
 && apt-get purge -y curl && apt-get autoremove -y && rm -rf /var/lib/apt/lists/*
ENV PATH="/root/.local/bin:${PATH}"

WORKDIR /app

# Install deps first — best cache layer.
COPY pyproject.toml uv.lock* ./
RUN uv sync --frozen --no-dev || uv sync --no-dev

COPY Makefile ./
COPY src ./src

ENV APP_ENV=prod \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

EXPOSE 8000
CMD ["make", "start"]
