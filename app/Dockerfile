# syntax=docker/dockerfile:1.7
FROM node:20-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json* ./
RUN npm install --include=optional --no-audit --no-fund

COPY tsconfig.json vite.config.ts index.html ./
COPY src ./src
COPY server.js ./
RUN npm run build

FROM node:20-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production
ENV PORT=3000

# Production runtime deps only.
COPY package.json package-lock.json* ./
RUN npm install --include=optional --omit=dev --no-audit --no-fund

COPY --from=builder /app/dist ./dist
COPY server.js index.html ./

EXPOSE 3000
CMD ["node", "server.js"]
