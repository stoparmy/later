# Build dashboard
FROM node:24.22.3-bookworm@sha256:9d266751ca3d7fdbe651c878ffd5ad0a42fed49a18c283509267c97f025b7496 AS web-build
ARG LATER_PUBLIC_BASE_PATH=./
ENV VITE_PUBLIC_BASE_PATH=${LATER_PUBLIC_BASE_PATH}
WORKDIR /app/web
COPY web/package*.json ./
RUN npm ci
COPY web/ ./
RUN npm run build

# Build server and worker
FROM node:24.22.3-bookworm@sha256:9d266751ca3d7fdbe651c878ffd5ad0a42fed49a18c283509267c97f025b7496 AS server-build
WORKDIR /app
COPY server/package*.json ./
RUN npm ci
COPY server/ ./
RUN npm run build

# Production dependencies
FROM node:24.22.3-bookworm@sha256:9d266751ca3d7fdbe651c878ffd5ad0a42fed49a18c283509267c97f025b7496 AS server-production
WORKDIR /app
COPY server/package*.json ./
RUN npm ci --omit=dev

FROM node:24.22.3-bookworm-slim@sha256:dc26ae92c9fb15cf6b1d63e20f0944b2efe0f115b20e00be48fb23fceb061c54
WORKDIR /app
ENV NODE_ENV=production
COPY --from=server-build /app/dist ./dist
COPY --from=server-production /app/node_modules ./node_modules
COPY --from=server-production /app/package.json ./package.json
COPY --from=web-build /app/web/dist ./public
EXPOSE 3000
CMD ["node", "dist/index.js"]
