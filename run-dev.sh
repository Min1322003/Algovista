#!/bin/sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$ROOT_DIR"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is required to run the PostgreSQL service." >&2
  exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
  echo "npm is required to run the frontend." >&2
  exit 1
fi

if ! command -v java >/dev/null 2>&1; then
  echo "Java 21 or newer is required to run the backend." >&2
  exit 1
fi

java_major=$(java -version 2>&1 | awk -F '"' '/version/ {
  split($2, parts, ".")
  if (parts[1] == "1") print parts[2]
  else print parts[1]
  exit
}')
case "$java_major" in
  ''|*[!0-9]*)
    echo "Could not determine the installed Java version." >&2
    exit 1
    ;;
esac
if [ "$java_major" -lt 21 ]; then
  echo "Java 21 or newer is required; found Java $java_major." >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required to check backend readiness." >&2
  exit 1
fi

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example. Adjust its local settings if needed."
fi

if [ ! -d frontend/node_modules ]; then
  (cd frontend && npm ci)
fi

docker compose up -d postgres

backend_pid=
frontend_pid=

cleanup() {
  if [ -n "$frontend_pid" ]; then
    kill "$frontend_pid" 2>/dev/null || true
    wait "$frontend_pid" 2>/dev/null || true
  fi
  if [ -n "$backend_pid" ]; then
    kill "$backend_pid" 2>/dev/null || true
    wait "$backend_pid" 2>/dev/null || true
  fi
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

(
  cd "$ROOT_DIR/backend"
  ALGOVISTA_AUTH_LOCAL_GUEST_ENABLED=true sh ./mvnw clean spring-boot:run
) &
backend_pid=$!

echo "Waiting for the backend and database to become ready..."
attempt=0
until curl -fsS http://localhost:8080/api/health 2>/dev/null | grep -q '"database":"UP"'; do
  if ! kill -0 "$backend_pid" 2>/dev/null; then
    wait "$backend_pid" || true
    echo "The backend stopped before becoming ready. Check the Maven output above." >&2
    exit 1
  fi

  attempt=$((attempt + 1))
  if [ "$attempt" -ge 90 ]; then
    echo "Timed out waiting for the backend. Check the Maven output above." >&2
    exit 1
  fi
  sleep 2
done

echo "Checking that the refreshed Dijkstra lessons are loaded..."
if ! curl -fsS http://localhost:8080/api/lessons 2>/dev/null | grep -q '"id":"dijkstra-intro"'; then
  echo "The backend is ready, but the updated Dijkstra lesson catalog is missing." >&2
  echo "Check the Flyway output above, then restart the app." >&2
  exit 1
fi

(
  cd "$ROOT_DIR/frontend"
  VITE_LOCAL_GUEST_ENABLED=true npm run dev -- --host 0.0.0.0
) &
frontend_pid=$!

echo "All nine Dijkstra lessons are ready. Open http://localhost:5173 when the frontend is ready."
wait "$backend_pid" "$frontend_pid"
