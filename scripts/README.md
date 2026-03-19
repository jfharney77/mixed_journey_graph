# Scripts

This directory contains the Podman-based workflow for running a local Neo4j instance and loading a simple movie graph.

## Files

- `start.sh` starts Neo4j in Podman and waits until the database is ready.
- `load-movie-graph.sh` loads the sample graph from `../graph/movie-graph.cypher`.
- `stop.sh` stops and removes the Neo4j container but keeps the database volume.
- `reset.sh` removes the Neo4j container and deletes the database volume.
- `common.sh` holds shared configuration used by the other scripts.

## Prerequisites

- WSL with Podman installed.
- Bash.
- Ports `7474` and `7687` available on the WSL instance.

## Quick Start

From the repository root:

```bash
chmod +x scripts/*.sh
./scripts/start.sh
./scripts/load-movie-graph.sh
```

Open the Neo4j Browser at `http://localhost:7474`.

Default credentials:

- Username: `neo4j`
- Password: `password12345`

## Example Query

```cypher
MATCH (p:Person)-[r]->(m:Movie)
RETURN p, r, m
LIMIT 25;
```

## WSL Notes

- Run the scripts inside your WSL distribution.
- Podman publishes Neo4j on `localhost:7474` and `localhost:7687` inside WSL.
- On current Windows + WSL setups, those forwarded ports are typically reachable from Windows at the same `localhost` address.
- If your environment does not forward automatically, use the WSL IP shown by `hostname -I` and connect to `http://<wsl-ip>:7474`.

## Configuration

Override settings with environment variables before running a script.

```bash
export NEO4J_AUTH=neo4j/your-strong-password
export CONTAINER_NAME=my-neo4j
./scripts/start.sh
```

The available variables are listed in `../.env.example`.

## Cleanup

Stop and remove only the container:

```bash
./scripts/stop.sh
```

Remove the container and delete all Neo4j data:

```bash
./scripts/reset.sh
```