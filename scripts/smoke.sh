#!/usr/bin/env bash
# Builds and starts the full stack, exercises the API once, then stops it and drops its data.
set -euo pipefail

base="http://localhost:${APP_PORT:-8080}"

docker compose up -d --build --wait
trap 'docker compose down -v' EXIT

curl -fsS "$base/actuator/health" | grep -q '"status":"UP"'
curl -fsS -X POST "$base/api/items" -H 'Content-Type: application/json' -d '{"name":"smoke"}' >/dev/null
curl -fsS "$base/api/items" | grep -q '"name":"smoke"'
curl -fsS "$base/v3/api-docs" >/dev/null

echo "smoke test passed: health, create, list and OpenAPI all respond"
