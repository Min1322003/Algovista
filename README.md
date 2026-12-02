# Algovista

## Run locally

Requirements: Docker with Compose, Node.js/npm, and Java 21 or newer.

From the repository root, run:

```sh
./run-dev.sh
```

On first run, the script creates `.env` from `.env.example` if needed, starts
PostgreSQL, installs frontend dependencies when they are missing, then starts
the Spring Boot API and Vite development server. Open
[http://localhost:5173](http://localhost:5173). Spring Boot runs Flyway
migrations, including the lesson seed, when it starts.

Press `Ctrl+C` to stop the API and frontend. PostgreSQL stays running so lesson
progress is preserved. To stop the database too, run:

```sh
docker compose down
```

The API is available at [http://localhost:8080](http://localhost:8080).
