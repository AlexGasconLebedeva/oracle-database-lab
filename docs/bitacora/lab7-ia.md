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
