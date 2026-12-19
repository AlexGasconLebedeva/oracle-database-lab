# Lab 5 · Oracle DBA Workflow II — Respuestas

Todas las cifras salen de mis evidencias en docs/bitacora/lab5/evidencia/.

## 1. Preguntas de comprobación

**Parte H (antes de la durabilidad)**
- Búsqueda por PK = 4 lecturas: 3 bloques del índice (raíz, rama, hoja) más 1 bloque de la tabla (prueba_pk: 4 lecturas lógicas).
- IX_PED_CLIENTE pierde frente a la tabla al 1 %: su clustering factor es 999 041 (casi las 1 000 000 filas), así que cada fila vive en un bloque distinto. El 1 % son unas 10 000 filas, es decir ~10 000 visitas a bloques, más que leer los ~5 200 de la tabla de un tirón (el CF de PK/fecha, 5 220, es el tamaño de la tabla). Punto de equilibrio medido: ~0,53 %.
- Q3 no usaba índice porque ninguno de los existentes servía a su filtro. Con el índice cubriente de V005 (IX_PED_CLI_FEC_CUB) pasó de 5 232 a 106 lecturas lógicas.
- Coste de un índice en INSERT: 10,2 bloques/fila antes de V005 y 12,1 después. La propuesta del compañero llegaba a 20,2 y se rechazó.
- La cola leía 253 bloques para una fila porque borrar por un extremo deja hojas vacías que el recorrido sigue visitando. IX_COLA degradado: 425 hojas, 224 vacías. COALESCE lo dejó en 201 hojas.

**Parte I (SCN)**
- PDB$SEED no avanza de SCN de checkpoint porque está en solo lectura.
- ACTUAL_REDO_BLKS es el redo generado por las cargas de TiendaSur y las pruebas de las Partes B a H que aún no está cubierto por un checkpoint. Con una carga diez veces mayor, el MTTR estimado crecería. Lo acota FAST_START_MTTR_TARGET (en mi entorno vale 0, sin objetivo: Oracle solo estima).

**Parte J (control files)**
- La instancia se detiene en MOUNT, porque ahí es donde Oracle lee los control files (ORA-00205 / ORA-00202 sobre control03.ctl).
- Basta copiar otra copia sana porque las tres son idénticas. Con la base abierta no se puede: Oracle las escribe continuamente.
- Si se perdieran las tres: RESTORE CONTROLFILE FROM AUTOBACKUP de RMAN, recuperar y abrir con RESETLOGS, o usar el script CREATE CONTROLFILE (controlfile_lab5.trc de la Parte J).

**Parte L (ARCHIVELOG)**
- Aparecen ARC0-ARC3 porque ahora la base está en ARCHIVELOG. En NOARCHIVELOG (Lab 4) no hay archivado y no se arrancan.
- Escenario FRA llena: el script original (2 MB) no la llenaba porque cada log archivado pesa menos de 1 MB. Con 1 MB (script 11-fra-llena-forzada.sql, desviación declarada) salieron ORA-16038, ORA-19809 y ORA-19815 y las sesiones se pararon. Se restauró la FRA a 4 GB.

**Parte M (undo y lectura consistente)**
- B ve ACTIVO aunque A ya cambió el bloque a EGRESADO: Oracle reconstruye la versión anterior del bloque con el undo de A.
- B no puede bloquear la fila (ORA-00054) porque dos escritores sobre la misma fila sí se bloquean; leer no bloquea.
- El flashback funciona sobre un cambio confirmado porque el undo sigue guardado. Lo limita UNDO_RETENTION.
- Cifras de undo: INSERT 140 bloques, UPDATE 71, DELETE 427.

**Parte N (WAL)**
- Tras el COMMIT, BLOQUES_DBWN = 0 con 231 bloques sucios en memoria. La garantía está en el redo: LGWR escribió 1 779 KB. El CHECKPOINT movió 349 bloques con DBWn y solo 8 KB de redo.
- DBWn escribe más bloques (349) que los sucios de la tabla (231) porque el UPDATE también ensucia bloques de undo y las cifras son de toda la instancia.
- El UPDATE sin cambio de valor genera redo igualmente: cada una de las 20 000 filas produce su registro de redo y de undo aunque el valor no cambie.

**Parte O.D (datafile perdido)**
- ORA-01110 identifica el archivo.
- ORA-01113 dice que necesita recuperación de medios.
- ORA-63999 indica que Oracle cerró la PDB; la causa en el sistema operativo la da el ORA-27xxx que lo acompaña.
- Mi camino fue el de la PDB cerrada (FREEPDB1 en MOUNTED), reparado con RESTORE y RECOVER.
- La fila 104 aparece EGRESADO aunque la copia es anterior: RECOVER aplicó el redo archivado posterior a la copia.
- RTO de C (toda la base) 144 s frente a 12 s de D (un archivo).
- RPO: C perdió lo ocurrido en 1 s entre copia y fallo; D perdió 0.

**Parte P (runbook de salud)**
- ORA-63999, ORA-01110 y ORA-01113: efecto de mi simulacro D.
- ORA-00202 y ORA-205: efecto del simulacro B.
- ORA-00800 (Set Priority Failed): ruido conocido de Docker, ya clasificado en el Lab 4.
- Ninguno es un incidente real.
- 19 cambios de log en la hora de las 16 h: las cargas B a H con grupos de redo de 20 MB y los cambios forzados. En producción indicaría redo pequeño o carga alta.
- Si el bloque 7 (copias RMAN) saliera vacío en producción, haría una copia completa hoy mismo y programaría las siguientes.

## 2. RTO / RPO de los cuatro simulacros

| Simulacro | Fallo | RTO | RPO |
|---|---|---|---|
| A | Caída de la instancia | Un STARTUP; recuperación automática (29 KB de redo) | 0 para lo confirmado |
| B | Pérdida de control03.ctl | Copiar una copia sana y reabrir (no medido) | 0 |
| C | DROP TABLE PURGE + restauración completa | 144 s | 1 s |
| D | Pérdida de academia01.dbf | 12 s (13 s desde el fallo) | 0 |

## 3. Retrospectiva sin culpables

**Qué sorprendió**
- La recuperación de instancia fue automática y rápida: solo 29 KB de redo y 49 bloques.
- ORA-63999: perder un archivo cerró toda FREEPDB1, no solo su tablespace.
- El escenario de FRA llena con 2 MB no se reprodujo, porque cada log archivado pesa menos de 1 MB.

**Qué cambiaría**
- Programar copias RMAN y vigilar la FRA con el runbook de salud.
- Incluir el grant de V$DIAG_ALERT_EXT en el setup de C##OPS_RO desde el Lab 4.
- Cronometrar también el simulacro B.
- Probar las restauraciones con regularidad: el RTO crece con el tamaño de la base.

## 4. Simulacro de examen 1Z0-182

| Pregunta | Respuesta | Parte | Justificación |
|---|---|---|---|
| S1 | B | E | Un CF cercano al número de filas implica casi un bloque de tabla distinto por fila (CF de IX_PED_CLIENTE: 999 041). |
| S2 | A, C | F | Un índice basado en función o reescribir el predicado sin función sobre la columna lo hacen sargable. |
| S3 | B | F | Oracle aplica TO_NUMBER a la columna y el índice está sobre la columna sin convertir. |
| S4 | B | D | Bitmap en baja cardinalidad con carga nocturna y consulta de día (Q14: 4073 a 528 lecturas). |
| S5 | B | D | INDEX SKIP SCAN cuando la primera columna tiene pocos valores distintos (teoría, no medido). |
| S6 | B | G | INVISIBLE permite probar sin el índice y volver atrás al instante. |
| S7 | A, C | H | COALESCE y SHRINK SPACE compactan hojas sin bloquear la tabla (IX_COLA: 425 a 201 hojas). |
| S8 | B | D | La clave invertida reparte las inserciones pero impide los rangos. |
| S9 | C | G | Un UPDATE de una columna sin índice no toca ningún índice. |
| S10 | B | C | La altura depende del fan-out de las ramas, que depende del tamaño de la clave. |
| S11 | A, C | D | Las filas viven en el índice de la PK, sin segmento de tabla aparte (IOT 3 lecturas vs heap 4). |
| S12 | B | I | Oracle compara el SCN de checkpoint del control file con el de la cabecera del datafile. |
| S13 | C | I | CKPT registra el checkpoint en el control file y en las cabeceras. |
| S14 | B, E | Lab 4 E | En NOMOUNT solo se leen v$instance y v$parameter; v$database, v$logfile y dba_users necesitan MOUNT u OPEN. |
| S15 | B | L | Se activa en MOUNT: SHUTDOWN IMMEDIATE, STARTUP MOUNT, ALTER DATABASE ARCHIVELOG, OPEN. |
| S16 | B | K | Un grupo INACTIVE ya archivado se recrea con CLEAR LOGFILE GROUP (lo hice con redo02b.log). |
| S17 | A, C | M | El undo da lectura consistente y flashback AS OF (paso 6 de la Parte M). |
| S18 | B | M | Los bloques de undo también son datos protegidos por redo (INSERT 140 bloques de undo). |
| S19 | A | N | Tras COMMIT solo está garantizado el redo en el log online (0 bloques DBWn, 1 779 KB de redo). |
| S20 | A | I | Un MTTR menor obliga a checkpoints incrementales más frecuentes y acorta la recuperación. |
| S21 | B | L | ARCn no puede archivar con la FRA llena (ORA-16038, ORA-19809, ORA-19815). |
| S22 | B | O.D | Primero se pone el datafile OFFLINE para mantener el resto del servicio (teoría; mi PDB se cerró con ORA-63999). |
| S23 | B | O | SYSTEM no se puede poner offline: cerrar, montar, restaurar, recuperar y abrir (teoría, no probado). |
| S24 | B | L | Sin ARCHIVELOG solo vale una copia en frío y se pierde lo posterior (Lab 4 era NOARCHIVELOG). |
| S25 | B, D | M | Más UNDO_RETENTION y tamaño de undo, y RETENTION GUARANTEE si es crítica. |
| S26 | A | L | V$RECOVERY_AREA_USAGE da el uso de la FRA por tipo de archivo. |

Aciertos esperados: 26 de 26. Las preguntas marcadas como teoría (S5, S22, S23) no las comprobé con mis propias manos.
