-- scripts/lab5/11-fra-llena-forzada.sql — variante de 11-fra-llena.sql con la FRA a 1 MB
-- Motivo: en este equipo cada archivado pesa < 1 MB y con 2 MB la FRA no llegó a llenarse (ver 11-fra-llena.script.log).
-- Se ejecuta como SYSDBA: bash scripts/ops/sysdba.sh <este archivo> <evidencia>. El límite solo vive en memoria.
WHENEVER SQLERROR CONTINUE
SET LINESIZE 160 PAGESIZE 100 FEEDBACK OFF
COLUMN name FORMAT A30
COLUMN message_text FORMAT A100
PROMPT ===== 1. FRA al 1 MB (solo memoria): ya está por encima del límite =====
ALTER SYSTEM SET db_recovery_file_dest_size = 1M SCOPE = MEMORY;
SELECT name, ROUND(space_limit / 1048576) AS limite_mb, ROUND(space_used / 1048576, 1) AS usado_mb FROM v$recovery_file_dest;
PROMPT ===== 2. Generar redo y pedir que se archive =====
ALTER SESSION SET CONTAINER = FREEPDB1;
UPDATE admin_academia.aca_estudiantes SET estado = estado;
COMMIT;
ALTER SESSION SET CONTAINER = CDB$ROOT;
ALTER SYSTEM ARCHIVE LOG CURRENT;
PROMPT ===== 3. Lo que ve el DBA de guardia =====
SELECT group#, sequence#, archived, status FROM v$log ORDER BY group#;
SELECT TO_CHAR(originating_timestamp, 'HH24:MI:SS') AS hora, SUBSTR(REGEXP_SUBSTR(message_text, 'ORA-[0-9]+[^' || CHR(10) || ']*'), 1, 100) AS message_text
  FROM v$diag_alert_ext
 WHERE originating_timestamp > SYSTIMESTAMP - INTERVAL '5' MINUTE
   AND (message_text LIKE '%ORA-19809%' OR message_text LIKE '%ORA-19815%' OR message_text LIKE '%ORA-16038%' OR message_text LIKE '%ORA-00257%')
 ORDER BY originating_timestamp FETCH FIRST 6 ROWS ONLY;
PROMPT ===== 4. Solución inmediata: devolver espacio a la FRA. ARCn reintenta solo =====
ALTER SYSTEM SET db_recovery_file_dest_size = 4G SCOPE = MEMORY;
ALTER SYSTEM ARCHIVE LOG CURRENT;
SELECT group#, sequence#, archived, status FROM v$log ORDER BY group#;
SELECT name, ROUND(space_limit / 1048576) AS limite_mb, ROUND(space_used / 1048576, 1) AS usado_mb FROM v$recovery_file_dest;
EXIT
