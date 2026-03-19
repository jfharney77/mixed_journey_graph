#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/common.sh"

require_podman

if ! container_exists || ! container_running; then
  echo "Neo4j container ${CONTAINER_NAME} is not running. Start it with ./scripts/start.sh" >&2
  exit 1
fi

wait_for_neo4j

echo "Loading mixed journey graph schema into ${CONTAINER_NAME}..."
podman exec -i "${CONTAINER_NAME}" \
  cypher-shell -u "${AUTH_USER}" -p "${AUTH_PASSWORD}" < "${ROOT_DIR}/graph/mixed-journey-graph.cypher"

echo "Schema loaded."
echo "Try this query in Neo4j Browser: MATCH (n) RETURN n LIMIT 50;"
