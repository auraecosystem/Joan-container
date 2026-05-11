#!/usr/bin/env bash
set -euo pipefail

RUNTIME="${CONTAINER_RUNTIME:-docker}"
IMAGE="${PYTHON_IMAGE:-root-python-analysis:dev}"
EVENTS="${EVENTS:-10000}"

mkdir -p data

exec "$RUNTIME" run --rm \
  --entrypoint python3 \
  -v "$PWD:/work" \
  -w /work \
  "$IMAGE" \
  scripts/generate_sample_root.py --output data/example.root --events "$EVENTS"
