#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/common.sh"

require_podman

if container_exists; then
  echo "Removing container ${CONTAINER_NAME}."
  podman rm -f "${CONTAINER_NAME}" >/dev/null
fi

if podman volume exists "${DATA_VOLUME}"; then
  echo "Removing volume ${DATA_VOLUME}."
  podman volume rm -f "${DATA_VOLUME}" >/dev/null
fi

echo "Neo4j container and data volume removed."