#!/usr/bin/env bash
# Flujo diario del Plan Vive: scrape -> ingesta CDC -> informe.
# Pensado para un cron diario. Usa proxies.txt si existe; si no, 1 IP directa (~3-4 h).
set -euo pipefail
cd "$(dirname "$0")"

echo "[planvive] $(date '+%F %T') — scraping snapshot de hoy…"
if [ -f proxies.txt ]; then
  python3 planvive.py --proxy-file proxies.txt --rotating-gateway --workers 24 --per-proxy-interval 0.06
else
  python3 planvive.py --workers 2 --per-proxy-interval 1.0
fi

echo "[planvive] ingiriendo cambios en la BD (CDC)…"
python3 ingest.py

echo "[planvive] regenerando dashboard…"
python3 dashboard.py

echo "[planvive] hecho -> output/dashboard.html  ·  planvive.db actualizada"
