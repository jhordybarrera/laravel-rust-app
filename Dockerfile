FROM rust:1.99-bookworm AS rust-base

RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential cmake perl pkg-config \
    && cargo install cargo-chef --locked --version 0.1.71 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

FROM rust-base AS planner

COPY Cargo.toml Cargo.lock ./
COPY .cargo .cargo
COPY build.rs ./
COPY src ./src
COPY database ./database

RUN cargo chef prepare --recipe-path recipe.json

FROM rust-base AS rust-builder

COPY --from=planner /app/recipe.json recipe.json
RUN cargo chef cook --release --recipe-path recipe.json

COPY Cargo.toml Cargo.lock ./
COPY .cargo .cargo
COPY build.rs ./
COPY src ./src
COPY database ./database

RUN cargo build --locked --release --bin laravel-rust-app

FROM --platform=$BUILDPLATFORM node:24-bookworm-slim AS frontend-builder

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM debian:bookworm-slim AS runtime

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system app \
    && useradd --system --gid app --home-dir /app app \
    && mkdir -p /app/storage/app /app/storage/logs \
    && chown -R app:app /app

WORKDIR /app

COPY --from=rust-builder --chown=app:app /app/target/release/laravel-rust-app /usr/local/bin/laravel-rust-app
COPY --from=frontend-builder --chown=app:app /app/public ./public
COPY --from=frontend-builder --chown=app:app /app/resources/views ./resources/views

ENV APP_ENV=production \
    APP_DEBUG=false \
    SERVER_HOST=0.0.0.0 \
    SERVER_PORT=8000

EXPOSE 8000

USER app

ENTRYPOINT ["/usr/local/bin/laravel-rust-app"]
