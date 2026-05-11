#!/usr/bin/env bash
set -euo pipefail

RUNTIME="${CONTAINER_RUNTIME:-docker}"
IMAGE="${CPP_IMAGE:-root-cpp-analysis:dev}"
CONFIG="${CPP_CONFIG:-/configs/example.json}"

mkdir -p output

exec "$RUNTIME" run --rm \
  -v "$PWD/data:/data:ro" \
  -v "$PWD/configs:/configs:ro" \
  -v "$PWD/output:/output" \
  "$IMAGE" \
  --config "$CONFIG"
