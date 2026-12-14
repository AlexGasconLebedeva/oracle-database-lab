He leído la política de uso de IA de la asignatura.

# Declaración de uso de IA · Lab 6 · E006

## Entrada 1
- Herramienta: Claude (chat)
- Prompt (literal):
```text
Vamos a por la practica 6, mi numero de estudiante es el 6.
```
- Código recibido (el fragmento, o la ruta del archivo donde está):
```text
Comandos de comprobación de solo lectura: git status, docker ps, diff entre los archivos del kit y los míos. Su salida no se guardó como evidencia.
```
- Dónde lo usé (parte, script o pregunta): Parte A, pasos A.1 a A.4
- Propósito (para qué lo necesitaba): que Claude me explicara cada salida como tutor y me dijera qué comprobar antes de seguir, y entender por qué la verificación del Lab 5 falló con el contenedor parado.
- Qué hace:
  - git status y git branch: muestran en qué rama estoy y si hay cambios.
  - docker ps -a: muestra los contenedores y si están funcionando.
  - cmp y diff: comparan mis archivos con los del kit para ver las diferencias.
- Evidencia de ejecución (archivo de docs/bitacora/lab6/evidencia con mi cabecera): no aplica


## Entrada 2
- Herramienta: Claude (chat)
- Prompt (literal):
```text
Pero que tengo que poner/hacer?
```
- Código recibido (el fragmento, o la ruta del archivo donde está):
```text
ALTER SYSTEM KILL SESSION '21,36287' IMMEDIATE;
bash scripts/ops/ro.sh scripts/lab6/08-diagnostico.sql
SELECT estudiante_id, estado FROM admin_academia.aca_estudiantes WHERE estudiante_id = 101;  (por scripts/ops/app.sh)
```
- Dónde lo usé (parte, script o pregunta): Parte I, incidente 1 (INC-601, bloqueo de fila)
- Propósito (para qué lo necesitaba): terminar la sesión bloqueadora y validar con el mismo diagnóstico que lo desbloqueó.
- Qué hace:
  - ALTER SYSTEM KILL SESSION '21,36287' IMMEDIATE: termina la sesión y deshace su transacción pendiente (rollback), liberando el bloqueo para la sesión víctima.
  - Diagnóstico (08-diagnostico.sql): la consulta de bloqueos debe salir vacía. Si ASH sigue mostrando filas, son registros históricos de actividad, no necesariamente bloqueos activos.
  - SELECT ... WHERE estudiante_id = 101 por app.sh: comprueba que la aplicación puede consultar correctamente al alumno 101 y que ya no está bloqueada.
- Evidencia de ejecución (archivo de docs/bitacora/lab6/evidencia con mi cabecera): script/20261214T102419Z_08-diagnostico.script.log, script/20261214T102608Z_08-incidente1-kill.script.log, script/20261214T102616Z_08-incidente1-validacion.script.log y script/20261214T102620Z_08-incidente1-alumno101.script.log

## Entrada 3
- Herramienta: Claude (chat)
- Prompt (literal):
```text
1. Intervención mínima: volver a arrancar y registrar el servicio con el procedimiento de `03-servicio`, sin reiniciar la instancia ni el contenedor.
```
- Código recibido (el fragmento, o la ruta del archivo donde está):
```text
ALTER SESSION SET CONTAINER = FREEPDB1;
EXEC DBMS_SERVICE.START_SERVICE('academia_app');
docker exec oralab-26ai lsnrctl status | grep -E '^Service'
SELECT con_name, state FROM dba_pdb_saved_states;
SELECT 'conecta' AS prueba FROM dual;  (por scripts/ops/app.sh)
```
- Dónde lo usé (parte, script o pregunta): Parte I, incidente 2 (INC-602, ORA-12514)
- Propósito (para qué lo necesitaba): arrancar el servicio academia_app sin reiniciar nada y validarlo con el diagnóstico, el listener y una conexión real.
- Qué hace:
  - ALTER SESSION SET CONTAINER = FREEPDB1 + DBMS_SERVICE.START_SERVICE('academia_app'): cambia a la PDB y arranca el servicio dentro de ella, porque pertenece a esa base de datos.
  - lsnrctl status | grep '^Service': comprueba que el listener reconoce y anuncia el servicio.
  - Consulta a dba_pdb_saved_states: comprueba si el estado de apertura de la PDB está guardado para futuros reinicios. No demuestra que el servicio esté arrancado ni registrado.
  - Prueba con app.sh: comprueba que una aplicación puede conectarse realmente utilizando el servicio academia_app.
- Evidencia de ejecución (archivo de docs/bitacora/lab6/evidencia con mi cabecera): script/20261214T102936Z_08-incidente2-estado-guardado.script.log, script/20261214T102953Z_08-incidente2-start.script.log, script/20261214T102958Z_08-incidente2-validacion.script.log, script/20261214T103002Z_08-incidente2-listener.script.log y script/20261214T103003Z_08-incidente2-conexion.script.log

## Entrada 4
- Herramienta: Claude (chat)
- Prompt (literal):
```text
1. Intervención mínima: volver a arrancar y registrar el servicio con el procedimiento de `03-servicio`, sin reiniciar la instancia ni el contenedor.
```
- Código recibido (el fragmento, o la ruta del archivo donde está):
```text
grep -n -i "academia_app" scripts/lab6/*.sql scripts/lab6/*.sh | head -20
```
- Dónde lo usé (parte, script o pregunta): Parte I, incidente 2, para ver cómo creé el servicio en la Parte D
- Propósito (para qué lo necesitaba): buscar dónde se arranca el servicio.
- Observación: el comando incluía scripts/lab6/08-guardia.sh y mostró algunas de sus líneas antes de terminar los incidentes. La causa del incidente 2 ya la había establecido con mi propia evidencia (sección 6 del diagnóstico y lsnrctl), antes de ver esas líneas.
- Evidencia de ejecución (archivo de docs/bitacora/lab6/evidencia con mi cabecera): no aplica, la salida no se guardó
