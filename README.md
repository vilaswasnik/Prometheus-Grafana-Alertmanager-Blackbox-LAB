# Prometheus, Grafana, Alertmanager, and Blackbox Exporter

A small, self-contained monitoring stack. It runs only these four services; there is no application or external notification integration included.

## Requirements

- Docker Compose, or Podman with a Compose provider
- A unique Grafana admin password

## Start

Clone the repository, enter it, and run:

```bash
./setup.sh
```

The setup script creates a unique Grafana admin password in `.env` on the first run, starts the services with Docker or Podman Compose, and waits for all health endpoints. `.env` is ignored by Git and is not stored in the repository.

You can start the stack manually with Docker Compose instead:

```bash
export GRAFANA_ADMIN_PASSWORD='replace-this-with-a-unique-password'
docker compose up -d
```

For Podman, use `podman compose up -d` if a Compose provider is installed.

All web interfaces bind to localhost:

| Service | URL |
| --- | --- |
| Prometheus | <http://localhost:9090> |
| Grafana | <http://localhost:3000> |
| Alertmanager | <http://localhost:9093> |
| Blackbox Exporter | <http://localhost:9115> |

Sign in to Grafana as `admin` with the password set in `GRAFANA_ADMIN_PASSWORD`. The Prometheus datasource and overview dashboard are provisioned automatically.

## What is monitored

Prometheus scrapes its own metrics, Grafana, Alertmanager, and Blackbox Exporter. Blackbox Exporter probes the Prometheus, Grafana, and Alertmanager health endpoints. Alert rules flag failed scrapes, failed probes, and slow probes. Firing alerts are visible in Alertmanager; no external notification receiver is configured.

## Stop

```bash
docker compose down
```

The Prometheus and Grafana data volumes are retained when the stack is stopped.
