# Lab 4 — Respuestas

Alumno: Alex Gascón · Issue #7 · rama `chore/7-oracle-dba-workflow-i`
Las evidencias están en `docs/bitacora/lab4/evidencia/{script,spool,config}`; las cito por su número y sufijo (`_00-`, `_01-`...).

## Preguntas tipo examen

| P | Respuesta | Justificación |
|---|-----------|---------------|
| P1 | A, D | SHUTDOWN IMMEDIATE hace checkpoint y cierra limpio: los archivos quedan consistentes, no necesitan redo para abrirse y, restaurados, abren con un STARTUP normal. No exige ARCHIVELOG ni RMAN. |
| P2 | B | Sin Enterprise Edition no hay MOVE DATAFILE online: se pone el tablespace OFFLINE, se copia con el SO, se hace RENAME DATAFILE y se pone ONLINE. |
| P3 | A, C | STARTUP_TIME es de la instancia y cambia en cada arranque; CREATED es de la base y no cambia (evidencia 05: arrancada 2026-12-13, creada 2026-10-18). El DBID no cambia al recrear el contenedor. |
| P4 | A, C | En NOMOUNT solo hay SPFILE y memoria: v$parameter responde y se puede recrear el control file. dba_users necesita OPEN; ARCHIVELOG y renombrar SYSTEM necesitan MOUNT. |
| P5 | B | ALTER DATABASE ARCHIVELOG exige la base montada (MOUNT) y no abierta. |
| P6 | B | Con SPFILE, ALTER SYSTEM sin SCOPE equivale a SCOPE=BOTH (memoria y SPFILE). |
| P7 | C | Desde una PDB, PROCESSES no es modificable: ORA-65040 (evidencia 07, apartado 5). |
| P8 | A, C | STARTUP PFILE=... arranca con la copia buena y CREATE SPFILE FROM PFILE repara el SPFILE. |
| P9 | B | MEMORY_TARGET=0 y SGA_TARGET>0 es ASMM; DB_CACHE_SIZE fija solo un mínimo para el buffer cache. |
| P10 | A, D | El área de ordenación y la memoria de sesión en servidor dedicado están en la PGA; shared pool, log buffer y buffer cache están en la SGA. |
| P11 | C | El COMMIT espera a que LGWR escriba el redo; DBWn escribe los bloques después. |
| P12 | B, D | PMON y SMON son obligatorios en toda instancia (ARC0, RECO y CJQ0 son opcionales o dependen de la configuración). |

## Preguntas de comprobación

### Respaldo

**1. ¿Por qué es consistente la copia de la Parte B? ¿Y con la base abierta?**
Antes de copiar, `backup-estado.sh` ejecuta SHUTDOWN IMMEDIATE y hace `docker stop` (evidencia 00, paso 4: "Database closed / dismounted / ORACLE instance shut down"). Con la parada limpia hay un checkpoint, no quedan transacciones a medias y todos los archivos están en el mismo SCN, así que al restaurar no hace falta recuperación con redo. Con la base abierta los datafiles se copiarían mientras DBWn los modifica: la copia sería inconsistente (bloques de instantes distintos) y solo serviría con ARCHIVELOG y recuperación con redo.

**2. ¿Para qué sirven `manifiesto.txt` y `SHA256SUMS`? ¿Qué comprueba `restaurar-estado.sh`?**
El manifiesto dice qué es la copia: etiqueta `lab3-final`, fecha UTC `20261213T150451Z`, contenedor, volumen, imagen, commit de Git (`bd41669`), tipo (copia en frío consistente) y `archivos_fuera_del_volumen=0`. `SHA256SUMS` guarda la suma de los cuatro archivos de la copia. Antes de tocar nada, `restaurar-estado.sh` ejecuta `sha256sum --check` y se detiene si algo no coincide; después muestra el manifiesto y pide escribir el nombre del volumen para confirmar.

**3. RPO y RTO con mis datos.**
Mi copia es del `20261213T150312Z`. El RPO es todo lo hecho después: V003, V002, la cuenta C##OPS_RO y los experimentos de las Partes D a I. Para el RTO no he restaurado todavía (se mide en el Lab 5): como referencia, hacer la copia de 4.866 MB de volumen (580.928.054 bytes comprimidos, 555 MB) tardó unos 99 s hasta el manifiesto (15:03:12 a 15:04:51) y la base estuvo `healthy` unos 10 s después de arrancar (evidencia 00, paso 8). Restaurar será del mismo orden.

### Diagnóstico y correcciones

**4. ¿Dónde creó Oracle los datafiles de V000 y por qué?**
V000 usó rutas relativas (`'academia01.dbf'`) y no hay destino por defecto (`db_create_file_dest` vacío, evidencia 01, apartado 5), así que Oracle los creó en `$ORACLE_HOME/dbs`: `/opt/oracle/product/26ai/dbhomeFree/dbs/academia01.dbf`, etc. (evidencia 01, file# 16 a 20). En mi imagen `dbs` es un enlace simbólico a `/opt/oracle/oradata/dbconfig/FREE/dbs`, dentro del volumen: por eso mi backup dio 0 archivos FUERA (evidencia 00, paso 3) y el diagnóstico los clasifica como "DENTRO del volumen, pero en carpeta no estándar". Habría evitado el problema usar rutas absolutas o fijar `db_create_file_dest`.

**5. ¿Por qué `RENAME DATAFILE` no basta para mover un archivo?**
Solo cambia la ruta que guarda el control file; no copia nada. Hay que poner el tablespace OFFLINE, copiar el archivo con el sistema operativo, hacer el RENAME y poner el tablespace ONLINE (como hace `03-reubicar-datafiles.sh`, evidencia 03). El método online `MOVE DATAFILE` es de Enterprise Edition y no está en Free.

**6. ¿Por qué se crea V003 y no se edita V000? ¿Por qué invalidar la contraseña?**
V000 ya está aplicada y una migración aplicada es historia: el repositorio describe lo que se ejecutó. Borrar la contraseña del archivo no la quita del historial de Git, donde sigue siendo válida; invalidarla sí la inutiliza. V003 convierte los cinco `ADMIN_*` en cuentas de solo esquema (`NO AUTHENTICATION`; evidencia 04, columna `NONE`) y el intento de entrar con la contraseña antigua da `ORA-01017` (evidencia 04b).

**7. ¿Qué demuestra la prueba de persistencia y por qué va después de reubicar?**
Que el contenedor es desechable y la base no: se hizo SHUTDOWN IMMEDIATE, se borró el contenedor (`8347a91ae54c` es el nuevo) y se recreó con `05` v2 reutilizando el volumen sin contraseñas. Después aparecían los mismos cinco TBS_* ONLINE y las mismas tablas por esquema (evidencia 03, apartados 1 y 4), y el puerto 8181 ya no se publicaba. Va después de C.2 porque si los datafiles estuvieran fuera del volumen se habrían perdido con `docker rm`.

### Instancia y arranque

**8. Tres datos de la instancia y tres de la base de datos.**
Instancia (evidencia 05, apartado 1): `INSTANCE_NAME` FREE, `HOST_NAME` 8347a91ae54c (cambia al recrear el contenedor) y `STARTUP_TIME` 2026-12-13 15:15:47. Base de datos (apartado 2): DBID 1518998245 (no cambia nunca), `LOG_MODE` ARCHIVELOG y fecha de creación 2026-10-18; además 16 datafiles (4.004 MB), 3 miembros de redo y 2 control files (apartado 5). La instancia es memoria y procesos y desaparece al apagar; la base son los archivos y permanece.

**9. ¿Qué lee Oracle en NOMOUNT, MOUNT y OPEN?**
NOMOUNT lee el SPFILE y reserva la SGA: v$parameter responde, pero v$database no (control file cerrado) y da `ORA-01507`. MOUNT abre los control files: conoce los 16 datafiles y el modo ARCHIVELOG, pero el diccionario vive en SYSTEM, que sigue cerrado, y `dba_tables` da `ORA-01219`. OPEN abre datafiles y redo y permite todo (evidencia 06, apartados 2 a 4).

**10. ¿Por qué FREEPDB1 se abre sola? ¿Qué haría si no?**
Porque su estado está guardado (SAVE STATE): `dba_pdb_saved_states` muestra `FREEPDB1 FREE OPEN` (evidencia 06, apartado 4). Si no lo hiciera, la PDB quedaría en MOUNTED y las aplicaciones recibirían `ORA-01109`: haría `ALTER PLUGGABLE DATABASE FREEPDB1 OPEN;` y, para que no se repita, `ALTER PLUGGABLE DATABASE FREEPDB1 SAVE STATE;`.

**11. ORA-00800 y ORA-20013 del alert log.**
El `ORA-00800 [Set Priority Failed] [VKTM]/[LGWR]` aparece en cada arranque de mi alert log (evidencia 06, dos veces): es ruido conocido, Oracle intenta subir la prioridad de esos procesos y el contenedor no tiene la capacidad CAP_SYS_NICE; la base funciona. El `ORA-20013` de DBMS_QOPATCH es igualmente ruido conocido (el inventario de parches no se puede leer en una imagen de contenedor), aunque no aparece en mi extracto. Se documentan y se excluyen de las alertas; cualquier otro ORA- se investiga.

### Parámetros

**12. `v$parameter` frente a `v$spparameter` con `db_files`.**
v$parameter da el valor efectivo en la instancia y v$spparameter lo escrito en el SPFILE. En mi evidencia 07 (apartado 3), tras `SCOPE=SPFILE`, `db_files` era 200 en memoria y 300 en el SPFILE (cambio pendiente hasta el reinicio); tras `RESET` seguía en 200 y en el SPFILE "(no especificado)".

**13. ¿Qué hace `SCOPE=BOTH` y cuál es el SCOPE por defecto con SPFILE?**
Cambia el valor en memoria y lo escribe en el SPFILE: efecto inmediato y sobrevive al reinicio. En evidencia 07 (apartado 2), `open_cursors` pasó a 500 en memoria y SPFILE con el comentario "Lab4: prueba SCOPE=BOTH". Con SPFILE, el SCOPE por defecto es BOTH (y MEMORY si se arrancó con PFILE).

**14. ¿Por qué PROCESSES rechaza el cambio en memoria si `v$parameter` dice IMMEDIATE?**
`ISSYS_MODIFIABLE` es solo metadata: PROCESSES dimensiona estructuras de la SGA que se reservan al arrancar. Mi evidencia 07 (apartado 4) da `ORA-02097` y `ORA-02095` con `SCOPE=MEMORY`. En la práctica, y en el examen, es estático: `SCOPE=SPFILE` y reiniciar.

**15. ¿Para qué versionar el PFILE? ¿Qué es configuration drift?**
El PFILE es una copia legible del SPFILE (evidencia `config/initFREE_lab4.ora`, 32 líneas, y `initFREE_lab4_memoria.ora`, 122): con `git diff` se ven los cambios de configuración y sirve de recuperación si un SPFILE mal editado impide arrancar (`STARTUP PFILE=...` y `CREATE SPFILE FROM PFILE`). Configuration drift es la deriva silenciosa de la configuración respecto de lo documentado; un PFILE versionado la hace visible.

### Memoria y procesos

**16. Modelo de memoria de mi instancia.**
ASMM (gestión automática de la memoria compartida). Lo demuestran tres parámetros (evidencia 08, apartado 1): `memory_size` = 0 y `memory_target` = 0 (no hay AMM) y `sga_target` = 1536M, con `sga_max_size` = 1536M. La PGA se gestiona aparte con `pga_aggregate_target` = 512M (límite duro `pga_aggregate_limit` 2G). `db_cache_size` = 0 no es "sin caché": es "sin mínimo fijado, que ASMM reparta".

**17. Cifras del experimento de caché.**
`ACA_ESTUDIANTES` ocupa 244 bloques (evidencia 08, apartado 1). Ronda 1, caché fría: 247 lecturas lógicas y 245 físicas (244 de datos y la cabecera del segmento). Ronda 2, caché caliente: 247 lógicas y 0 físicas, y `v$bh` muestra 245 bloques en caché. Las lógicas son iguales porque toda lectura física termina siendo lógica (el bloque se trae a la caché y se lee desde ahí). Tasa de acierto de la ronda 2: 1 − 0/247 = 100 %; la de la ronda 1, 1 − 245/247 ≈ 0,8 %. En una primera ejecución, la sentencia aún no estaba analizada y salió 461 lógicas y 273 físicas: el análisis (hard parse) lee bloques del diccionario y cuenta en las estadísticas de la sesión.

**18. ¿Por qué no se suma el RSS de los procesos?**
Cada proceso de background muestra unos 80 a 255 MB de RSS (evidencia 09, `procesos-so`), pero esa cifra incluye la SGA compartida, que se cuenta en cada proceso. Sumar los 59 procesos daría varios GB en un contenedor que usa 1,18 GiB (`docker stats`, evidencia 05). La memoria real sale de v$sga (1.603.452.272 bytes, igual que el STARTUP de la evidencia 06) y v$pgastat.

**19. SPID de LGWR frente a PID de `/proc`; ¿por qué `docker top` da otro número?**
El SPID de LGWR en v$process es 1481 (evidencia 09, `procesos`) y en `/proc` del contenedor el proceso `db_lgwr_FREE` tiene PID 1481 (evidencia 09, `procesos-so`). `docker top` muestra los PID del anfitrión (p. ej. 34162 para DBW0, evidencia 05) porque son espacios de nombres de PID distintos: el mismo proceso visto desde fuera y desde dentro del contenedor.

**20. PMON y SMON.**
PMON limpia procesos caídos: deshace su transacción y libera sus bloqueos; ejemplo: se apaga el portátil de un usuario en mitad de un UPDATE y PMON libera las filas. SMON hace la recuperación de la instancia al arrancar y limpia segmentos temporales; ejemplo: tras un arranque tras parada no limpia, el alert log muestra "Crash Recovery excluding pdb ... cleanly closed" (evidencia 06).

### Seguridad y trabajo profesional

**21. ¿Por qué C##OPS_RO y no SYSTEM? ¿Qué no puede hacer?**
Por mínimo privilegio: para mirar no hace falta poder romper. C##OPS_RO es un usuario común con `CREATE SESSION`, `SET CONTAINER` y `SELECT_CATALOG_ROLE` (evidencia 02): lee el diccionario y las vistas V$ de todos los contenedores, pero no puede modificar datos, crear ni borrar objetos, ni arrancar ni parar la base. SYSTEM es administrador y un error de consulta podría tener consecuencias.

**22. ¿Qué dos vías de exposición de contraseñas corrige el laboratorio?**
(1) `sys/<contraseña>` en la línea de comandos de `08-aplicar-migraciones.sh`, visible con `ps` y en los eventos de Docker: la v2 usa `/ as sysdba` (autenticación del sistema operativo). (2) Las contraseñas literales de los cinco propietarios de esquema en V000, que quedan en el historial de Git: V003 las invalida con `NO AUTHENTICATION`. Además, `05` v2 ya no pasa contraseñas al contenedor cuando el volumen tiene una base, y `ro.sh` envía la de C##OPS_RO por la entrada estándar.

## Observaciones del entorno

- En mi imagen, `$ORACLE_HOME/dbs` es un enlace al volumen: el defecto 1 del Lab 3 (archivos fuera del volumen) no se manifestó como pérdida, pero los datafiles estaban en una carpeta no estándar y con rutas relativas; se corrigieron igualmente (evidencias 01 y 03).
- `sysdba.sh` y `marca.sql` no venían con código en el enunciado y los escribí a partir de lo que el documento dice que hacen. `sysdba.sh` pasa `NLS_LANG=.AL32UTF8` para que las tildes del DBMS_OUTPUT salgan bien.
- El Lab 3 sigue sin fusionar (PR #6 pendiente de revisión), así que esta rama parte de `chore/3-install-oracle-environment`.
