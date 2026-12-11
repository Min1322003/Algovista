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
migrations, including the refreshed lesson seed, when it starts. The script
checks that the new introductory lesson is present before it starts the
frontend.

Press `Ctrl+C` to stop the API and frontend. PostgreSQL stays running so lesson
progress is preserved. To stop the database too, run:

```sh
docker compose down
```

The API is available at [http://localhost:8080](http://localhost:8080).

## Learning path

The Dijkstra course has nine bite-sized lessons grouped into the five learning
stages:

1. **Connect:** Plan a familiar campus trip before learning the algorithm.
2. **Explore:** Step through Dijkstra with Previous, Next, and Reset controls.
3. **Understand:** Turn places and roads into a graph, add travel times, and
   improve a route when a cheaper one appears.
4. **Remember:** Review the key rules with quick questions.
5. **Apply:** Plan a final delivery route and complete small code snippets.

Activities mix explanations, interactive graph selections, step-by-step
exploration, multiple-choice questions, and code completion with distractor
tokens. The two introductory lessons come before the original course content,
and each has four short activities. Selecting a completed activity rewinds
progress to that point so it can be completed again before continuing. The
course is seeded automatically by Flyway. Existing progress is preserved when
the seed is refreshed: learners with saved progress in the earlier course are
carried past the new introductions, while untouched learners start at the
beginning.

## Sign-in

`run-dev.sh` enables local guest access for development only. Guest progress is
stored in the browser's local learner identity and is not shared across
browsers. The backend ignores guest identity headers unless that explicit local
setting is enabled.

To try Google sign-in, create an OAuth client in Google Cloud, add
`http://localhost:8080/login/oauth2/code/google` as an authorized redirect URI,
and put its client ID and secret in the root `.env` as `GOOGLE_CLIENT_ID` and
`GOOGLE_CLIENT_SECRET`. Restart the app after editing `.env`. Never commit the
secret. Without credentials, lessons remain browseable and progress requires
local guest mode or Google sign-in.

The local API allows `localhost:5173` and `127.0.0.1:5173` as frontend origins.
If you open the app using another host, add that exact origin to
`ALGOVISTA_CORS_ALLOWED_ORIGINS` in `.env` (comma-separated; do not use `*`
with credentials), then restart the backend.

## Tests and coverage

Run backend tests and generate a JaCoCo coverage report with:

```sh
cd backend
./mvnw clean verify
```

The HTML report is written to `backend/target/site/jacoco/index.html` and the
XML report to `backend/target/site/jacoco/jacoco.xml`.

Run frontend interaction tests and generate their coverage report with:

```sh
cd frontend
npm ci
npm run test:coverage
```

The HTML report is written to `frontend/coverage/index.html`.
