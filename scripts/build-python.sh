#!/usr/bin/env bash
set -euo pipefail

RUNTIME="${CONTAINER_RUNTIME:-docker}"
IMAGE="${PYTHON_IMAGE:-root-python-analysis:dev}"
DOCKERFILE="${PYTHON_DOCKERFILE:-Dockerfile}"
ROOT_IMAGE="${ROOT_IMAGE:-docker.io/rootproject/root:6.32.04-ubuntu24.04}"

exec "$RUNTIME" build \
  --build-arg "ROOT_IMAGE=${ROOT_IMAGE}" \
  -t "$IMAGE" \
  -f "$DOCKERFILE" \
  .