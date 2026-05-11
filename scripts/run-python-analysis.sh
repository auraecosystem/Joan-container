#!/usr/bin/env bash
set -euo pipefail

RUNTIME="${CONTAINER_RUNTIME:-docker}"
IMAGE="${PYTHON_IMAGE:-root-python-analysis:dev}"
CONFIG="${PYTHON_CONFIG:-/configs/example.yaml}"

mkdir -p output

exec "$RUNTIME" run --rm \
  -v "$PWD/data:/data:ro" \
  -v "$PWD/configs:/configs:ro" \
  -v "$PWD/output:/output" \
  "$IMAGE" \
  --config "$CONFIG"
