#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/common.sh"

require_podman

if container_exists; then
  if container_running; then
    echo "Container ${CONTAINER_NAME} is already running."
  else
    echo "Starting existing container ${CONTAINER_NAME}."
    podman start "${CONTAINER_NAME}" >/dev/null
  fi
else
  echo "Creating Podman volume ${DATA_VOLUME}."
  podman volume create "${DATA_VOLUME}" >/dev/null

  echo "Starting Neo4j container ${CONTAINER_NAME}."
  podman run -d \
    --name "${CONTAINER_NAME}" \
    --publish "${HTTP_PORT}:7474" \
    --publish "${BOLT_PORT}:7687" \
    --env "NEO4J_AUTH=${NEO4J_AUTH}" \
    --env 'NEO4J_server_memory_heap_initial__size=512m' \
    --env 'NEO4J_server_memory_heap_max__size=512m' \
    --volume "${DATA_VOLUME}:/data" \
    "${NEO4J_IMAGE}" >/dev/null
fi

wait_for_neo4j

echo "Neo4j is ready."
echo "Browser: http://localhost:${HTTP_PORT}"
echo "Bolt: bolt://localhost:${BOLT_PORT}"
echo "Username: ${AUTH_USER}"
echo "Password: ${AUTH_PASSWORD}"