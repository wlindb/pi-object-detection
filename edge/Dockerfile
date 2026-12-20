FROM --platform=$BUILDPLATFORM rust:1-bookworm AS builder

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends gcc-aarch64-linux-gnu=4:12.2.0-3 libc6-dev-arm64-cross=2.36-8cross1 \
    && rm -rf /var/lib/apt/lists/*

RUN rustup target add aarch64-unknown-linux-gnu

ENV CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=aarch64-linux-gnu-gcc

COPY Cargo.toml Cargo.lock ./
COPY src ./src

RUN cargo build --locked --release --target aarch64-unknown-linux-gnu

FROM debian:bookworm-slim

COPY --from=builder /app/target/aarch64-unknown-linux-gnu/release/edge /usr/local/bin/edge

USER 10001:10001
ENTRYPOINT ["/usr/local/bin/edge"]
