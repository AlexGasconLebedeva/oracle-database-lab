-- scripts/lab5/10-limpieza-invalid.sql — dos cambios de log más para que LGWR escriba en todos los miembros nuevos
-- Se ejecuta como SYSDBA: bash scripts/ops/sysdba.sh <este archivo> <evidencia>
WHENEVER SQLERROR EXIT FAILURE
SET LINESIZE 120 FEEDBACK OFF
COLUMN member FORMAT A44
ALTER SYSTEM SWITCH LOGFILE;
ALTER SYSTEM SWITCH LOGFILE;
SELECT group#, member, status FROM v$logfile ORDER BY group#, member;
EXIT
