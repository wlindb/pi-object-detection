FROM --platform=$BUILDPLATFORM rust:1-trixie

ARG OPENCV_BUILD_ARCH=arm64

COPY apt-packages.txt /tmp/apt-packages.txt

RUN apt-get update \
    && xargs -a /tmp/apt-packages.txt apt-get install -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/* /tmp/apt-packages.txt

# The native CMake package must not export unbuilt G-API and DNN dependencies.
RUN case "$OPENCV_BUILD_ARCH" in \
        arm64) set -- \
            -DCMAKE_SYSTEM_NAME=Linux \
            -DCMAKE_SYSTEM_PROCESSOR=aarch64 \
            -DCMAKE_C_COMPILER=aarch64-linux-gnu-gcc \
            -DCMAKE_CXX_COMPILER=aarch64-linux-gnu-g++ ;; \
        native) set -- -DWITH_PROTOBUF=OFF -DWITH_ADE=OFF ;; \
        *) echo "Unsupported OpenCV build architecture: $OPENCV_BUILD_ARCH" >&2; exit 1 ;; \
    esac \
    && curl -fsSL https://github.com/opencv/opencv/archive/refs/tags/4.10.0.tar.gz -o /tmp/opencv.tar.gz \
    && echo "b2171af5be6b26f7a06b1229948bbb2bdaa74fcf5cd097e0af6378fce50a6eb9  /tmp/opencv.tar.gz" > /tmp/opencv.sha256 \
    && sha256sum -c /tmp/opencv.sha256 \
    && mkdir /tmp/opencv \
    && tar -xzf /tmp/opencv.tar.gz -C /tmp/opencv --strip-components=1 \
    && cmake -S /tmp/opencv -B /tmp/opencv-build \
        -DCMAKE_BUILD_TYPE=Release \
        "$@" \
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

RUN rustup target add aarch64-unknown-linux-gnu

ENV CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=aarch64-linux-gnu-gcc
