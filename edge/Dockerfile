FROM --platform=linux/amd64 rust:1-bookworm AS builder

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends gcc-aarch64-linux-gnu libc6-dev-arm64-cross \
    && rm -rf /var/lib/apt/lists/*

RUN rustup target add aarch64-unknown-linux-gnu

ENV CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=aarch64-linux-gnu-gcc

COPY Cargo.toml Cargo.lock ./
COPY src ./src

RUN cargo build --locked --release --target aarch64-unknown-linux-gnu

FROM --platform=linux/arm64 debian:bookworm-slim

COPY --from=builder /app/target/aarch64-unknown-linux-gnu/release/edge /usr/local/bin/edge

USER 10001:10001
ENTRYPOINT ["/usr/local/bin/edge"]
