#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  COMPOSE=(docker compose)
elif command -v podman >/dev/null 2>&1 && podman compose version >/dev/null 2>&1; then
  COMPOSE=(podman compose)
else
  echo "Error: Docker or Podman with Compose support is required." >&2
  exit 1
fi

if [[ ! -f .env ]] || ! grep -Eq '^GRAFANA_ADMIN_PASSWORD=[^[:space:]]+$' .env; then
  if command -v openssl >/dev/null 2>&1; then
    GRAFANA_ADMIN_PASSWORD="$(openssl rand -base64 32 | tr -d '\n')"
  else
    GRAFANA_ADMIN_PASSWORD="$(od -An -N32 -tx1 /dev/urandom | tr -d ' \n')"
  fi

  printf 'GRAFANA_ADMIN_PASSWORD=%s\n' "$GRAFANA_ADMIN_PASSWORD" > .env
  chmod 600 .env
  echo "Created a unique Grafana admin password in .env"
elif [[ -f .env ]]; then
  chmod 600 .env
fi

echo "Starting the monitoring lab..."
"${COMPOSE[@]}" up -d

if command -v curl >/dev/null 2>&1; then
  echo "Waiting for services..."
  endpoints=(
    "http://127.0.0.1:9090/-/healthy"
    "http://127.0.0.1:3000/api/health"
    "http://127.0.0.1:9093/-/ready"
    "http://127.0.0.1:9115/-/healthy"
  )

  for attempt in $(seq 1 30); do
    ready=0
    for endpoint in "${endpoints[@]}"; do
      if curl --fail --silent --show-error --output /dev/null "$endpoint"; then
        ready=$((ready + 1))
      fi
    done

    if [[ "$ready" -eq "${#endpoints[@]}" ]]; then
      echo "All services are healthy."
      break
    fi

    if [[ "$attempt" -eq 30 ]]; then
      echo "Warning: services did not become healthy within 60 seconds." >&2
      "${COMPOSE[@]}" ps
      exit 1
    fi

    sleep 2
  done
fi

echo
echo "Monitoring lab is ready:"
echo "  Prometheus:          http://localhost:9090"
echo "  Grafana:             http://localhost:3000"
echo "  Alertmanager:        http://localhost:9093"
echo "  Blackbox Exporter:   http://localhost:9115"
echo
echo "Grafana username: admin"
echo "Grafana password: read GRAFANA_ADMIN_PASSWORD from .env"
