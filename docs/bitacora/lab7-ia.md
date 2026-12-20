He leído la política de uso de IA de la asignatura.

# Declaración de uso de IA · Lab 7 · E006

## Entrada 1
- **Herramienta:** Claude (chat)
- **Prompt (literal, copiado tal cual):**
```text
Ok, bueno vamos con la practica 7 entonces
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
```bash
mv docs/bitacora/lab6/evidencia/script/20261214T111240Z_09-verificacion-final.script.log ~/lab6-logs-descartados/
mv docs/bitacora/lab6/evidencia/script/20261219T120838Z_09-verificacion-final.script.log ~/lab6-logs-descartados/
```
- **Dónde lo usé (parte, script o pregunta):** Parte A, pasos A.1 a A.4
- **Propósito (para qué lo necesitaba):** Utilicé Claude para entender las instrucciones del Lab 7 y las salidas de los comandos, y para que me guiara en la ejecución de cada paso.
- **Qué hace (con mis palabras; línea a línea si es SQL corto):** Primero se movieron dos logs antiguos fuera del repositorio para evitar incluirlos en el primer commit. Después, `instalar.sh` comprobó que el entorno estuviera preparado y creó los alias necesarios. Por último, se hizo una copia completa del volumen con la base detenida y se volvió a arrancar, dejando un respaldo al que regresar si algo fallaba.
- **Evidencia de ejecución (archivo de docs/bitacora/lab7/evidencia con mi cabecera):** docs/bitacora/lab7/evidencia/script/20261220T102123Z_A-logs-descartados.script.log

## Entrada 2
- **Herramienta:** Claude (chat)
- **Prompt (literal, copiado tal cual):**
```
alexgascon@Misha:~/oracle-database-lab(perf/13-optimizacion)
$ caso C01 provocar
caso C01 entender
== Caso C01 ★ · Black Friday: más sesiones no es más rendimiento (cola de CPU y línea base)
6.1/C01_pool-black-friday/provocar.sh  ->  salidas/C01_provocar.txt
(sigue la salida del terminal)
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
Recibí comandos `grep -n` para buscar datos y números de línea en los archivos de evidencia, y un comando `awk` para insertar texto en la plantilla. Los comandos `caso C01 ...` proceden del kit del laboratorio y no los atribuyo a Claude.
```bash
grep -n "C01_N" docs/bitacora/lab7/evidencia/casos/*C01_entender.txt
grep -n "resmgr" docs/bitacora/lab7/evidencia/casos/*C01_diagnosticar.txt
grep -n -E "11.6|236" docs/bitacora/lab7/evidencia/casos/*C01_validar.txt
grep -c "C01_" docs/bitacora/lab7-respuestas.md
grep -n "C01_" docs/bitacora/lab7-respuestas.md | cut -c1-110
grep -o -E "[0-9TZ]*_?C01_[a-z]+\.txt[^.;]{0,40}" docs/bitacora/lab7-respuestas.md
awk -v f=/tmp/parteB.md '   # comando awk multilínea que insertó mi texto de la Parte B en la plantilla
```
- **Dónde lo usé (parte, script o pregunta):** Parte B, caso C01 (preguntas 1 a 3)
- **Propósito (para qué lo necesitaba):** Utilicé Claude para comprender los resultados de C01, aplicar correctamente la ley de Little y revisar las respuestas de las tres pruebas con distinto número de sesiones.
- **Qué hace (con mis palabras; línea a línea si es SQL corto):** La ayuda me permitió interpretar las llamadas por segundo y los tiempos de respuesta, utilizar el tiempo medio (`MS_MEDIO`) en la ley de Little en lugar del p95 y entender el evento de espera dominante.
- **Evidencia de ejecución (archivo de docs/bitacora/lab7/evidencia con mi cabecera):** docs/bitacora/lab7/evidencia/casos/20261220T103958Z_C01_provocar.txt, docs/bitacora/lab7/evidencia/casos/20261220T103959Z_C01_entender.txt, docs/bitacora/lab7/evidencia/casos/20261220T104242Z_C01_diagnosticar.txt, docs/bitacora/lab7/evidencia/casos/20261220T110041Z_C01_solucionar.txt, docs/bitacora/lab7/evidencia/casos/20261220T110042Z_C01_validar.txt, docs/bitacora/lab7/evidencia/casos/20261220T110501Z_C01_observar.txt

## Entrada 3
- **Herramienta:** Claude (chat)
- **Prompt (literal, copiado tal cual):**
```
caso C03 provocar
caso C03 entender
== Caso C03 ★ · La web concatena literales: tormenta de análisis completos (hard parse)
6.2/C03_literales-hard-parse/provocar.sql  ->  salidas/C03_provocar.txt
(sigue la salida del terminal)

alexgascon@Misha:~/oracle-database-lab(perf/13-optimizacion)
$ caso C04 provocar
caso C04 entender
(sigue la salida del terminal)
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
Recibí comandos `grep -n` para localizar información en los archivos de evidencia y comandos `awk` para insertar mis respuestas en la plantilla. Ejecuté estos comandos:
```bash
grep -n -E "LITERAL|FORCE|BIND" docs/bitacora/lab7/evidencia/casos/*C03_observar.txt
grep -n -E "HARD_PARSES|LITERAL|BIND" docs/bitacora/lab7/evidencia/casos/*C03_diagnosticar.txt docs/bitacora/lab7/evidencia/casos/*C03_solucionar.txt
grep -n -E "FIRMA|^ +[0-9]{15,}" docs/bitacora/lab7/evidencia/casos/*C03_diagnosticar.txt
grep -n -E "SORT \(v2\)|C04_LEGADO|sort_area_size|global memory bound" docs/bitacora/lab7/evidencia/casos/*C04_diagnosticar.txt
grep -n -E "LEGADO|AUTO_COMPLETO|AUTO_TOP100" docs/bitacora/lab7/evidencia/casos/*C04_observar.txt
grep -n -E "^OK|FALLO" docs/bitacora/lab7/evidencia/casos/*C04_validar.txt
awk '{print} NR==31{print ""; while((getline l < "/tmp/q4.txt")>0) print l; print ""} NR==32{print ""; while((getline l < "/tmp/q5.txt")>0) print l}' docs/bitacora/lab7-respuestas.md > /tmp/resp.new && cp /tmp/resp.new docs/bitacora/lab7-respuestas.md
awk '{print} NR==48{print ""; while((getline l < "/tmp/q6.txt")>0) print l; print ""} NR==49{print ""; while((getline l < "/tmp/q7.txt")>0) print l}' docs/bitacora/lab7-respuestas.md > /tmp/resp.new && cp /tmp/resp.new docs/bitacora/lab7-respuestas.md
```
- **Dónde lo usé (parte, script o pregunta):** Parte C, casos C03 y C04 (preguntas 4 a 7)
- **Propósito (para qué lo necesitaba):** Utilicé Claude para interpretar los resultados de C03 y C04 y revisar las respuestas Q4 a Q7.
- **Qué hace (con mis palabras; línea a línea si es SQL corto):** La ayuda me permitió comparar los resultados de literales, FORCE y variables bind en C03, y comprender el uso de memoria y TEMP en C04. También revisé las explicaciones y corregí conceptos técnicos, como la diferencia entre la política `MANUAL` y el tipo de pasada `1 PASS`.
- **Evidencia de ejecución (archivo de docs/bitacora/lab7/evidencia con mi cabecera):** docs/bitacora/lab7/evidencia/casos/20261220T111339Z_C03_provocar.txt, docs/bitacora/lab7/evidencia/casos/20261220T111340Z_C03_entender.txt, docs/bitacora/lab7/evidencia/casos/20261220T111439Z_C03_diagnosticar.txt, docs/bitacora/lab7/evidencia/casos/20261220T111511Z_C03_solucionar.txt, docs/bitacora/lab7/evidencia/casos/20261220T111512Z_C03_validar.txt, docs/bitacora/lab7/evidencia/casos/20261220T111540Z_C03_observar.txt, docs/bitacora/lab7/evidencia/casos/20261220T112224Z_C04_provocar.txt, docs/bitacora/lab7/evidencia/casos/20261220T112225Z_C04_entender.txt, docs/bitacora/lab7/evidencia/casos/20261220T112253Z_C04_diagnosticar.txt, docs/bitacora/lab7/evidencia/casos/20261220T112340Z_C04_solucionar.txt, docs/bitacora/lab7/evidencia/casos/20261220T112341Z_C04_validar.txt, docs/bitacora/lab7/evidencia/casos/20261220T112343Z_C04_observar.txt

## Entrada 4
- **Herramienta:** Claude (chat)
- **Prompt (literal, copiado tal cual):**
```
alexgascon@Misha:~/oracle-database-lab(perf/13-optimizacion)
$ awk '/^## Parte D/{f=1;print NR": "$0;next} f&&/^## /{exit} f{print NR": "$0}' docs/bitacora/lab7-respuestas.md
(sigue la salida del terminal, con `caso C07 provocar` y `caso C07 entender`)

alexgascon@Misha:~/oracle-database-lab(perf/13-optimizacion)
$ caso C08 provocar
caso C08 entender
(sigue la salida del terminal)
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
Recibí comandos `grep -n` para localizar información en los archivos de evidencia y comandos `awk` para insertar mis respuestas en la plantilla. Los comandos `caso C07 ...` y `caso C08 ...` proceden del kit del laboratorio y no los atribuyo a Claude. Ejecuté estos comandos:
```bash
grep -n -E "TO_NUMBER|TABLE ACCESS FULL|NUMBER\)|GETS_EJEC|0dbx7196jdajy" docs/bitacora/lab7/evidencia/casos/*C07_diagnosticar.txt
grep -n -E "^OK|FALLO" docs/bitacora/lab7/evidencia/casos/*C07_validar.txt
grep -n -E "access\(|filter\(|Plan hash" docs/bitacora/lab7/evidencia/casos/*C07_solucionar.txt docs/bitacora/lab7/evidencia/casos/*C07_entender.txt
grep -n -E "no ejecuta|TIPO de la variable|EXPLAIN PLAN predice" docs/bitacora/lab7/evidencia/casos/*C07_entender.txt docs/bitacora/lab7/evidencia/casos/*C07_observar.txt
grep -n -E "E-Rows|CLIENTE  |INDEX RANGE SCAN|filter\(|access\(|Plan hash|ac0qt2316arau" docs/bitacora/lab7/evidencia/casos/*C08_diagnosticar.txt
grep -n -E "TABLE ACCESS BY INDEX ROWID BATCHED|NESTED LOOPS|Plan hash" docs/bitacora/lab7/evidencia/casos/*C08_solucionar.txt
grep -n -E "^OK|FALLO" docs/bitacora/lab7/evidencia/casos/*C08_validar.txt
grep -n -E "NUM_DISTINCT|SYS_STU|retener|columna virtual" docs/bitacora/lab7/evidencia/casos/*C08_observar.txt
grep -n -E "CLIENTES_REALES|MAX_COMUNIDADES|ESTIMACION_INDEPENDIENTE|^ +100000|^ +56|Lectura" docs/bitacora/lab7/evidencia/casos/*C08_entender.txt
awk '{print} NR==63{print ""; while((getline l < "/tmp/q8.txt")>0) print l; print ""} NR==64{print ""; while((getline l < "/tmp/q9.txt")>0) print l}' docs/bitacora/lab7-respuestas.md > /tmp/resp.new && cp /tmp/resp.new docs/bitacora/lab7-respuestas.md
awk '{print} index($0,"1. Estimación y filas reales")==1{print ""; while((getline l < "/tmp/q10.txt")>0) print l; print ""} index($0,"2. ¿Por qué el optimizador multiplicaba")==1{print ""; while((getline l < "/tmp/q11.txt")>0) print l}' docs/bitacora/lab7-respuestas.md > /tmp/resp.new && cp /tmp/resp.new docs/bitacora/lab7-respuestas.md
```
- **Dónde lo usé (parte, script o pregunta):** Parte D, casos C07 y C08 (preguntas 8 a 11)
- **Propósito (para qué lo necesitaba):** Utilicé Claude para entender los resultados de los casos C07 y C08 de la Parte D y comprobar que mis respuestas explicaban correctamente los problemas detectados y las mejoras aplicadas.
- **Qué hace (con mis palabras; línea a línea si es SQL corto):** La ayuda me permitió entender por qué en C07 Oracle convertía `CODIGO_POSTAL` con `TO_NUMBER` y cómo eso impedía utilizar el índice. También comprendí la diferencia entre el plan estimado con `EXPLAIN PLAN` y el plan real consultado con `DISPLAY_CURSOR`. En C08 aprendí a interpretar las diferencias entre `E-Rows` y `A-Rows`, por qué Oracle calculaba mal las filas al tratar ciudad y comunidad como columnas independientes y cómo las estadísticas extendidas del grupo de columnas mejoraban esa estimación. Además, revisé mis respuestas Q8 a Q11 y corregí explicaciones y citas para que coincidieran con los resultados de los archivos de evidencia.
- **Evidencia de ejecución (archivo de docs/bitacora/lab7/evidencia con mi cabecera):** docs/bitacora/lab7/evidencia/casos/20261220T114310Z_C07_provocar.txt, docs/bitacora/lab7/evidencia/casos/20261220T114312Z_C07_entender.txt, docs/bitacora/lab7/evidencia/casos/20261220T114401Z_C07_diagnosticar.txt, docs/bitacora/lab7/evidencia/casos/20261220T114426Z_C07_solucionar.txt, docs/bitacora/lab7/evidencia/casos/20261220T114427Z_C07_validar.txt, docs/bitacora/lab7/evidencia/casos/20261220T114429Z_C07_observar.txt, docs/bitacora/lab7/evidencia/casos/20261220T114714Z_C08_provocar.txt, docs/bitacora/lab7/evidencia/casos/20261220T114716Z_C08_entender.txt, docs/bitacora/lab7/evidencia/casos/20261220T114808Z_C08_diagnosticar.txt, docs/bitacora/lab7/evidencia/casos/20261220T114838Z_C08_solucionar.txt, docs/bitacora/lab7/evidencia/casos/20261220T114839Z_C08_validar.txt, docs/bitacora/lab7/evidencia/casos/20261220T114841Z_C08_observar.txt

## Entrada 5
- **Herramienta:** Claude (chat)
- **Prompt (literal, copiado tal cual):**
```
alexgascon@Misha:~/oracle-database-lab(perf/13-optimizacion)
$ awk '/^## Parte E/{f=1;print NR": "$0;next} f&&/^## Parte F/{exit} f{print NR": "$0}' docs/bitacora/lab7-respuestas.md
caso C12 provocar
caso C12 entender
(sigue la salida del terminal)

alexgascon@Misha:~/oracle-database-lab(perf/13-optimizacion)
$ caso C13 provocar
caso C13 entender
(sigue la salida del terminal)

alexgascon@Misha:~/oracle-database-lab(perf/13-optimizacion)
$ awk '{print} index($0,"1. Describe el ciclo que seguiste")==1{print ""; while((getline l < "/tmp/q14.txt")>0) print l; print ""} index($0,"2. ¿Qué error obtuviste")==1{print ""; while((getline l < "/tmp/q15.txt")>0) print l}' docs/bitacora/lab7-respuestas.md > /tmp/resp.new && cp /tmp/resp.new docs/bitacora/lab7-respuestas.md
(sigue la salida del terminal, con `caso C14 provocar` y `caso C14 entender`)
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
Recibí comandos `grep -n` para localizar información en los archivos de evidencia y comandos `awk` para insertar mis respuestas en la plantilla. Los comandos `caso C12 ...`, `caso C13 ...` y `caso C14 ...` proceden del kit del laboratorio y no los atribuyo a Claude. Ejecuté estos comandos:
```bash
grep -n -E "ffmscb8dkfswk|Plan hash|NESTED LOOPS|TABLE ACCESS FULL|INDEX UNIQUE|212K|INSERTS|STALE|^ +100 |^ +200000" docs/bitacora/lab7/evidencia/casos/*C12_diagnosticar.txt
grep -n -E "Plan hash|HASH JOIN|TABLE ACCESS FULL|5907|SQL_ID" docs/bitacora/lab7/evidencia/casos/*C12_solucionar.txt
grep -n -E "^OK|FALLO" docs/bitacora/lab7/evidencia/casos/*C12_validar.txt
grep -n -E "ENABLED|MONDAY_WINDOW|22:00|STALE_PERCENT|retener|^1\.|^2\." docs/bitacora/lab7/evidencia/casos/*C12_observar.txt
grep -n -E "publicadas|pendientes|ESTIMADAS|185277|^ +NO|PUBLISH" docs/bitacora/lab7/evidencia/casos/*C13_solucionar.txt
grep -n -E "^OK|FALLO" docs/bitacora/lab7/evidencia/casos/*C13_validar.txt
grep -n -E "RESTORE|HISTOGRAM|NONE|^ +31|^ALL|ORA-20005|LOCK_TABLE|force|retener|^[123]\." docs/bitacora/lab7/evidencia/casos/*C13_observar.txt
grep -n -E "12:01:07|12:01:10|12:00:13|10:23:12|STALE" docs/bitacora/lab7/evidencia/casos/*C13_solucionar.txt docs/bitacora/lab7/evidencia/casos/*C13_observar.txt
grep -n -E "Panel abierto|lecturas|INVISIBLE|VALID|^ +3206|Plan hash|TABLE ACCESS|INDEX RANGE|optimizer_use_invisible|VISIBLE|^\|\*? +3 |^\| +0 " docs/bitacora/lab7/evidencia/casos/*C14_solucionar.txt docs/bitacora/lab7/evidencia/casos/*C14_provocar.txt
grep -n -E "^OK|FALLO" docs/bitacora/lab7/evidencia/casos/*C14_validar.txt
grep -n -E "Redo|9008|10403|10402|retener|^[1-4]\." docs/bitacora/lab7/evidencia/casos/*C14_observar.txt
awk '{print} index($0,"1. Filas según las estadísticas")==1{print ""; while((getline l < "/tmp/q12.txt")>0) print l; print ""} index($0,"2. ¿Por qué la tarea automática")==1{print ""; while((getline l < "/tmp/q13.txt")>0) print l}' docs/bitacora/lab7-respuestas.md > /tmp/resp.new && cp /tmp/resp.new docs/bitacora/lab7-respuestas.md
awk '{print} index($0,"1. Describe el ciclo que seguiste")==1{print ""; while((getline l < "/tmp/q14.txt")>0) print l; print ""} index($0,"2. ¿Qué error obtuviste")==1{print ""; while((getline l < "/tmp/q15.txt")>0) print l}' docs/bitacora/lab7-respuestas.md > /tmp/resp.new && cp /tmp/resp.new docs/bitacora/lab7-respuestas.md
awk '{print} index($0,"1. Lecturas por apertura del panel")==1{print ""; while((getline l < "/tmp/q16.txt")>0) print l; print ""} index($0,"2. Redo con el índice INVISIBLE")==1{print ""; while((getline l < "/tmp/q17.txt")>0) print l}' docs/bitacora/lab7-respuestas.md > /tmp/resp.new && cp /tmp/resp.new docs/bitacora/lab7-respuestas.md
```
- **Dónde lo usé (parte, script o pregunta):** Parte E, casos C12, C13 y C14 (preguntas 12 a 17)
- **Propósito (para qué lo necesitaba):** Utilicé Claude para entender los resultados de los casos C12, C13 y C14 de la Parte E y comprobar que mis respuestas explicaban correctamente las pruebas realizadas y sus resultados.
- **Qué hace (con mis palabras; línea a línea si es SQL corto):** La ayuda me permitió entender cómo las estadísticas obsoletas afectaban al plan de ejecución en C12 y por qué era necesario recogerlas después de la carga de datos. En C13 comprendí cómo probar estadísticas pendientes antes de publicarlas, restaurar una versión anterior y bloquear o desbloquear estadísticas. En C14 aprendí a probar un índice invisible solo en mi sesión, comprobar la mejora en las lecturas y entender que el índice también genera coste de redo aunque sea invisible. Además, revisé las respuestas Q12 a Q17 y corregí las explicaciones, las cifras y las citas para que coincidieran con los archivos de evidencia.
- **Evidencia de ejecución (archivo de docs/bitacora/lab7/evidencia con mi cabecera):** docs/bitacora/lab7/evidencia/casos/20261220T115420Z_C12_provocar.txt, docs/bitacora/lab7/evidencia/casos/20261220T115422Z_C12_entender.txt, docs/bitacora/lab7/evidencia/casos/20261220T115526Z_C12_diagnosticar.txt, docs/bitacora/lab7/evidencia/casos/20261220T115600Z_C12_solucionar.txt, docs/bitacora/lab7/evidencia/casos/20261220T115601Z_C12_validar.txt, docs/bitacora/lab7/evidencia/casos/20261220T115603Z_C12_observar.txt, docs/bitacora/lab7/evidencia/casos/20261220T120016Z_C13_provocar.txt, docs/bitacora/lab7/evidencia/casos/20261220T120017Z_C13_entender.txt, docs/bitacora/lab7/evidencia/casos/20261220T120041Z_C13_diagnosticar.txt, docs/bitacora/lab7/evidencia/casos/20261220T120112Z_C13_solucionar.txt, docs/bitacora/lab7/evidencia/casos/20261220T120113Z_C13_validar.txt, docs/bitacora/lab7/evidencia/casos/20261220T120120Z_C13_observar.txt, docs/bitacora/lab7/evidencia/casos/20261220T123528Z_C14_provocar.txt, docs/bitacora/lab7/evidencia/casos/20261220T123530Z_C14_entender.txt, docs/bitacora/lab7/evidencia/casos/20261220T123554Z_C14_diagnosticar.txt, docs/bitacora/lab7/evidencia/casos/20261220T123651Z_C14_solucionar.txt, docs/bitacora/lab7/evidencia/casos/20261220T123652Z_C14_validar.txt, docs/bitacora/lab7/evidencia/casos/20261220T123655Z_C14_observar.txt

## Entrada 6
- **Herramienta:** Claude (chat)
- **Prompt (literal, copiado tal cual):**
```
alexgascon@Misha:~/oracle-database-lab(perf/13-optimizacion)
$ caso C17 provocar
caso C17 entender
(sigue la salida del terminal)

alexgascon@Misha:~/oracle-database-lab(perf/13-optimizacion)
$ grep -c "^## " docs/bitacora/lab7-respuestas.md; grep -c "^Q1[89]$" docs/bitacora/lab7-respuestas.md
awk '/^## Parte F · C17/{f=1;print NR": "$0;next} f&&/^## /{exit} f{print NR": "substr($0,1,70)}' docs/bitacora/lab7-respuestas.md
(sigue la salida del terminal, con `caso C18 provocar` y `caso C18 entender`)
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
Recibí comandos `grep -n` para localizar información en los archivos de evidencia y comandos `awk` para insertar mis respuestas en la plantilla. Los comandos `caso C17 ...` y `caso C18 ...` proceden del kit del laboratorio y no los atribuyo a Claude. Ejecuté estos comandos:
```bash
grep -n -i -E "snap|_INI|_FIN|V2_|AWR" docs/bitacora/lab7/evidencia/casos/*C17_validar.txt docs/bitacora/lab7/evidencia/casos/*C17_observar.txt | cut -c1-170
grep -n -E "INCUMPLE|V1_INI|V1_FIN|ANTES|^ +[0-9]+ +C17_V1|47|48" docs/bitacora/lab7/evidencia/casos/*C17_provocar.txt docs/bitacora/lab7/evidencia/casos/*C17_entender.txt
grep -n -E "ON CPU|resmgr|Top SQL|Resource Manager|PL/SQL Execution|Total database time|average number|SQL Tuning|TO_NUMBER|TABLE ACCESS FULL|Lectura" docs/bitacora/lab7/evidencia/casos/*C17_diagnosticar.txt | cut -c1-170
grep -n -E "NUMBER|VARCHAR2|TO_CHAR|Plan hash|access\(" docs/bitacora/lab7/evidencia/casos/*C17_solucionar.txt
grep -n -E "^OK|FALLO" docs/bitacora/lab7/evidencia/casos/*C17_validar.txt
grep -n -E "^V[12]|^[1-5]\." docs/bitacora/lab7/evidencia/casos/*C17_observar.txt
grep -n -E "4hyvggxmf6usw|0dbx7196jdajy +[0-9]|b881wb311grva|bxu1s25bf60rv|AWR:" docs/bitacora/lab7/evidencia/casos/*C17_diagnosticar.txt | cut -c1-150
grep -n -E "LUNES|MARTES|línea base|Preferencia" docs/bitacora/lab7/evidencia/casos/*C18_provocar.txt
grep -n -E "Plan hash|TABLE ACCESS|INDEX RANGE|^ESTADO|18:24|HISTOGRAM|Lectura" docs/bitacora/lab7/evidencia/casos/*C18_diagnosticar.txt
grep -n -E "snapshots|Planes cargados|SQL_PLAN|CON_SPM|Plan hash|baseline" docs/bitacora/lab7/evidencia/casos/*C18_solucionar.txt | cut -c1-170
grep -n -E "^OK|FALLO" docs/bitacora/lab7/evidencia/casos/*C18_validar.txt
grep -n -E "SQL_PLAN|TASK_|EVOLVE|Findings|failed|times worse|^[1-5]\." docs/bitacora/lab7/evidencia/casos/*C18_observar.txt | cut -c1-170
awk '{print} index($0,"1. SLI y SLO; p95 antes")==1{print ""; while((getline l < "/tmp/q18.txt")>0) print l; print ""} index($0,"2. ¿Qué dijeron ASH, AWR y ADDM")==1{print ""; while((getline l < "/tmp/q19.txt")>0) print l}' docs/bitacora/lab7-respuestas.md > /tmp/resp.new && cp /tmp/resp.new docs/bitacora/lab7-respuestas.md
awk '{print} index($0,"1. PLAN_HASH_VALUE y lecturas del lunes")==1{print ""; while((getline l < "/tmp/q20.txt")>0) print l; print ""} index($0,"2. ¿Qué hizo la evolución")==1{print ""; while((getline l < "/tmp/q21.txt")>0) print l}' docs/bitacora/lab7-respuestas.md > /tmp/resp.new && cp /tmp/resp.new docs/bitacora/lab7-respuestas.md
```
- **Dónde lo usé (parte, script o pregunta):** Parte F, casos C17 y C18 (preguntas 18 a 21)
- **Propósito (para qué lo necesitaba):** Utilicé Claude para entender los casos C17 y C18 de la Parte F, interpretar los resultados de rendimiento y comprobar que mis respuestas explicaban correctamente los diagnósticos y las soluciones aplicadas.
- **Qué hace (con mis palabras; línea a línea si es SQL corto):** La ayuda me permitió entender cómo interpretar AWR, ASH y ADDM en C17, identificar el problema de conversión del parámetro `CODIGO_POSTAL` y comprender que el único cambio fue convertir el parámetro con `TO_CHAR(:cp)`. En C18 aprendí cómo funciona SQL Plan Management, cómo cargar una línea base desde AWR y por qué la evolución rechazó un plan nuevo que no ofrecía mejoras. Además, revisé las respuestas Q18 a Q21 y comprobé las cifras, las explicaciones de los planes de ejecución y las referencias a los archivos de evidencia.
- **Evidencia de ejecución (archivo de docs/bitacora/lab7/evidencia con mi cabecera):** docs/bitacora/lab7/evidencia/casos/20261220T124322Z_C17_provocar.txt, docs/bitacora/lab7/evidencia/casos/20261220T124323Z_C17_entender.txt, docs/bitacora/lab7/evidencia/casos/20261220T124800Z_C17_diagnosticar.txt, docs/bitacora/lab7/evidencia/casos/20261220T124901Z_C17_solucionar.txt, docs/bitacora/lab7/evidencia/casos/20261220T125105Z_C17_validar.txt, docs/bitacora/lab7/evidencia/casos/20261220T125107Z_C17_observar.txt, docs/bitacora/lab7/evidencia/casos/20261220T182407Z_C18_provocar.txt, docs/bitacora/lab7/evidencia/casos/20261220T182408Z_C18_entender.txt, docs/bitacora/lab7/evidencia/casos/20261220T182434Z_C18_diagnosticar.txt, docs/bitacora/lab7/evidencia/casos/20261220T182437Z_C18_solucionar.txt, docs/bitacora/lab7/evidencia/casos/20261220T182439Z_C18_validar.txt, docs/bitacora/lab7/evidencia/casos/20261220T182441Z_C18_observar.txt

## Entrada 7
- **Herramienta:** Claude (chat)
- **Prompt (literal, copiado tal cual):**
```
Terminal 2 que es?
como salgo de la terminal 2
cual es el sql id?
como entro a freedpb1
Cual es el t6 plan
cual es el user y la contaseña?
Como abro el freedp1, ponme todo
Ponme el texto con los cambio corregidos
Ya he escrito el nano, ahora que
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):** Órdenes de `incidente` y `t6`, consultas SQL y llamadas a DBMS_STATS de la Parte G. Los arreglos los planteé yo (el `ALTER SYSTEM RESET` del INC-610 y el bloque `BEGIN…END` del INC-605); Claude me pasó la misma orden del INC-605 en dos líneas `EXEC` y la sintaxis del `ALTER TRIGGER … DISABLE` del INC-609.
```bash
incidente --mios
incidente INC-605 romper
incidente INC-605 pistas
t6 estad CESTA
t6 top 5 elapsed CESTA
t6 plan 5mwy25d0hcnu2
incidente INC-605 verificar
incidente INC-609 romper
incidente INC-609 pistas
t6 memoria
t6 plan 6t4xjn69nmtf3
incidente INC-609 verificar
incidente INC-610 romper
incidente INC-610 pistas
t6 salud
t6 top 5 elapsed t6_cp_v2
t6 plan 53mx77snb43uw
incidente INC-610 verificar
-- en sqlplus, dentro de FREEPDB1:
SELECT name, value FROM v$parameter WHERE name IN ('workarea_size_policy','sort_area_size','hash_area_size');
SELECT owner, trigger_name, triggering_event, status FROM dba_triggers WHERE triggering_event LIKE 'LOGON%';
SELECT owner, trigger_name, trigger_body FROM dba_triggers WHERE triggering_event LIKE 'LOGON%';
SELECT trigger_name, base_object_type, table_owner FROM dba_triggers WHERE trigger_name = 'TRG_SESION_APLICACION';
SELECT name, value, isdefault, ismodified, ispdb_modifiable FROM v$system_parameter WHERE name LIKE 'optimizer%' ORDER BY name;
SELECT name, isspecified, con_id FROM v$spparameter WHERE name = 'optimizer_index_cost_adj';
EXEC DBMS_STATS.UNLOCK_TABLE_STATS('T6','CESTA');
EXEC DBMS_STATS.GATHER_TABLE_STATS(ownname=>'T6', tabname=>'CESTA', estimate_percent=>DBMS_STATS.AUTO_SAMPLE_SIZE, method_opt=>'FOR ALL COLUMNS SIZE AUTO', cascade=>TRUE);
EXEC t6.app.buscar_cp_v2('30001')
ALTER TRIGGER t6.trg_sesion_aplicacion DISABLE;
```
- **Dónde lo usé (parte, script o pregunta):** Parte G, incidentes INC-605, INC-609 e INC-610
- **Propósito (para qué lo necesitaba):** Utilicé Claude para seguir las indicaciones del playbook de la Parte G, entender las salidas de los comandos `t6`, localizar las consultas necesarias para revisar parámetros y disparadores de Oracle y comprobar que mis explicaciones de los incidentes coincidían con los datos de las evidencias. Le pedí a Claude que me escribiera el texto con los cambios corregidos, pero no lo redactó: se negó y me explicó qué aspectos tenía que modificar, como las horas, los pasos, la causa del ticket y el reloj utilizado. Finalmente, fui yo quien redactó las correcciones del INC-609 directamente en `nano`.
- **Qué hace (con mis palabras; línea a línea si es SQL corto):** Los comandos `t6 estad` y `t6 plan` permiten consultar las estadísticas de una tabla y revisar cómo se ejecuta una consulta. Las consultas a `V$PARAMETER` y `V$SYSTEM_PARAMETER` muestran los valores de configuración de la sesión o de la instancia, para comprobar, por ejemplo, la política de memoria y los tamaños de las áreas de trabajo.
- **Evidencia de ejecución (archivo de docs/bitacora/lab7/evidencia con mi cabecera):** docs/bitacora/lab7/evidencia/herramientas/20261220T183010Z_t6-estad.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T183011Z_t6-top.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T183105Z_t6-top.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T183334Z_t6-top.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T183348Z_t6-plan.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T183636Z_t6-estad.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T183834Z_t6-estad.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T183835Z_t6-top.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T183919Z_t6-top.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T183931Z_t6-plan.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T183936Z_t6-estad.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T184328Z_t6-memoria.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T184329Z_t6-sesiones.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T184357Z_t6-memoria.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T184358Z_t6-sesiones.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T184601Z_t6-memoria.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T184602Z_t6-sesiones.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T184602Z_t6-top.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T184629Z_t6-sesiones.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T184630Z_t6-plan.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T185529Z_t6-salud.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T185852Z_t6-top.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T185908Z_t6-top.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T185927Z_t6-plan.txt, docs/bitacora/lab7/evidencia/herramientas/20261220T190131Z_t6-plan.txt, docs/bitacora/lab7/evidencia/incidentes/20261220T182943Z_INC-605_romper.txt, docs/bitacora/lab7/evidencia/incidentes/20261220T183938Z_INC-605_verificar.txt, docs/bitacora/lab7/evidencia/incidentes/20261220T184253Z_INC-609_romper.txt, docs/bitacora/lab7/evidencia/incidentes/20261220T185250Z_INC-609_verificar.txt, docs/bitacora/lab7/evidencia/incidentes/20261220T185457Z_INC-610_romper.txt, docs/bitacora/lab7/evidencia/incidentes/20261220T190132Z_INC-610_verificar.txt
