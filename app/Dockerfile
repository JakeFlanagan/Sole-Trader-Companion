# Pinned to the version this app is developed against, not :stable. On
# :stable a rebuild months from now silently compiles against a different
# Flutter, and the first sign of it is a runtime failure in production.
FROM ghcr.io/cirruslabs/flutter:3.44.8 AS build

WORKDIR /app

# Dependencies first so this layer caches between builds.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

# Which API this build talks to. Baked in at compile time because
# api_config.dart reads it with String.fromEnvironment, which is resolved
# by the compiler, not at runtime. The connection dialog can still point a
# running app somewhere else; this is only the default it starts from.
ARG API_BASE_URL=https://db.sole-traders.uk/api/v1

# --no-web-resources-cdn bundles CanvasKit locally instead of pulling it
# from gstatic. Required, because the COEP header nginx sets for drift
# would otherwise block the CDN fetch and the app would render nothing.
RUN flutter build web --release --no-web-resources-cdn --base-href / \
    --dart-define=API_BASE_URL="$API_BASE_URL"


# The unprivileged image, not plain nginx:alpine. It already runs as a
# non-root uid and listens on 8080, so the container needs no capabilities
# at all - plain nginx binds port 80, which under cap_drop: ALL fails to
# start rather than degrading. Nothing publishes a port anyway; Caddy
# reaches this over the compose network.
FROM nginxinc/nginx-unprivileged:1.29-alpine

COPY --from=build /app/build/web /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 8080
