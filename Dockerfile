# syntax=docker/dockerfile:1
# Multi-stage production image for orca-web (Static Nginx runtime).
# The app is a browser-only client served via nginx (~8 MB RAM vs ~85 MB Node).

# ---- build stage ---------------------------------------------------------
FROM node:22-alpine AS build
WORKDIR /app

# pnpm via corepack, version pinned by package.json's packageManager field.
RUN corepack enable

# Workspace file carries allowBuilds (esbuild & friends) — pnpm 10+ refuses
# to run their install scripts without it.
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

COPY . .
RUN pnpm generate

# ---- runtime stage -------------------------------------------------------
FROM nginxinc/nginx-unprivileged:stable-alpine AS runtime

COPY --from=build /app/.output/public /usr/share/nginx/html
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 3000

CMD ["nginx", "-g", "daemon off;"]
