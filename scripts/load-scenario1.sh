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

echo "Loading scenario 1 into ${CONTAINER_NAME}..."
podman exec -i "${CONTAINER_NAME}" \
  cypher-shell -u "${AUTH_USER}" -p "${AUTH_PASSWORD}" < "${ROOT_DIR}/graph/scenario1.cypher"

echo "Scenario 1 loaded."
echo "Try this query to see the full journey:"
echo "  MATCH path = (u:User)-[:HAS_SESSION]->(s)-[:HAS_EVENT|HAS_CONVERSATION*1..2]->(n) RETURN path LIMIT 50;"
