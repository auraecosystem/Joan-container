#!/usr/bin/env bash
set -euo pipefail

: "${BUILD_CONTEXT:?BUILD_CONTEXT is required}"
: "${DOCKERFILE_PATH:?DOCKERFILE_PATH is required}"

IMAGE_DESTINATION="${IMAGE_DESTINATION:-}"
IMAGE_EXTRA_DESTINATIONS="${IMAGE_EXTRA_DESTINATIONS:-}"
IMAGE_NO_PUSH="${IMAGE_NO_PUSH:-false}"
KANIKO_CACHE="${KANIKO_CACHE:-true}"
KANIKO_VERBOSITY="${KANIKO_VERBOSITY:-info}"
EXTRA_KANIKO_ARGS="${EXTRA_KANIKO_ARGS:-}"

if [[ "$IMAGE_NO_PUSH" != "true" && -z "$IMAGE_DESTINATION" ]]; then
  echo "IMAGE_DESTINATION is required unless IMAGE_NO_PUSH=true" >&2
  exit 2
fi

echo "🏗  Building image with Kaniko:"
echo "  - context:      ${BUILD_CONTEXT}"
echo "  - dockerfile:   ${DOCKERFILE_PATH}"
echo "  - no push:      ${IMAGE_NO_PUSH}"
if [[ -n "$IMAGE_DESTINATION" ]]; then
  echo "  - destination:  ${IMAGE_DESTINATION}"
fi
if [[ -n "$IMAGE_EXTRA_DESTINATIONS" ]]; then
  echo "  - extra dests:  ${IMAGE_EXTRA_DESTINATIONS}"
fi

args=(
  --context "${BUILD_CONTEXT}"
  --dockerfile "${DOCKERFILE_PATH}"
  --verbosity "${KANIKO_VERBOSITY}"
)

if [[ "$KANIKO_CACHE" == "true" ]]; then
  args+=(--cache=true)
fi

if [[ "$IMAGE_NO_PUSH" == "true" ]]; then
  args+=(--no-push)
else
  args+=(--destination "${IMAGE_DESTINATION}")
  if [[ -n "$IMAGE_EXTRA_DESTINATIONS" ]]; then
    # Split on whitespace. Use one image reference per token.
    read -r -a extra_destinations <<< "$IMAGE_EXTRA_DESTINATIONS"
    for dest in "${extra_destinations[@]}"; do
      args+=(--destination "$dest")
    done
  fi
fi

if [[ -n "$EXTRA_KANIKO_ARGS" ]]; then
  # shellcheck disable=SC2206
  extra_args=( $EXTRA_KANIKO_ARGS )
  args+=("${extra_args[@]}")
fi

exec /kaniko/executor "${args[@]}"
