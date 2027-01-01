FROM --platform=$BUILDPLATFORM rust-system-dependencies-base:local AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends cmake=3.31.6-2 g++-aarch64-linux-gnu=4:14.2.0-1 \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://github.com/opencv/opencv/archive/refs/tags/4.10.0.tar.gz -o /tmp/opencv.tar.gz \
    && echo "b2171af5be6b26f7a06b1229948bbb2bdaa74fcf5cd097e0af6378fce50a6eb9  /tmp/opencv.tar.gz" > /tmp/opencv.sha256 \
    && sha256sum -c /tmp/opencv.sha256 \
    && mkdir /tmp/opencv \
    && tar -xzf /tmp/opencv.tar.gz -C /tmp/opencv --strip-components=1 \
    && cmake -S /tmp/opencv -B /tmp/opencv-build \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR=aarch64 \
        -DCMAKE_C_COMPILER=aarch64-linux-gnu-gcc \
        -DCMAKE_CXX_COMPILER=aarch64-linux-gnu-g++ \
        -DCMAKE_INSTALL_PREFIX=/opt/opencv \
        -DBUILD_SHARED_LIBS=OFF \
        -DBUILD_LIST=core,imgproc,imgcodecs,videoio \
        -DBUILD_TESTS=OFF \
        -DBUILD_PERF_TESTS=OFF \
        -DBUILD_EXAMPLES=OFF \
        -DBUILD_opencv_apps=OFF \
        -DBUILD_ZLIB=ON \
        -DBUILD_JPEG=ON \
        -DVIDEOIO_ENABLE_PLUGINS=OFF \
        -DWITH_V4L=ON \
        -DWITH_FFMPEG=OFF \
        -DWITH_GSTREAMER=OFF \
        -DWITH_1394=OFF \
        -DWITH_GPHOTO2=OFF \
        -DWITH_OBSENSOR=OFF \
        -DWITH_OPENCL=OFF \
        -DWITH_ITT=OFF \
        -DWITH_JPEG=ON \
        -DWITH_PNG=OFF \
        -DWITH_WEBP=OFF \
        -DWITH_TIFF=OFF \
        -DWITH_OPENJPEG=OFF \
        -DWITH_OPENEXR=OFF \
        -DWITH_JASPER=OFF \
        -DWITH_GDAL=OFF \
        -DWITH_GDCM=OFF > /tmp/opencv-config.log \
    && cat /tmp/opencv-config.log \
    && grep -E 'v4l/v4l2:[[:space:]]+YES' /tmp/opencv-config.log \
    && grep -E 'JPEG:[[:space:]]+build-libjpeg-turbo' /tmp/opencv-config.log \
    && cmake --build /tmp/opencv-build --parallel 2 \
    && cmake --install /tmp/opencv-build \
    && rm -rf /tmp/opencv /tmp/opencv-build /tmp/opencv.tar.gz /tmp/opencv.sha256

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
