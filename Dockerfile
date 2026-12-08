## Builder
# Named stage so bun resolves for the build host, not the --platform target.
FROM --platform=$BUILDPLATFORM oven/bun:1.3-alpine AS bun

# Static output is arch-independent: build natively, ship any --platform.
FROM --platform=$BUILDPLATFORM node:24.13.1-alpine AS builder
# Bun installs, Node builds: vanilla-extract evaluates styles through require-like, which
# calls Node's Module internals that Bun lacks (oven-sh/bun#9860), so vite stays on Node.
COPY --from=bun /usr/local/bin/bun /usr/local/bin/bun

WORKDIR /src

# No bun.lock in the fork: bun install migrates package-lock.json and keeps its pinned
# versions, so upstream dependency bumps need no second lockfile.
COPY .npmrc package.json package-lock.json /src/
RUN bun install
COPY . /src/
ENV NODE_OPTIONS=--max_old_space_size=4096
RUN bun run build


## App
FROM nginx:1.31.10-alpine

# No RUN in this stage, so a cross-platform build needs no emulation.
COPY --from=builder /src/dist /usr/share/nginx/html
COPY --from=builder /src/docker-nginx.conf /etc/nginx/conf.d/default.conf
