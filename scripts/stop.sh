#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/common.sh"

require_podman

if ! container_exists; then
  echo "Container ${CONTAINER_NAME} does not exist."
  exit 0
fi

echo "Stopping and removing container ${CONTAINER_NAME}."
podman rm -f "${CONTAINER_NAME}" >/dev/null

echo "Container removed. Data volume ${DATA_VOLUME} was preserved."