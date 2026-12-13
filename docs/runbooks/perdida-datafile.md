# Runbook: pérdida de un datafile de negocio (TBS_ACADEMIA, PDB FREEPDB1)

**Para quién:** quien está de guardia y no ha hecho el Lab 5. **Duración medida:** 12 s de reparación (simulacro D).

## Síntoma
- Las consultas a la PDB fallan con `ORA-01116` (no se puede abrir el archivo), `ORA-01110` (qué archivo: n.º 16,
  `.../FREEPDB1/academia01.dbf`) y `ORA-27041` (causa en el SO: `No such file or directory`).
- Si aparece `ORA-63999` en el alert log, Oracle ha **cerrado la PDB** para protegerla (camino B). Si no, la PDB sigue abierta (camino A).

## Comprobaciones previas (no cambian nada)
1. ¿Modo ARCHIVELOG? `SELECT log_mode FROM v$database;` Debe ser `ARCHIVELOG`; sin él solo vale restaurar la copia entera y se pierde lo posterior.
2. ¿Hay copia del archivo? `rman target /` → `LIST BACKUP OF DATAFILE 16;`
3. ¿Estado de la PDB? `SELECT name, open_mode FROM v$pdbs;`

## Camino A: la PDB sigue abierta (`READ WRITE`)
```
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER DATABASE DATAFILE 16 OFFLINE;
```
```
rman target /
RESTORE DATAFILE 16;
RECOVER DATAFILE 16;
```

mkdir -p docs/runbooks && cat > docs/runbooks/perdida-datafile.md <<'EOF'
# Runbook: pérdida de un datafile de negocio (TBS_ACADEMIA, PDB FREEPDB1)

Para quién: quien está de guardia y no ha hecho el Lab 5. Duración medida: 12 s de reparación (simulacro D).

## Síntoma
- Las consultas a la PDB fallan con ORA-01116 (no se puede abrir el archivo), ORA-01110 (qué archivo: n.º 16, academia01.dbf) y ORA-27041 (causa en el SO: No such file or directory).
- Si aparece ORA-63999 en el alert log, Oracle ha cerrado la PDB para protegerla (camino B). Si no, la PDB sigue abierta (camino A).

## Comprobaciones previas (no cambian nada)
1. ¿Modo ARCHIVELOG? SELECT log_mode FROM v$database; debe ser ARCHIVELOG. Sin él solo vale restaurar la copia entera y se pierde lo posterior.
2. ¿Hay copia del archivo? En rman target /: LIST BACKUP OF DATAFILE 16;
3. ¿Estado de la PDB? SELECT name, open_mode FROM v$pdbs;

## Camino A: la PDB sigue abierta (READ WRITE)
    ALTER SESSION SET CONTAINER = FREEPDB1;
    ALTER DATABASE DATAFILE 16 OFFLINE;
    (en rman target /)  RESTORE DATAFILE 16;  RECOVER DATAFILE 16;
    ALTER DATABASE DATAFILE 16 ONLINE;

## Camino B: Oracle cerró la PDB (MOUNTED, ORA-63999)
Esperar a que v$pdbs muestre MOUNTED (no restaurar con la PDB cerrándose). Después:
    (en rman target /)  RESTORE DATAFILE 16;  RECOVER DATAFILE 16;
    ALTER SESSION SET CONTAINER = FREEPDB1;
    ALTER DATABASE DATAFILE 16 ONLINE;
    ALTER PLUGGABLE DATABASE FREEPDB1 OPEN;

## Cómo verificar que funcionó
- SELECT name, open_mode FROM v$pdbs; debe dar FREEPDB1 READ WRITE.
- Fila de control: SELECT estado FROM admin_academia.aca_estudiantes WHERE estudiante_id = 104; si el cambio posterior a la copia sigue ahí, RECOVER aplicó el redo archivado (RPO = 0).
- SELECT COUNT(*) FROM admin_academia.aca_estudiantes; debe dar 20000.

## Qué no hacer
- No borrar archivos de la FRA con rm: usar RMAN (DELETE), o Oracle no se entera.
- Si el archivo perdido fuera de SYSTEM o del undo de la raíz, la CDB no puede seguir abierta: otro procedimiento (montar y recuperar con la base cerrada).

## A quién avisar
Responsable de la aplicación de Academia (en el camino B toda la PDB estuvo inaccesible) y responsable de copias, para revisar por qué faltaba el archivo.
