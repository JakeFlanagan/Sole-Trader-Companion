# Flutter installed from Google's own release archive rather than a
# third-party base image. The obvious choice was
# ghcr.io/cirruslabs/flutter, but that publisher's newest tag is 3.44.0,
# several patches behind the 3.44.8 this app is developed and tested
# against, and :stable moves under you. Pinning the version AND its
# published checksum here means the toolchain is exactly the one the tests
# ran on, and cannot change without this file changing.
#
# To upgrade: pick a version, then read its sha256 out of
# https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json
FROM debian:trixie-slim AS build

ARG FLUTTER_VERSION=3.44.8
ARG FLUTTER_SHA256=672089e001571a9fbb209a495c583580c0c6c73ef98999264ba07fa93ace332d

# git is not optional: the Flutter tool shells out to it on almost every
# command and fails in confusing ways without it.
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
 && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL -o /tmp/flutter.tar.xz \
      "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
 && echo "${FLUTTER_SHA256}  /tmp/flutter.tar.xz" | sha256sum -c - \
 && tar -xJf /tmp/flutter.tar.xz -C /opt \
 && rm /tmp/flutter.tar.xz

ENV PATH="/opt/flutter/bin:${PATH}"
# Flutter refuses to run as root inside a git repo it does not own unless
# the directory is marked safe. It is our own extracted tarball, so it is.
RUN git config --global --add safe.directory /opt/flutter \
 && flutter --version

WORKDIR /app

# Dependencies first so this layer caches between builds.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

# Which API this build talks to. Baked in at compile time because
# api_config.dart reads it with String.fromEnvironment, which is resolved
# by the compiler, not at runtime. The connection dialog can still point a
# running app somewhere else; this is only the default it starts from.
ARG API_BASE_URL=https://trading.jakeflanagan.co.uk/api/v1

# --no-web-resources-cdn bundles CanvasKit locally instead of pulling it
# from gstatic. Required, because the COEP header nginx sets for drift
# would otherwise block the CDN fetch and the app would render nothing.
RUN flutter build web --release --no-web-resources-cdn --base-href / \
    --dart-define=API_BASE_URL="$API_BASE_URL"


# The unprivileged image, not plain nginx:alpine. It already runs as a
# non-root uid and listens on 8080, so the container needs no capabilities
# at all - plain nginx binds port 80, which under cap_drop: ALL fails to
# start rather than degrading. Nothing publishes a port anyway; Caddy
# reaches this over the internal compose network.
FROM nginxinc/nginx-unprivileged:1.29-alpine

COPY --from=build /app/build/web /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 8080
