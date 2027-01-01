# Pi Object Detection

The ARM64 edge image uses OpenCV's V4L2 backend. On a Raspberry Pi with a
V4L2 camera at `/dev/video0`, run the built image with:

```sh
docker run --rm --device=/dev/video0 \
  --group-add "$(stat -c '%g' /dev/video0)" \
  -e WC_SOURCE=/dev/video0 edge:latest
```

The device group gives the container's non-root user access to the camera.
Adjust the device path and `WC_SOURCE` together if the camera has another index.
