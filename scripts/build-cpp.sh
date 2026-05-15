#!/usr/bin/env bash
set -euo pipefail

RUNTIME="${CONTAINER_RUNTIME:-docker}"
IMAGE="${CPP_IMAGE:-root-cpp-analysis:dev}"
DOCKERFILE="${CPP_DOCKERFILE:-containers/cpp/Dockerfile}"
ROOT_IMAGE="${ROOT_IMAGE:-docker.io/rootproject/root:6.32.04-ubuntu24.04}"

exec "$RUNTIME" build \
  --build-arg "ROOT_IMAGE=${ROOT_IMAGE}" \
  -t "$IMAGE" \
  -f "$DOCKERFILE" \
  .