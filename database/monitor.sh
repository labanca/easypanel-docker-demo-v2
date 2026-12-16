#!/bin/sh
set -eu
INTERVAL="${MONITOR_INTERVAL:-30}"
echo "[MONITOR] Monitor do PostgreSQL iniciado. Intervalo: ${INTERVAL}s."
until pg_isready -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" >/dev/null 2>&1; do
  echo "[MONITOR] Aguardando PostgreSQL ficar pronto..."
  sleep 2
done
echo "[MONITOR] PostgreSQL pronto. Iniciando monitoramento."
while true; do
  RESULT="$(psql -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" -X -A -t -F '|' -c "SELECT (SELECT COUNT(*) FROM demo_records), (SELECT COUNT(*) FROM pg_stat_activity WHERE datname = current_database() AND state = 'active' AND pid <> pg_backend_pid()), now();" 2>/dev/null || true)"
  if [ -n "$RESULT" ]; then
    IFS='|' read -r ROW_COUNT CONNECTIONS CHECKED_AT <<EOF
$RESULT
EOF
    echo "[DB-HEALTH] database=${POSTGRES_DB} rows=${ROW_COUNT} active_connections=${CONNECTIONS} checked_at=${CHECKED_AT}"
  else
    echo "[DB-HEALTH] Não foi possível consultar métricas nesta verificação."
  fi
  sleep "$INTERVAL"
done
