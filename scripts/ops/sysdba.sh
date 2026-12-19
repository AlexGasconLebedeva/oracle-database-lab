#!/usr/bin/env bash
# scripts/ops/sysdba.sh — ejecuta un .sql como SYSDBA dentro del contenedor, sin contraseña.
# Autenticación del SO: el usuario oracle del contenedor pertenece al grupo dba, así que "/ as sysdba" entra solo.
# Uso: bash scripts/ops/sysdba.sh <archivo.sql> [archivo-de-evidencia.log]
set -euo pipefail
source scripts/deployment/env/00-config.sh
SQL_FILE="${1:?Uso: sysdba.sh <archivo.sql> [evidencia.log]}"
[ -f "$SQL_FILE" ] || { echo "No existe $SQL_FILE" >&2; exit 2; }
if [ -n "${2:-}" ]; then
  docker exec -i -e NLS_LANG=.AL32UTF8 "$CONT_NAME" sqlplus -s -L / as sysdba < "$SQL_FILE" | tee "$2"
else
  docker exec -i -e NLS_LANG=.AL32UTF8 "$CONT_NAME" sqlplus -s -L / as sysdba < "$SQL_FILE"
fi
