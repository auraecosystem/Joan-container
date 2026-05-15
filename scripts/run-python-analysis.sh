#!/usr/bin/env bash
set -euo pipefail

RUNTIME="${CONTAINER_RUNTIME:-docker}"
IMAGE="${PYTHON_IMAGE:-root-python-analysis:dev}"
CONFIG="${PYTHON_CONFIG:-/configs/example.yaml}"

mkdir -p output

if [[ "$RUNTIME" == "podman" ]]; then
  USER_FLAGS=(
    --userns=keep-id
    --user "$(id -u):$(id -g)"
    --group-add keep-groups
    --security-opt label=disable
  )
else
  USER_FLAGS=()
fi

exec "$RUNTIME" run --rm \
  "${USER_FLAGS[@]}" \
  -v "$PWD/data:/data:ro" \
  -v "$PWD/configs:/configs:ro" \
  -v "$PWD/output:/output" \
  "$IMAGE" \
  --config "$CONFIG"