# Postmortems de guardia · Lab 6 · E006

## INC-601 · Bloqueo de ficha del alumno 101
- Detección: 10:24 UTC · Ana García avisó de que no podía guardar la ficha del alumno 101.
- Impacto: Secretaría no podía guardar los cambios de la ficha por un bloqueo de fila.
- Diagnóstico: `08-diagnostico.sql` mostró una sesión bloqueadora (21,36287), un bloqueo TX y una transacción con 1 bloque y 1 registro pendientes.
- Causa raíz: Una sesión de aplicación dejó una transacción abierta y mantuvo bloqueada la fila.
- Intervención: `ALTER SYSTEM KILL SESSION '21,36287' IMMEDIATE;`. Se terminó únicamente la sesión bloqueadora para deshacer la transacción y liberar la fila.
- Validación: Ana pudo consultar y guardar la ficha del alumno 101, que quedó en estado ACTIVO.
- Acción preventiva: Crear alertas para detectar sesiones inactivas con transacciones abiertas y bloqueos prolongados.

## INC-602 · Servicio de aplicación no disponible
- Detección: 10:27 UTC · El equipo de matrículas avisó de que la aplicación no conectaba y mostraba ORA-12514.
- Impacto: Los usuarios no podían conectarse a la aplicación de matrículas.
- Diagnóstico: La sección 6 de `08-diagnostico.sql` mostró que el servicio `academia_app` existía, pero no estaba arrancado. `lsnrctl status` confirmó que el listener no lo anunciaba.
- Causa raíz: El servicio de aplicación estaba detenido dentro de la PDB y por eso el listener no podía ofrecerlo.
- Intervención: `ALTER SESSION SET CONTAINER = FREEPDB1;` y `EXEC DBMS_SERVICE.START_SERVICE('academia_app');`. Se arrancó únicamente el servicio necesario, sin reiniciar la instancia ni el contenedor.
- Validación: La sección 6 mostró el servicio arrancado, `lsnrctl status` lo anunció y `scripts/ops/app.sh` consiguió conectarse. 
- Acción preventiva: Guardar el estado de apertura de la PDB con `ALTER PLUGGABLE DATABASE FREEPDB1 SAVE STATE;` para que vuelva a abrirse tras reiniciar. Incorporar una comprobación periódica que verifique que academia_app aparece en v$active_services y que el listener lo anuncia. Generar una alerta si el servicio esperado deja de estar activo.
Así se detectaría tanto un fallo tras un reinicio como una parada manual posterior.

## INC-603 · Cuenta de aplicación bloqueada
- Detección: 10:37 UTC · El equipo de matrículas avisó de que la aplicación no conectaba y mostraba ORA-28000 después del despliegue.
- Impacto: Los usuarios no podían acceder a la aplicación porque la cuenta `APP_ACADEMIA` estaba bloqueada.
- Diagnóstico: La consulta a `DBA_USERS` y la sección 7 del diagnóstico mostraron que `APP_ACADEMIA` estaba bloqueada. El estado `LOCKED` indicaba un bloqueo manual, no por intentos fallidos.
- Causa raíz: El script trimestral de bajas no diferenciaba las cuentas personales de las cuentas técnicas de aplicación y bloqueó `APP_ACADEMIA`.
- Intervención: `ALTER SESSION SET CONTAINER = FREEPDB1;` y `ALTER USER APP_ACADEMIA ACCOUNT UNLOCK;`. Se desbloqueó únicamente la cuenta afectada, sin cambiar su contraseña.
- Validación: El diagnóstico confirmó que la cuenta estaba OPEN y `scripts/ops/app.sh` permitió realizar una conexión real.
- Acción preventiva: Modificar el script de bajas para excluir las cuentas técnicas y de aplicación, añadiendo una lista de cuentas protegidas y una comprobación antes de ejecutar los bloqueos.
