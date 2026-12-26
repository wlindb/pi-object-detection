FROM rust-system-dependencies-base:local AS builder

WORKDIR /app

COPY edge/Cargo.toml edge/Cargo.lock ./
COPY edge/src ./src

RUN cargo build --locked --release --target aarch64-unknown-linux-gnu

FROM debian:trixie-slim

COPY --from=builder /app/target/aarch64-unknown-linux-gnu/release/edge /usr/local/bin/edge

USER 10001:10001
ENTRYPOINT ["/usr/local/bin/edge"]
