#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing Podman..."
if command -v podman >/dev/null 2>&1; then
  echo "    Podman already installed: $(podman --version)"
else
  sudo apt-get update -qq
  sudo apt-get install -y podman
  echo "    Podman installed: $(podman --version)"
fi

echo "==> Making scripts executable..."
chmod +x "${SCRIPT_DIR}"/*.sh

echo "==> Starting Neo4j container..."
bash "${SCRIPT_DIR}/start.sh"

echo "==> Loading movie graph..."
bash "${SCRIPT_DIR}/load-movie-graph.sh"

echo ""
echo "Setup complete. Open http://localhost:7474 in your browser."
