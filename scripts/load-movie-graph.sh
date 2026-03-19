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

echo "Loading sample movie graph into ${CONTAINER_NAME}."
podman exec -i "${CONTAINER_NAME}" \
  cypher-shell -u "${AUTH_USER}" -p "${AUTH_PASSWORD}" < "${ROOT_DIR}/graph/movie-graph.cypher"

echo "Movie graph loaded."
echo "Try this query in Neo4j Browser: MATCH (p:Person)-[r]->(m:Movie) RETURN p, r, m LIMIT 25;"