## Builder
# Static output is arch-independent: build natively, ship any --platform.
FROM --platform=$BUILDPLATFORM node:24.13.1-alpine AS builder

WORKDIR /src

COPY .npmrc package.json package-lock.json /src/
RUN npm ci
COPY . /src/
ENV NODE_OPTIONS=--max_old_space_size=4096
RUN npm run build


## App
FROM nginx:1.31.10-alpine

# No RUN in this stage, so a cross-platform build needs no emulation.
COPY --from=builder /src/dist /usr/share/nginx/html
COPY --from=builder /src/docker-nginx.conf /etc/nginx/conf.d/default.conf
