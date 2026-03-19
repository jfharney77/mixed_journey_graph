#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Load .env from project root if it exists
if [[ -f "${ROOT_DIR}/.env" ]]; then
  # shellcheck source=/dev/null
  set -a; source "${ROOT_DIR}/.env"; set +a
fi

CONTAINER_NAME="${CONTAINER_NAME:-neo4j-movie-graph}"
NEO4J_IMAGE="${NEO4J_IMAGE:-docker.io/library/neo4j:5.26}"
NEO4J_AUTH="${NEO4J_AUTH:-neo4j/password12345}"
HTTP_PORT="${HTTP_PORT:-7474}"
BOLT_PORT="${BOLT_PORT:-7687}"
DATA_VOLUME="${DATA_VOLUME:-neo4j_movie_graph_data}"
AUTH_USER="${NEO4J_AUTH%%/*}"
AUTH_PASSWORD="${NEO4J_AUTH#*/}"

require_podman() {
  if ! command -v podman >/dev/null 2>&1; then
    echo "podman is required but was not found in PATH." >&2
    exit 1
  fi
}

container_exists() {
  podman container exists "${CONTAINER_NAME}"
}

container_running() {
  [[ "$(podman inspect -f '{{.State.Running}}' "${CONTAINER_NAME}" 2>/dev/null || true)" == "true" ]]
}

wait_for_neo4j() {
  local retries=30

  echo "Waiting for Neo4j to accept connections..."
  until podman exec "${CONTAINER_NAME}" cypher-shell -u "${AUTH_USER}" -p "${AUTH_PASSWORD}" "RETURN 1;" >/dev/null 2>&1; do
    retries=$((retries - 1))
    if [[ ${retries} -le 0 ]]; then
      echo "Neo4j did not become ready in time. Inspect logs with: podman logs ${CONTAINER_NAME}" >&2
      exit 1
    fi
    sleep 2
  done
}