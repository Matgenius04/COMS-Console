#!/usr/bin/env bash
# Manage the local Postgres container that the launcher expects.
#
# The backend connects to a hardcoded URL (src-tauri/src/main.rs):
#   postgresql://postgres:password@localhost:5432/quackbox-db
# This script runs a container that matches it exactly.
#
# Usage: bun run db [up|down|reset|psql|logs|status]   (default: up)
#    or: scripts/db.sh [up|down|reset|psql|logs|status]
set -euo pipefail

CONTAINER=quackbox-db
IMAGE=${QUACKBOX_PG_IMAGE:-postgres:17}
VOLUME=quackbox-db-data
PORT=5432
DB_USER=postgres
DB_PASSWORD=password
DB_NAME=quackbox-db

if ! command -v docker >/dev/null 2>&1; then
  echo "docker not found: install Docker Desktop, OrbStack or Colima first" >&2
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "Docker is installed but the daemon isn't running: start it and retry" >&2
  exit 1
fi

exists()  { docker container inspect "$CONTAINER" >/dev/null 2>&1; }
running() { [ "$(docker container inspect -f '{{.State.Running}}' "$CONTAINER" 2>/dev/null)" = "true" ]; }

wait_ready() {
  printf 'Waiting for Postgres'
  # Check over TCP (-h 127.0.0.1): on first boot the image runs a temporary
  # init server on the unix socket only, so this waits for the real server.
  for _ in $(seq 1 30); do
    if docker exec "$CONTAINER" pg_isready -h 127.0.0.1 -U "$DB_USER" -d "$DB_NAME" >/dev/null 2>&1; then
      echo " ready."
      echo "DATABASE_URL=postgresql://$DB_USER:$DB_PASSWORD@localhost:$PORT/$DB_NAME"
      return 0
    fi
    printf '.'
    sleep 1
  done
  echo " timed out. See: $0 logs" >&2
  return 1
}

up() {
  if running; then
    echo "$CONTAINER is already running."
  elif exists; then
    echo "Starting existing $CONTAINER container..."
    docker start "$CONTAINER" >/dev/null
  else
    if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
      echo "Port $PORT is already in use (another Postgres?). Stop it first." >&2
      exit 1
    fi
    echo "Creating $CONTAINER ($IMAGE) on port $PORT..."
    docker run -d \
      --name "$CONTAINER" \
      -e POSTGRES_USER="$DB_USER" \
      -e POSTGRES_PASSWORD="$DB_PASSWORD" \
      -e POSTGRES_DB="$DB_NAME" \
      -p "$PORT:5432" \
      -v "$VOLUME:/var/lib/postgresql/data" \
      "$IMAGE" >/dev/null
  fi
  wait_ready
}

case "${1:-up}" in
  up)     up ;;
  down)   exists && docker stop "$CONTAINER" >/dev/null && echo "Stopped $CONTAINER (data kept)." || echo "$CONTAINER is not running." ;;
  reset)  docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
          docker volume rm "$VOLUME" >/dev/null 2>&1 || true
          echo "Removed $CONTAINER and its data."; up ;;
  psql)   docker exec -it "$CONTAINER" psql -U "$DB_USER" -d "$DB_NAME" ;;
  logs)   docker logs -f "$CONTAINER" ;;
  status) if running; then echo "running"; elif exists; then echo "stopped"; else echo "not created"; fi ;;
  *)      echo "Usage: $0 [up|down|reset|psql|logs|status]" >&2; exit 2 ;;
esac
