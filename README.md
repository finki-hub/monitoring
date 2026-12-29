# FINKI Hub / Monitoring

Metrics, logs and alerts for the server that runs FINKI Hub.

| Service | Purpose | Kept for |
| --- | --- | --- |
| [Alloy](https://grafana.com/docs/alloy/latest/) | Collects metrics and logs from the server and its containers | |
| [VictoriaMetrics](https://docs.victoriametrics.com/) | Stores the metrics | 90 days |
| [Loki](https://grafana.com/docs/loki/latest/) | Stores the logs | 14 days |
| [Grafana](https://grafana.com/docs/grafana/latest/) | Shows dashboards and sends alerts to Discord | |

## Setup

1. Copy `.env.example` to `.env` and fill it in.
2. Run `docker compose up -d`.
3. Point the reverse proxy for `grafana.finki-hub.com` to `127.0.0.1:3002`.

All ports listen on `127.0.0.1` only.

## Changes

- Dashboards: `grafana/dashboards`. Grafana loads changes by itself. `overview.json` is the home page.
- Alerts: `grafana/provisioning/alerting`. Run `docker compose restart grafana` after a change.
- Collection: `alloy/config.alloy`. Run `docker compose restart alloy` after a change.

## Notes

- Alloy can read the whole file system and has the Docker socket, so treat it as root on the server.
- The containers that FINKI Hub Shell starts for its users (`lab-*`) are left out of the metrics and the logs.
- Email addresses in logs are replaced with `<email>`. Health checks are not stored.
- VictoriaMetrics stops storing data when the disk has less than 5 GB free.
- Removing or renaming a container on purpose triggers "Container is down" for up to an hour.
- If the whole server is down, no alert is sent.

## License

This project is licensed under the terms of the MIT license.
