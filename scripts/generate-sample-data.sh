#!/usr/bin/env bash
set -euo pipefail

RUNTIME="${CONTAINER_RUNTIME:-docker}"
IMAGE="${PYTHON_IMAGE:-root-python-analysis:dev}"
EVENTS="${EVENTS:-10000}"

mkdir -p data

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
  --entrypoint python3 \
  -v "$PWD/scripts:/work/scripts:ro" \
  -v "$PWD/data:/work/data" \
  -w /work \
  "$IMAGE" \
  scripts/generate_sample_root.py --output data/example.root --events "$EVENTS"