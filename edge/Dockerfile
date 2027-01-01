FROM --platform=$BUILDPLATFORM rust-system-dependencies-base:local AS builder

WORKDIR /app

COPY Cargo.toml Cargo.lock ./
COPY src ./src

# The OpenCV crate strips one "lib" prefix and the extension from archive names.
ENV OPENCV_INCLUDE_PATHS=/opt/opencv/include/opencv4 \
    OPENCV_LINK_LIBS=static=opencv_videoio,static=opencv_imgcodecs,static=opencv_imgproc,static=opencv_core,static=tegra_hal,static=liblibjpeg-turbo.a,static=zlib,static=stdc++ \
    OPENCV_LINK_PATHS=/opt/opencv/lib,/opt/opencv/lib/opencv4/3rdparty

RUN OPENCV_LINK_PATHS="${OPENCV_LINK_PATHS},$(dirname "$(aarch64-linux-gnu-g++ -print-file-name=libstdc++.a)")" \
    && export OPENCV_LINK_PATHS \
    && cargo build --locked --release --target aarch64-unknown-linux-gnu \
    && aarch64-linux-gnu-readelf -d target/aarch64-unknown-linux-gnu/release/edge > /tmp/edge-dynamic \
    && ! grep -E 'NEEDED.*(libopencv_.*|libjpeg|libz|libstdc\+\+)\.so' /tmp/edge-dynamic

FROM debian:trixie-slim

COPY --from=builder /app/target/aarch64-unknown-linux-gnu/release/edge /usr/local/bin/edge

USER 10001:10001
ENTRYPOINT ["/usr/local/bin/edge"]
