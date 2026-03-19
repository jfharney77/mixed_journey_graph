# Mixed graph repo

This repository now contains a minimal Neo4j movie graph project designed to run locally with Podman inside WSL.

## What is included

- A sample movie graph seed file in `graph/movie-graph.cypher`
- Podman helper scripts in `scripts/`
- A script guide in `scripts/README.md`
- Example environment settings in `.env.example`

## Quick Start

Run the install script to set up everything in one step:

```bash
bash scripts/install.sh
```

This will:
1. Install Podman if it is not already installed (requires `sudo`)
2. Make all scripts executable
3. Start the Neo4j container
4. Load the sample movie graph

Then open `http://localhost:7474` and log in with:

- Username: `neo4j`
- Password: `password12345`

Detailed instructions are in `scripts/README.md`.

