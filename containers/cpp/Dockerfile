# C++/ROOT/CMake analysis container.
#
# Demonstrates a multi-stage build with `AS`: the build stage contains compiler
# and build dependencies; the runtime stage contains only ROOT plus the compiled
# executable.
#
# The ROOT base image is pinned to an explicit ROOT/OS tag. For production
# analysis preservation, prefer pinning this further to an image digest.
ARG ROOT_IMAGE=rootproject/root:6.32.04-ubuntu24.04

FROM ${ROOT_IMAGE} AS build

USER root
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates \
      cmake \
      g++ \
      git \
      ninja-build \
      nlohmann-json3-dev \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /src

COPY cpp-root-cmake/CMakeLists.txt ./CMakeLists.txt
COPY cpp-root-cmake/include/ ./include/
COPY cpp-root-cmake/src/ ./src/

RUN cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
 && cmake --build build

FROM ${ROOT_IMAGE} AS runtime

LABEL org.opencontainers.image.title="JLab ROOT C++ Analysis Workshop"
LABEL org.opencontainers.image.description="C++ ROOT/CMake CLI example driven by JSON configuration"
LABEL org.opencontainers.image.source="https://example.invalid/replace-with-your-repo"

USER root
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

COPY --from=build /src/build/root-cpp-analysis /usr/local/bin/root-cpp-analysis

RUN set -eux; \
    if ! getent group 1000 >/dev/null; then groupadd --gid 1000 analysis; fi; \
    if ! getent passwd 1000 >/dev/null; then useradd --create-home --uid 1000 --gid 1000 --shell /bin/bash analysis; fi; \
    mkdir -p /work; \
    chown -R 1000:1000 /work

USER 1000:1000
WORKDIR /work

ENTRYPOINT ["root-cpp-analysis"]
CMD ["--help"]
