# Pi Object Detection

## Building the edge image

OS dependencies are defined once in `docker/apt-packages.txt` and installed by
`docker/rust-system-dependencies-base.Dockerfile`. The Dev Container and the
release image both build on that base.

```sh
docker build \
  -f docker/rust-system-dependencies-base.Dockerfile \
  -t rust-system-dependencies-base:local \
  docker

docker build \
  -f Dockerfile \
  --build-context rust-system-dependencies-base:local=docker-image://rust-system-dependencies-base:local \
  .
```

A plain directory cannot be used for `--build-context` with `FROM`, so the base is built first and passed as an image.
