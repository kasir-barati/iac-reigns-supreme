# syntax=docker/dockerfile:1.7
FROM node:20-alpine AS builder
WORKDIR /app

# VITE_API_URL is baked into the JS bundle. Passed via `docker build --build-arg`.
ARG VITE_API_URL
ENV VITE_API_URL=${VITE_API_URL}

COPY package.json package-lock.json* ./
RUN npm install --include=optional --no-audit --no-fund

COPY tsconfig.json vite.config.ts index.html ./
COPY src ./src
RUN npm run build

FROM node:20-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production
ENV PORT=3000

COPY package.json package-lock.json* ./
RUN npm install --include=optional --omit=dev --no-audit --no-fund

COPY --from=builder /app/dist ./dist
COPY vite.config.ts index.html ./

EXPOSE 3000
# `vite preview` is a tiny static server included with Vite. Perfect for a
# single-tenant demo — no Nginx needed.
CMD ["npx", "vite", "preview", "--host", "0.0.0.0", "--port", "3000"]
