#!/bin/sh
set -eu
(set -o pipefail) 2>/dev/null && set -o pipefail

: "${BUILD_CONTEXT:?BUILD_CONTEXT is required}"
: "${DOCKERFILE_PATH:?DOCKERFILE_PATH is required}"

IMAGE_DESTINATION="${IMAGE_DESTINATION:-}"
IMAGE_EXTRA_DESTINATIONS="${IMAGE_EXTRA_DESTINATIONS:-}"
IMAGE_NO_PUSH="${IMAGE_NO_PUSH:-false}"
KANIKO_CACHE="${KANIKO_CACHE:-true}"
KANIKO_CACHE_REPO="${KANIKO_CACHE_REPO:-}"
KANIKO_VERBOSITY="${KANIKO_VERBOSITY:-info}"
EXTRA_KANIKO_ARGS="${EXTRA_KANIKO_ARGS:-}"

if [ "$IMAGE_NO_PUSH" != "true" ] && [ -z "$IMAGE_DESTINATION" ]; then
  echo "IMAGE_DESTINATION is required unless IMAGE_NO_PUSH=true" >&2
  exit 2
fi

echo "🏗  Building image with Kaniko:"
echo "  - context:      ${BUILD_CONTEXT}"
echo "  - dockerfile:   ${DOCKERFILE_PATH}"
echo "  - no push:      ${IMAGE_NO_PUSH}"
if [ "$IMAGE_NO_PUSH" != "true" ] && [ -n "$IMAGE_DESTINATION" ]; then
  echo "  - destination:  ${IMAGE_DESTINATION}"
fi
if [ "$IMAGE_NO_PUSH" != "true" ] && [ -n "$IMAGE_EXTRA_DESTINATIONS" ]; then
  echo "  - extra dests:  ${IMAGE_EXTRA_DESTINATIONS}"
fi
if [ "$KANIKO_CACHE" = "true" ] && [ "$IMAGE_NO_PUSH" = "true" ] && [ -z "$KANIKO_CACHE_REPO" ]; then
  echo "  - cache:       disabled for no-push build"
elif [ "$KANIKO_CACHE" = "true" ]; then
  echo "  - cache:       enabled"
  if [ -n "$KANIKO_CACHE_REPO" ]; then
    echo "  - cache repo:  ${KANIKO_CACHE_REPO}"
  fi
fi

set -- \
  --context "${BUILD_CONTEXT}" \
  --dockerfile "${DOCKERFILE_PATH}" \
  --verbosity "${KANIKO_VERBOSITY}"

if [ "$KANIKO_CACHE" = "true" ] && { [ "$IMAGE_NO_PUSH" != "true" ] || [ -n "$KANIKO_CACHE_REPO" ]; }; then
  set -- "$@" --cache=true
  if [ -n "$KANIKO_CACHE_REPO" ]; then
    set -- "$@" --cache-repo "$KANIKO_CACHE_REPO"
  fi
fi

if [ "$IMAGE_NO_PUSH" = "true" ]; then
  set -- "$@" --no-push
else
  set -- "$@" --destination "${IMAGE_DESTINATION}"
  if [ -n "$IMAGE_EXTRA_DESTINATIONS" ]; then
    # Split on whitespace. Use one image reference per token.
    for dest in $IMAGE_EXTRA_DESTINATIONS; do
      set -- "$@" --destination "$dest"
    done
  fi
fi

if [ -n "$EXTRA_KANIKO_ARGS" ]; then
  # Split on whitespace to match the previous Bash array behavior.
  # shellcheck disable=SC2086
  for arg in $EXTRA_KANIKO_ARGS; do
    set -- "$@" "$arg"
  done
fi

exec /kaniko/executor "$@"
