#!/usr/bin/env bash
# Pull the latest code and restart RankCV. Safe to run any time; also run nightly by cron.
set -euo pipefail
cd /opt/rankcv
git fetch -q origin main
if [ "${1:-}" = "--force" ] || [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/main)" ] || ! docker compose -f deploy/oracle/docker-compose.yml ps --status running | grep -q app; then
  git reset -q --hard origin/main
  docker compose -f deploy/oracle/docker-compose.yml up -d --build
  docker image prune -f >/dev/null
fi
