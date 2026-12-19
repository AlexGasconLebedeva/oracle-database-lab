#!/usr/bin/env bash
# scripts/deployment/env/08-aplicar-migraciones.sh — versión 3 (Lab 5)
# Aplica las migraciones indicadas, en orden, como SYSDBA con autenticación del SO (sin contraseña).
# Variables opcionales (por defecto, el comportamiento del Lab 4):
#   MIG_EVID  carpeta donde se guarda el spool   (por defecto docs/bitacora/lab4/evidencia/spool)
#   MIG_PARTE número de evidencia del nombre      (por defecto 04)
# Uso: [MIG_EVID=... MIG_PARTE=01] bash scripts/deployment/env/08-aplicar-migraciones.sh V004__banco_tiendasur
set -euo pipefail
source scripts/deployment/env/00-config.sh
[ $# -ge 1 ] || { echo "Uso: $0 <migración> [migración...] (nombre sin .sql)"; exit 2; }
DEST="${MIG_EVID:-docs/bitacora/lab4/evidencia/spool}"
PARTE="${MIG_PARTE:-04}"
mkdir -p "$DEST"
for MIG in "$@"; do
  FILE="database/migrations/$MIG.sql"
  [ -f "$FILE" ] || { echo "ERROR: no existe $FILE"; exit 2; }
  LOG="$DEST/$(ts)_${PARTE}-$MIG.spool.log"
  echo ">> Aplicando $MIG"
  if ! docker exec -i -e NLS_LANG=.AL32UTF8 "$CONT_NAME" sqlplus -s -L / as sysdba < "$FILE" | tee "$LOG"; then
    echo "ERROR en $MIG: revisa $LOG antes de continuar"
    exit 1
  fi
done
echo ">> Migraciones aplicadas. Evidencias en $DEST/"
