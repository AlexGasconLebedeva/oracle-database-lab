He leído la política de uso de IA de la asignatura.

# Declaración de uso de IA · Lab 6 · E006

## Entrada 1
- **Herramienta:** Claude (chat)
- **Prompt (literal):**
```text
Vamos a por la practica 6, mi numero de estudiante es el 6.
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
```text
Comandos de comprobación de solo lectura: git status, docker ps, diff entre los archivos del kit y los míos. Su salida no se guardó como evidencia.
```
- **Dónde lo usé (parte, script o pregunta):** Parte A, pasos A.1 a A.4
- **Propósito (para qué lo necesitaba):** que Claude me explicara cada salida como tutor y me dijera qué comprobar antes de seguir, y entender por qué la verificación del Lab 5 falló con el contenedor parado.
- **Qué hace:**
  - git status y git branch: muestran en qué rama estoy y si hay cambios.
  - docker ps -a: muestra los contenedores y si están funcionando.
  - cmp y diff: comparan mis archivos con los del kit para ver las diferencias.
- **Evidencia de ejecución (archivo de docs/bitacora/lab6/evidencia con mi cabecera):** no aplica


## Entrada 2
- **Herramienta:** Claude (chat)
- **Prompt (literal):**
```text
Pero que tengo que poner/hacer?
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
```text
ALTER SYSTEM KILL SESSION '21,36287' IMMEDIATE;
bash scripts/ops/ro.sh scripts/lab6/08-diagnostico.sql
SELECT estudiante_id, estado FROM admin_academia.aca_estudiantes WHERE estudiante_id = 101;  (por scripts/ops/app.sh)
```
- **Dónde lo usé (parte, script o pregunta):** Parte I, incidente 1 (INC-601, bloqueo de fila)
- **Propósito (para qué lo necesitaba):** terminar la sesión bloqueadora y validar con el mismo diagnóstico que lo desbloqueó.
- **Qué hace:**
  - ALTER SYSTEM KILL SESSION '21,36287' IMMEDIATE: termina la sesión y deshace su transacción pendiente (rollback), liberando el bloqueo para la sesión víctima.
  - Diagnóstico (08-diagnostico.sql): la consulta de bloqueos debe salir vacía. Si ASH sigue mostrando filas, son registros históricos de actividad, no necesariamente bloqueos activos.
  - SELECT ... WHERE estudiante_id = 101 por app.sh: comprueba que la aplicación puede consultar correctamente al alumno 101 y que ya no está bloqueada.
- **Evidencia de ejecución (archivo de docs/bitacora/lab6/evidencia con mi cabecera):** script/20261214T102419Z_08-diagnostico.script.log, script/20261214T102608Z_08-incidente1-kill.script.log, script/20261214T102616Z_08-incidente1-validacion.script.log y script/20261214T102620Z_08-incidente1-alumno101.script.log

## Entrada 3
- **Herramienta:** Claude (chat)
- **Prompt (literal):**
```text
1. Intervención mínima: volver a arrancar y registrar el servicio con el procedimiento de `03-servicio`, sin reiniciar la instancia ni el contenedor.
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
```text
ALTER SESSION SET CONTAINER = FREEPDB1;
EXEC DBMS_SERVICE.START_SERVICE('academia_app');
docker exec oralab-26ai lsnrctl status | grep -E '^Service'
SELECT con_name, state FROM dba_pdb_saved_states;
SELECT 'conecta' AS prueba FROM dual;  (por scripts/ops/app.sh)
```
- **Dónde lo usé (parte, script o pregunta):** Parte I, incidente 2 (INC-602, ORA-12514)
- **Propósito (para qué lo necesitaba):** arrancar el servicio academia_app sin reiniciar nada y validarlo con el diagnóstico, el listener y una conexión real.
- **Qué hace:**
  - ALTER SESSION SET CONTAINER = FREEPDB1 + DBMS_SERVICE.START_SERVICE('academia_app'): cambia a la PDB y arranca el servicio dentro de ella, porque pertenece a esa base de datos.
  - lsnrctl status | grep '^Service': comprueba que el listener reconoce y anuncia el servicio.
  - Consulta a dba_pdb_saved_states: comprueba si el estado de apertura de la PDB está guardado para futuros reinicios. No demuestra que el servicio esté arrancado ni registrado.
  - Prueba con app.sh: comprueba que una aplicación puede conectarse realmente utilizando el servicio academia_app.
- **Evidencia de ejecución (archivo de docs/bitacora/lab6/evidencia con mi cabecera):** script/20261214T102936Z_08-incidente2-estado-guardado.script.log, script/20261214T102953Z_08-incidente2-start.script.log, script/20261214T102958Z_08-incidente2-validacion.script.log, script/20261219T121338Z_08-incidente2-listener.script.log y script/20261214T103003Z_08-incidente2-conexion.script.log

## Entrada 4
- **Herramienta:** Claude (chat)
- **Prompt (literal):**
```text
1. Intervención mínima: volver a arrancar y registrar el servicio con el procedimiento de `03-servicio`, sin reiniciar la instancia ni el contenedor.
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
```text
grep -n -i "academia_app" scripts/lab6/*.sql scripts/lab6/*.sh | head -20
```
- **Dónde lo usé (parte, script o pregunta):** Parte I, incidente 2, para ver cómo creé el servicio en la Parte D
- **Propósito (para qué lo necesitaba):** buscar dónde se arranca el servicio.
- **Qué hace:** El comando buscaba dónde aparecía `academia_app` en los scripts SQL y SH del laboratorio, mostrando también el número de línea. En la salida vi las líneas donde se hacía referencia al servicio, incluidas algunas del script `08-guardia.sh`, y así pude localizar cómo se arrancaba.
- Observación: el comando incluía scripts/lab6/08-guardia.sh y mostró algunas de sus líneas antes de terminar los incidentes. La causa del incidente 2 ya la había establecido con mi propia evidencia (sección 6 del diagnóstico y lsnrctl), antes de ver esas líneas.
- **Evidencia de ejecución (archivo de docs/bitacora/lab6/evidencia con mi cabecera):** no aplica, la salida no se guardó

## Entrada 5
- **Herramienta:** Claude (chat)
- **Prompt (literal):**
```text
1. Hipótesis
El script probablemente incluyó `APP_ACADEMIA` porque confundió la cuenta de aplicación con la cuenta administrativa. Una es una cuenta de servicio y la otra se utiliza para administrar la base de datos.
2. Intervención mínima
Desbloquear únicamente `APP_ACADEMIA`, sin cambiar su contraseña: ALTER USER APP_ACADEMIA ACCOUNT UNLOCK;
3. Validación
Consultar el estado de la cuenta con el mismo diagnóstico y comprobar que aparece `OPEN`. Probar una conexión real mediante scripts/ops/app.sh. Debe conectar correctamente sin errores de cuenta bloqueada.
4. Cambio estructural
Modificar el script de bajas para excluir las cuentas técnicas y de aplicación, evitando que vuelva a bloquear `APP_ACADEMIA` por error.
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
```text
SELECT username, account_status, lock_date, last_login, profile, created FROM dba_users WHERE username IN ('APP_ACADEMIA','ANA_GARCIA');  (por ro.sh en FREEPDB1)
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER USER app_academia ACCOUNT UNLOCK;
bash scripts/ops/ro.sh scripts/lab6/08-diagnostico.sql
SELECT 'conecta' AS prueba FROM dual;  (por scripts/ops/app.sh)
```
- **Dónde lo usé (parte, script o pregunta):** Parte I, incidente 3 (INC-603, ORA-28000)
- **Propósito (para qué lo necesitaba):** comparar las cuentas, desbloquear APP_ACADEMIA sin cambiar su contraseña y validar con el diagnóstico y una conexión real.
- **Qué hace:**
  - ALTER SESSION SET CONTAINER = FREEPDB1 cambia a la PDB. ALTER USER app_academia ACCOUNT UNLOCK desbloquea la cuenta. Hay que hacerlo en la PDB porque es una cuenta local de esa base de datos.
  - La consulta a dba_users sirve para comparar las cuentas ANA_GARCIA y APP_ACADEMIA, comprobar sus estados, fechas y perfiles, e identificar cuál estaba bloqueada.
  - El diagnóstico (sección 7) comprueba el estado de las cuentas. app.sh comprueba que la aplicación puede conectarse realmente después del desbloqueo.
- **Evidencia de ejecución (archivo de docs/bitacora/lab6/evidencia con mi cabecera):** script/20261214T103952Z_08-incidente3-cuentas.script.log, script/20261214T104221Z_08-incidente3-unlock.script.log, script/20261214T104221Z_08-incidente3-validacion.script.log y script/20261214T104226Z_08-incidente3-conexion.script.log

## Entrada 6
- **Herramienta:** Claude (chat)
- **Prompt (literal):**
```text
Hagamos el 1 2 3 y 4
```
- **Código recibido (el fragmento, o la ruta del archivo donde está):**
```text
docker exec -i "$CONT_NAME" sqlplus -s -L / as sysdba  con SHUTDOWN IMMEDIATE y STARTUP
bash scripts/ops/ro.sh scripts/ops/validar-arranque.sql
bash scripts/ops/ro.sh scripts/lab6/08-diagnostico.sql
docker exec oralab-26ai lsnrctl status | grep -E '^Service'
```
- **Dónde lo usé (parte, script o pregunta):** Parte I, incidente 2, para comprobar si academia_app vuelve tras reiniciar la instancia
- **Propósito (para qué lo necesitaba):** comprobar con un reinicio real si el servicio y la PDB vuelven solos, para poder escribirlo en el postmortem con evidencia.
- **Qué hace:**
  - SHUTDOWN IMMEDIATE apaga la instancia ordenadamente y deshace las transacciones pendientes. STARTUP vuelve a arrancarla. Es diferente de reiniciar el contenedor porque reinicia Oracle, no todo el entorno del contenedor.
  - validar-arranque.sql comprueba que la instancia y la PDB han arrancado correctamente y están en los estados esperados.
  - lsnrctl status | grep '^Service' comprueba que el listener reconoce y anuncia los servicios disponibles.
  - El reinicio demuestra que un servicio que ya estaba arrancado vuelve a estar disponible después de reiniciar, pero no garantiza que siga activo si alguien lo detiene manualmente.
- **Evidencia de ejecución (archivo de docs/bitacora/lab6/evidencia con mi cabecera):** script/20261219T121338Z_08-incidente2-reinicio.script.log, script/20261214T104512Z_08-incidente2-reinicio-validar.script.log, script/20261214T104515Z_08-incidente2-reinicio-diagnostico.script.log y script/20261219T121420Z_08-incidente2-reinicio-listener.script.log
