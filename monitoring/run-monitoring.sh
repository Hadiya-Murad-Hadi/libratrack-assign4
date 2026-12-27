#!/bin/bash
# Starts the monitoring containers on the master. Usage: sudo bash run-monitoring.sh
set -euo pipefail
cd "$(dirname "$0")"
DIR=$(pwd)
SECRETS=/opt/monitoring-secrets

docker network inspect monitoring >/dev/null 2>&1 || docker network create monitoring
docker volume create prometheus-data >/dev/null
docker volume create grafana-data >/dev/null
docker rm -f prometheus alertmanager blackbox grafana >/dev/null 2>&1 || true

docker run -d --name blackbox --network monitoring --restart unless-stopped \
  prom/blackbox-exporter:latest

docker run -d --name alertmanager --network monitoring --restart unless-stopped \
  -v "$DIR/alertmanager.yml:/etc/alertmanager/alertmanager.yml:ro" \
  -v "$SECRETS/gmail_app_password:/etc/alertmanager/gmail_app_password:ro" \
  prom/alertmanager:latest

docker run -d --name prometheus --network monitoring --restart unless-stopped \
  -p 9090:9090 \
  -v "$DIR/prometheus.yml:/etc/prometheus/prometheus.yml:ro" \
  -v "$DIR/alerts.yml:/etc/prometheus/alerts.yml:ro" \
  -v prometheus-data:/prometheus \
  prom/prometheus:latest

docker run -d --name grafana --network monitoring --restart unless-stopped \
  -p 3000:3000 \
  -e GF_SECURITY_ADMIN_PASSWORD__FILE=/run/secrets/grafana_admin \
  -v "$SECRETS/grafana_admin:/run/secrets/grafana_admin:ro" \
  -v "$DIR/grafana/provisioning:/etc/grafana/provisioning:ro" \
  -v "$DIR/grafana/dashboards:/var/lib/grafana-dashboards:ro" \
  -v grafana-data:/var/lib/grafana \
  grafana/grafana:latest
