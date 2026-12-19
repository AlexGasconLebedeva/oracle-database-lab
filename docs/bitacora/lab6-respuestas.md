# Respuestas Lab 6 · E006

## 9. Preguntas de comprobación

### Partes A-C
**1.** Errores ORA- en 24 h (Parte B), a qué se debían y por qué no es alarma por sí solo:
En 20261214T100500Z_01-turno.script.log aparecen 34 errores ORA- en las últimas 24 horas. Parte se debía al ruido de LGWR y a errores provocados durante los ejercicios del Lab 5; el número por sí solo no indica una avería. No puedo asegurar el desglose exacto porque no lo guardé.

**2.** Ventana de mantenimiento del miércoles (inicio, duración) y tareas automáticas:
En 01-automatizacion aparece que WEDNESDAY_WINDOW empieza el miércoles a las 22:00 y dura 4 horas. Tiene activas tres tareas: estadísticas del optimizador, asesor de espacio y asesor de ajuste SQL. Las ventanas WEEKEND_WINDOW y WEEKNIGHT_WINDOW están deshabilitadas.

**3.** V$SPPARAMETER frente a V$PARAMETER tras SCOPE = SPFILE, y qué habría pasado sin el RESET:
En 02-parametros.script.log, después de SCOPE = SPFILE, V$SPPARAMETER mostraba db_files = 250, mientras que V$PARAMETER seguía mostrando 200. Sin ejecutar RESET, al reiniciar Oracle habría usado el valor 250 guardado en el SPFILE.

**4.** Por qué RESET fue correcto para db_files y no para processes (línea del PFILE):
En 02-init_desde_spfile.ora, línea 31, db_files no aparecía fijado, por eso RESET eliminaba el valor añadido y permitía volver al predeterminado. En cambio, *.processes=200 sí aparecía en el PFILE; hacerle RESET habría eliminado ese valor y Oracle habría usado el predeterminado al reiniciar.

**5.** Error de C##OPS_RO tras el reinicio sin estado guardado, y por qué la instancia decía «Database opened»:
C##OPS_RO obtuvo el error ORA-01109: database not open, registrado en la línea 95 de 02-estados-pdb. Aunque Oracle mostró el mensaje Database opened, la PDB FREEPDB1 seguía en estado MOUNTED, como aparece en la línea 93. Por tanto, el contenedor principal estaba abierto, pero la PDB todavía no estaba abierta para permitir la conexión normal del usuario

### Partes D-E
**6.** SID, SPID y evento de la sesión de la aplicación; qué aportan MODULE, ACTION y CLIENT_IDENTIFIER:
En mi ejecución de 03-sesiones (sección 3), la sesión de la aplicación tenía SID 65, SERIAL# 12048, SPID 2286 (proceso de servidor en el SO) y el evento de espera PL/SQL lock timer, lo que indica que estaba en una pausa programada (DBMS_SESSION.SLEEP) y no bloqueada a la espera de otra sesión. Comparando con USERNAME (APP_ACADEMIA), que solo muestra la cuenta técnica de base de datos compartida por la aplicación, MODULE (matriculas) indica el módulo funcional en ejecución, ACTION (cierre-periodo) concreta la tarea dentro de ese módulo y CLIENT_IDENTIFIER / CLIENTE (ana.garcia@ucam) identifica a la persona o contexto de usuario detrás de la sesión, algo que el nombre de usuario de la base de datos por sí solo no distingue.

**7.** Transacciones abiertas tras CANCEL SQL y tras KILL SESSION; estado de la fila 101 y por qué:
Tras ejecutar CANCEL SQL (sección 4 de 03-sesiones), la aplicación seguía con TRANSACCIONES_ABIERTAS_DE_LA_APP = 1, porque cancelar el SQL solo interrumpe la llamada en curso (el SLEEP), sin cerrar la sesión ni confirmar o deshacer la transacción abierta. Tras KILL SESSION ... IMMEDIATE (sección 5, donde en mi ejecución apareció ORA-00031: session marked for kill antes de completarse la terminación), SESIONES_APP_VIVAS = 0 mide el número de sesiones activas de APP_ACADEMIA que permanecen vivas en la base de datos (no el número de transacciones). La fila 101 quedó en estado ACTIVO porque, antes del KILL, la transacción tenía USED_UBLK = 1 y USED_UREC = 1 (1 bloque y 1 registro de undo pendientes) por el UPDATE sin confirmar, y al terminar la sesión Oracle revirtió (ROLLBACK) ese trabajo pendiente en lugar de confirmarlo.

**8.** Valor de common_user_prefix y qué implica para una cuenta común:
En mi log de 03-cuenta-app (línea 7), common_user_prefix tiene el valor C##. Esto implica que cualquier cuenta común creada en CDB$ROOT debe empezar obligatoriamente por C## para existir en todo el CDB (como ocurre con mi cuenta C##OPS_RO), mientras que una cuenta local de la PDB como APP_ACADEMIA (COMMON = NO) no lleva ese prefijo.

**9.** Tabla de las tres miradas (ALL_TABLES, DBA_USERS, CDB_USERS, V$DATAFILE) y una diferencia:
| Vista | C##OPS_RO en CDB$ROOT | C##OPS_RO en FREEPDB1 | APP_ACADEMIA por academia_app |
|---|---|---|---|
| ALL_TABLES (ADMIN_ACADEMIA) | 0 | 0 | 1 |
| DBA_USERS | 37 | 47 | ORA-00942 |
| CDB_USERS (por CON_ID) | CON_ID 1: 37 y CON_ID 3: 47 | CON_ID 3: 47 | ORA-00942 |
| V$DATAFILE | 17 | 10 | ORA-00942 |

Explicación: Lo que devuelve cada vista depende del contenedor desde el que se consulta y de la identidad conectada. Por ejemplo, al consultar CDB_USERS con C##OPS_RO desde CDB$ROOT aparecen dos contenedores (CON_ID 1 con 37 usuarios y CON_ID 3 con 47), mientras que al entrar por FREEPDB1 la vista se limita solo a ese contenedor (CON_ID 3 con 47), igual que V$DATAFILE pasa de 17 datafiles en la raíz a 10 en la PDB. Por su parte, APP_ACADEMIA recibe ORA-00942 al consultar las vistas de administración (DBA_USERS, CDB_USERS, V$DATAFILE) porque no tiene acceso a ellas, pero sí ve 1 tabla en ALL_TABLES de ADMIN_ACADEMIA porque tiene permiso sobre esa tabla.

**10.** Lecturas lógicas por recorrido y DB time de 04-deltas; relación DB time y DB CPU:
En el delta de la sección 4 de 04-deltas, la carga de 10 recorridos de PEDIDO costó 5383 lecturas lógicas por recorrido (53 828 en total), 0,4 s de DB time, 0,34 s de DB CPU y 0,39 s de tiempo de reloj. La relación DB CPU / DB time es del 85 % (0,34 / 0,40), lo que indica que casi todo el tiempo empleado por la sesión en llamadas a la base fue tiempo de CPU y apenas hubo tiempo de espera (waits no ociosos).

### Partes F-G
**11.** Tres medidas de TBS_ACADEMIA_HIST antes de la carga y cuál usarías para alertar:
En `05-almacenamiento`, sección 2, línea 24, `TBS_ACADEMIA_HIST` tenía 10 MB asignados, 3,9 MB libres y podía crecer hasta 40 MB. Para alertar usaría el porcentaje ocupado respecto al máximo de 40 MB, porque con `AUTOEXTEND` todavía puede crecer más allá de los 10 MB asignados; así el aviso refleja mejor cuánto falta para alcanzar el límite.


**12.** Quién insertó y quién «pagó» en el ORA-01950; por qué ampliar el tablespace no resolvía el ORA-01536:
El script `scripts/lab6/05-almacenamiento.sql` lo ejecuté como `SYS`, pero quien pagaba el espacio era `CARGA_HIST`, porque era el dueño del segmento y tenía cuota inicial 0. Por eso el primer `INSERT` dio `ORA-01950`; después le asigné 2 MB de cuota, pero el siguiente intento dio `ORA-01536` al agotarla, aunque el tablespace todavía tenía espacio libre.


**13.** Tiempo suspendida la carga reanudable y evidencia en el alert log:
En `05-resumable`, la operación quedó `SUSPENDED` por `ORA-01536`, con un `TIMEOUT` de 180 segundos y `SUSPEND_TIME` a las 10:16:33. El DBA la revisó unos 12 segundos después y la aplicación terminó a las 10:16:48; por eso estimo que la suspensión duró cerca de 12 segundos, aunque no tengo una duración exacta registrada.


**14.** Filas, bloques y cuota antes y después del SHRINK; por qué el DELETE no devolvió el espacio:
En `05-hwm-shrink`, antes del `DELETE` había 20 000 filas y 2944 bloques, con 23 MB; después de borrar 18 000 filas quedaron 2000 filas, pero seguían los mismos 2944 bloques y 23 MB. Tras `SHRINK SPACE` quedaron 2000 filas, 304 bloques y 2,4 MB, que fue también la cuota consumida al final. Esto pasa porque el `DELETE` no baja por sí solo la HWM (marca de agua alta), así que los bloques por encima de esa marca no se devuelven hasta hacer el `SHRINK`.


**15.** Valores del perfil DEFAULT; dos límites de PRF_PERSONAS justificados:
En `06-gobierno-acceso`, `PRF_PERSONAS` limita los intentos fallidos a 3 para reducir el riesgo de que alguien pruebe muchas contraseñas, y deja la contraseña válida 90 días para obligar a renovarla periódicamente. También exige la función `ora12c_verify_function`, que ayuda a evitar contraseñas demasiado débiles; por eso rechazó `prueba_debil` con `ORA-28003` y `ORA-20000`, al tener menos de 8 caracteres.


**16.** Por qué Ana pudo leer ACA_MATRICULAS sin concesión por nombre; error al cambiar el nombre de un alumno:
En `06-probar-acceso`, Ana pudo leer `ACA_ESTUDIANTES` (20 000 filas) y `ACA_MATRICULAS` (60 000 filas) porque tenía el privilegio concedido a nivel de esquema, no una concesión individual por cada tabla. Pudo modificar `ESTADO`, pero al intentar cambiar el nombre recibió `ORA-41900` (línea 49) por falta de privilegio `UPDATE` sobre esa columna; al borrar también falló por falta de `DELETE` (línea 58).

### Partes H-I
**17.** Objetos invalidados en cada uno de los tres cambios de columna; por qué no con la columna nueva:
En `07-objetos`, al añadir una columna nueva no se invalidó ningún objeto, porque Oracle usa dependencias de grano fino y los objetos no dependían de esa columna. Al ampliar `email_institucional` quedó `V_CONTACTO_LAB6` como `INVALID`; al ampliar `nombres` se invalidaron `V_ACTIVOS_LAB6` y, por depender de ella, también `F_TOTAL_ACTIVOS_LAB6`.


**18.** Según los advisors, ¿mejora el DB time al duplicar la SGA?; tamaño de PGA con sobreasignaciones:
En `07-memoria`, sección 5, al duplicar la SGA a 3072 MB (`FACTOR 2`), el `ESTD_DB_TIME_FACTOR` sigue en 1 y las lecturas físicas estimadas son 28344, así que no se estima una mejora en el tiempo de base de datos. En la PGA, `OVERALLOC` vale 2 con 128 y 256 MB, pero pasa a 0 desde 384 MB, que es el primer tamaño probado sin sobreasignación.


**19.** Lecturas lógicas de la consulta de la aplicación según la traza (o tkprof) y línea que lo dice:
En `07-adr-trazas`, la consulta realizó 247 lecturas lógicas, según el campo `cr=247` de la línea 74 de la traza. El informe `tkprof` también muestra 247 en `Fetch` y en `total`; no uso el `cr=208` de `EXEC`, porque corresponde a otra fase de la ejecución.


**20.** Por incidente: evidencia clave, intervención y validación (una línea cada uno):
- INC-601:
- INC-602:
- INC-603:

## 10. Simulacro de examen 1Z0-182 (letra y Parte donde lo comprobé)
- S1: B (Parte F)
- S2: C (Parte C)
- S3: B (Parte C)
- S4: B y C (Parte C)
- S5: C (Parte C)
- S6: B (Parte C)
- S7: A (Parte D)
- S8: B (Parte D)
- S9: C (Parte D)
- S10: C (Parte D)
- S11: B (Parte E)
- S12: A y C (Parte E)
- S13: B (Parte F)
- S14: A y C (Parte F)
- S15: A y C (Parte F)
- S16: B (Parte F)
- S17: B (Parte G)
- S18: B (Parte G)
- S19: A y B (Parte H)
- S20: B (Parte H)
- S21: C (Parte H)
- S22: C (Parte I)
