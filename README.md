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
2. Create the public organization, without which Grafana does not start:

   ```sh
   docker compose run -d --name grafana-setup -e GF_PATHS_PROVISIONING=/tmp grafana
   sleep 30
   docker exec grafana-setup sh -c 'curl -s -u "admin:$GF_SECURITY_ADMIN_PASSWORD" -H "Content-Type: application/json" -d "{\"name\":\"Public\"}" http://127.0.0.1:3000/api/orgs'
   docker rm -f grafana-setup
   ```

3. Let Grafana read the database of the chat, for the Chat usage dashboard. Put the same password and the name of the database in `.env`:

   ```sh
   (printf '%s\n' "\\set password '$PASSWORD'"; cat postgres/chat-role.sql) |
     docker exec -i finki-hub-chat-bot-db-1 sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
   ```

4. Run `docker compose up -d`. The network of the chat (`finki_stack`) has to exist.
5. Point the reverse proxy for `grafana.finki-hub.com` to `127.0.0.1:3002`.

All ports listen on `127.0.0.1` only.

## Access

- The accounts in `ADMIN_EMAILS` see everything after logging in with Google. The `admin` user with a password works too.
- Every other Google account only gets into the public organization, with the dashboards in `grafana/dashboards-public`. It has no logs, and `vmauth/config.yaml` lists the metrics it can query.
- Never add the `Chat database`, `Logs` or `Metrics` data source to the public organization: a viewer can send any query to a data source.

## Changes

- Dashboards: `grafana/dashboards`. Grafana loads changes by itself. `overview.json` is the home page.
- Alerts: `grafana/provisioning/alerting`. Run `docker compose restart grafana` after a change. The Discord message shows the `summary` and `check` of a rule and links to its `dashboard`.
- Websites: Uptime Kuma checks them and sends its own alerts. A website added there shows up in Grafana by itself.
- Collection: `alloy/config.alloy`. Run `docker compose restart alloy` after a change.

## Notes

- Alloy can read the whole file system and has the Docker socket, so treat it as root on the server.
- The containers that FINKI Hub Shell starts for its users (`lab-*`) are left out of the metrics and the logs.
- Email addresses in logs are replaced with `<email>`. Health checks are not stored.
- Only containers from a Compose project are logged, so the output of a container started by hand is not stored.
- The server with the GPU is measured through `/metrics` of the GPU API, once a minute.
- The imports on the Jobs dashboard come from the log of `directus-watch` (`deploy/alerts.py` in finki-hub/data). So do the alerts for late imports, old data behind the thesis and timetables APIs, `courses.json` and failed data operations. The script itself posts to Discord only what someone has to fix by hand, such as names that match nothing.
- The Chat usage dashboard reads the database of the chat with a role that cannot see names, email addresses or messages. After restoring that database on a new server, run `postgres/chat-role.sql` again.
- The Traffic dashboard needs the request log of Caddy, which leaves out addresses, headers and query strings.
- Grafana stores in Loki when an alert fired and ended. The Alert history on the Overview dashboard shows it. Uptime Kuma's alerts are not in it.
- VictoriaMetrics stops storing data when the disk has less than 5 GB free.
- Removing or renaming a container on purpose triggers "Container is down" for up to an hour.
- Turning off a scraper on purpose triggers "Scraper has stopped" for up to a week, unless you silence it.
- If the whole server is down, no alert is sent.

## License

This project is licensed under the terms of the MIT license.
