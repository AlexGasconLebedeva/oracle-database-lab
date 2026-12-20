# Laboratorio 7 · Respuestas · E006

<!--
CÓMO SE RELLENA
- Copia este archivo como docs/bitacora/lab7-respuestas.md y pon tu código en el título.
- Responde con TUS números: cada respuesta cita el archivo de evidencia de donde sale (docs/bitacora/lab7/evidencia/...).
  Una cifra sin evidencia no puntúa. Las cifras del PPTX son de referencia: las tuyas serán parecidas, no iguales.
- 3 a 6 líneas por pregunta. No pegues salidas enteras: el archivo de evidencia ya las tiene.
- No borres los títulos: scripts/lab7/09-verificacion-final.sh comprueba que están todos.
-->

## Parte B · C01 · Más sesiones no es más rendimiento

Q1. Rendimiento con 1, 2 y 8 sesiones
Con 1 sesión se obtuvieron 6,6 llamadas por segundo y un p95 de 161,1 ms. Con 2 sesiones se alcanzaron 11,6 llamadas por segundo y un p95 de 236 ms. Con 8 sesiones se consiguieron 11,8 llamadas por segundo, pero el p95 aumentó hasta 1.112,4 ms.
Recomendaría trabajar con 2 sesiones, porque se consigue un rendimiento bastante parecido al de 8 sesiones, pero con un tiempo de respuesta mucho menor. Al aumentar a 8 sesiones, las llamadas por segundo apenas mejoran, mientras que las peticiones tardan mucho más. Esto indica que añadir más sesiones no aporta una mejora significativa y provoca más esperas. Obtuve las cifras de rendimiento de los archivos C01_entender.txt, C01_observar.txt y C01_validar.txt, donde aparecen las llamadas por segundo y los percentiles p95 para las tres cantidades de sesiones.

Q2. Identifiqué el evento de espera dominante consultando el archivo C01_diagnosticar.txt, donde aparece resmgr:cpu quantum con 237 muestras, que representan el 74,1 % del total. Evento de espera dominante con 8 sesiones
El evento que domina es `resmgr:cpu quantum`, con 237 muestras y un 74,1 %. En Oracle Free significa que las sesiones están esperando a que el gestor de recursos les conceda su turno para utilizar la CPU. Esto indica que existe competencia por el tiempo de CPU cuando trabajan varias sesiones a la vez.

Q3. Comprobación de la ley de Little
Para comprobar la ley de Little utilizo la fórmula N = X × R, donde X representa las llamadas por segundo y R el tiempo medio de respuesta expresado en segundos. Para hacer los cálculos utilizo los valores de `MS_MEDIO`, no los del p95. Para comprobar la ley de Little utilicé los valores de llamadas por segundo y tiempo medio (MS_MEDIO) de las tres tandas, recogidos en C01_observar.txt.

* Con 1 sesión: 6,6 × 0,1477 = 0,975, aproximadamente 1.
* Con 2 sesiones: 11,6 × 0,1697 = 1,969, aproximadamente 2.
* Con 8 sesiones: 11,8 × 0,6628 = 7,821, aproximadamente 7,8.

Los resultados coinciden aproximadamente con la concurrencia de cada tanda. Por tanto, las mediciones de llamadas por segundo y tiempo medio de respuesta son coherentes con la concurrencia observada.

## Parte C · C03 · Literales y análisis completos
1. Análisis completos y tiempo con literales, con variables de enlace y con CURSOR_SHARING = FORCE (tus cifras).

Q4
Con literales, el tiempo fue de 3.580 ms y se produjeron 5.056 hard parses. Con FORCE, el tiempo bajó a 340 ms y hubo 28 hard parses. Usando variables bind, el tiempo fue de 240 ms y también hubo 28 hard parses (`C03_observar.txt`, líneas 22-24).

Las variables bind permiten reutilizar cursores en el shared pool, porque las consultas utilizan la misma estructura SQL y solo cambian los valores de los parámetros. Así se evita tener que analizar y crear un cursor distinto para cada literal. En los resultados se observa un cursor compartido con binds frente a 1.939 con literales. Además, con literales, el 86 % del tiempo se dedicó al análisis (`C03_diagnosticar.txt`, línea 13). Por tanto, bind consigue el menor tiempo de ejecución al facilitar la reutilización de cursores.

2. ¿Por qué FORCE es un puente y no la solución? ¿Qué ve el DBA en V$SQL que lo delata (FORCE_MATCHING_SIGNATURE)?

Q5
FORCE es un parche porque Oracle sustituye automáticamente los valores literales por variables bind, aunque la aplicación sigue enviando las consultas con literales. Esto se observa en el texto SQL que guarda Oracle, donde aparece `:"SYS_B_0"` (`C03_observar.txt`, sección «El texto que ha guardado Oracle»).

En la tanda con literales aparecen 1.897 `SQL_ID` distintos (`C03_diagnosticar.txt`, línea 21), mientras que con FORCE aparece un único `SQL_ID` con 5.000 ejecuciones. Esto hace que el problema de las múltiples versiones quede oculto para el DBA.

Además, FORCE puede perjudicar al optimizador porque sustituye todos los literales, incluso los que le ayudan a conocer la selectividad de los datos. Por ejemplo, si un valor aparece muchas veces en una columna y otro aparece muy pocas, el optimizador podría dejar de distinguirlos y elegir un plan de ejecución poco adecuado. Este riesgo se indica en `C03_observar.txt`, línea 39. Por eso, la solución definitiva es modificar la aplicación para que utilice variables bind desde el propio código.

## Parte C · C04 · El informe que se desborda a TEMP
1. Bloques de TEMP, tipo de pasada y tiempo del informe antes y después. ¿Qué hacía el disparador de logon?

Q6
En el modo LEGADO, la consulta tardó 3.000 ms, utilizó 5.456 bloques de TEMP y tenía configurada la política de área de trabajo `MANUAL`. El tipo de pasada fue `1 PASS` (`C04_observar.txt`, línea 12; `C04_diagnosticar.txt`, línea 13). Después del arreglo, con AUTO_COMPLETO, el tiempo bajó a 940 ms y no se utilizaron bloques de TEMP (`C04_observar.txt`, línea 13). Por tanto, la consulta pasó a ejecutarse unas 3,2 veces más rápido.

El problema era un disparador que fijaba la política en `MANUAL` y establecía `sort_area_size` en 1 MB (`C04_diagnosticar.txt`, líneas 28 y 38). Sin embargo, la instancia permitía ordenar en memoria con la PGA automática, cuyo `global memory bound` era de 100 MB (`C04_diagnosticar.txt`, línea 50). Tras corregir el disparador y dejar que Oracle gestionara automáticamente la memoria, las pasadas aparecen como `OPTIMAL` (`C04_observar.txt`, tabla de pasadas).

2. ¿Por qué el TOP 100 cabe en memoria y el informe completo no?

Q7
El TOP 100 tardó 130 ms, no utilizó bloques de TEMP y la operación fue `OPTIMAL` (`C04_observar.txt`, línea 14; `C04_validar.txt`, líneas 13 y 15). Además, necesitaba 0,0 MB de memoria óptima (`MB_OPTIMO`), frente a los 48 MB que necesitaba el informe completo (`C04_observar.txt`, tabla de pasadas; `C04_diagnosticar.txt`, línea 13).

La diferencia está en la cantidad de filas que hay que mantener durante el ordenamiento. El informe completo debe ordenar 1.000.000 de filas, mientras que el TOP 100 puede conservar únicamente las 100 mejores encontradas hasta ese momento y descartar las demás. Por eso necesita mucha menos memoria y puede completar el ordenamiento en memoria sin recurrir a TEMP. Esto sigue la idea del caso de reducir los datos antes de ordenarlos (`C04_observar.txt`, «Lo que debes retener», punto 3).

## Parte D · C07 · EXPLAIN PLAN frente al plan real
1. Copia el predicado que delata el problema en el plan real y explica de dónde sale.

Q8
En la versión V1, la consulta realizó 5.227 lecturas y tardó 64,92 ms. El plan real tenía el hash `2571571058` y utilizaba `TABLE ACCESS FULL`, es decir, recorría la tabla completa en lugar de aprovechar el índice (`C07_diagnosticar.txt`, líneas 13 y 33).

El problema estaba en la conversión del tipo de dato. La variable que recibía el valor era de tipo `NUMBER` (`C07_diagnosticar.txt`, línea 39), mientras que `CODIGO_POSTAL` se utiliza como texto. Como los tipos no coincidían, Oracle convirtió la columna con `TO_NUMBER` en vez de convertir el valor recibido al tipo de la columna. Esto se ve en el predicado `filter(TO_NUMBER("CODIGO_POSTAL")=:B1)` (`C07_diagnosticar.txt`, línea 44). Al aplicar una función sobre la columna, Oracle no pudo utilizar directamente el índice y terminó realizando un recorrido completo de la tabla.

2. Lecturas y p95 de V1 y V2. ¿Por qué EXPLAIN PLAN no lo vio?

Q9
En la versión V2, la consulta pasó a utilizar el índice. Las lecturas bajaron de 5.227 a 95 y el p95 mejoró de 62,1 ms a 3 ms (`C07_validar.txt`, líneas 12-14). El plan real tenía el hash `2982358210` y utilizaba el predicado de acceso `access("CODIGO_POSTAL"=:B1)`, sin convertir la columna (`C07_solucionar.txt`, líneas 24 y 38).

`EXPLAIN PLAN` no detectó el problema de V1 porque no ejecuta la consulta ni conoce el tipo real de la variable; en este caso, la trata como texto (`C07_entender.txt`, línea 42). Por eso su predicción no siempre refleja lo que ocurre al ejecutar la consulta. Para comprobarlo hay que consultar el cursor ejecutado con `DISPLAY_CURSOR`, que muestra el plan real (`C07_observar.txt`, línea 53).

En este caso, `EXPLAIN PLAN` predijo el mismo hash de plan que se obtuvo en V2, `2982358210`, con el predicado `access("CODIGO_POSTAL"=:CP)` (`C07_entender.txt`, líneas 24 y 38). Esto confirma que la predicción correspondía al plan correcto de V2, pero no revelaba el problema de tipos que aparecía en la ejecución de V1. Al corregir el tipo del parámetro, Oracle pudo utilizar el índice y reducir las lecturas y el tiempo de respuesta.

## Parte D · C08 · E-Rows frente a A-Rows
1. Estimación y filas reales antes y después del grupo de columnas. ¿En qué línea del plan se separan por primera vez?

Q10
Antes de aplicar la corrección, la estimación de filas (`E-Rows`) se desviaba de las filas reales (`A-Rows`). La primera diferencia importante aparecía en la línea 3, donde Oracle estimaba 3 filas, pero se obtenían 56. En la línea 4 estimaba 50 y también se obtenían 56 (`C08_diagnosticar.txt`, líneas 27-28). El plan tenía el hash `2405883318` (`C08_diagnosticar.txt`, línea 19).

Después de crear el grupo de columnas, en la línea 3 la estimación pasó a ser de 50 filas, frente a las 56 reales (`C08_solucionar.txt`, línea 42). En las líneas 1 y 2 las estimaciones fueron de 496 y 500 filas, frente a 599 reales (`C08_solucionar.txt`, líneas 40-41). El hash del plan no cambió (`C08_solucionar.txt`, línea 34). Por tanto, la mejora consistió en corregir las estimaciones del optimizador, no en cambiar el plan de ejecución.

2. ¿Por qué el optimizador multiplicaba mal las dos selectividades?

Q11
El problema estaba en que Oracle estimaba la selectividad de `CIUDAD` y `COMUNIDAD` como si fueran columnas independientes. Sin embargo, están relacionadas: cada ciudad pertenece a una sola comunidad. En los datos, `MAX_COMUNIDADES_POR_CIUDAD` es 1 (`C08_entender.txt`, líneas 17-19), pero la estimación independiente calcula aproximadamente 2,9 clientes cuando en realidad hay 56 (`C08_entender.txt`, líneas 11-13 y 32-34). Esto ocurre porque el optimizador multiplica las selectividades de ambas columnas sin tener en cuenta su relación y acaba subestimando las filas.

Para corregirlo, creé un grupo de estadísticas extendidas con `DBMS_STATS.CREATE_EXTENDED_STATS`, incluyendo las columnas `CIUDAD` y `COMUNIDAD` (`C08_solucionar.txt`). Así el optimizador puede considerar sus combinaciones en lugar de tratarlas como independientes. La validación muestra que la estimación pasó de 3 a 50 filas (`C08_validar.txt`, líneas 12-14). El grupo utiliza una extensión para `("CIUDAD","COMUNIDAD")` con `NUM_DISTINCT` de 2.000 (`C08_observar.txt`, líneas 12 y 18), basada en una columna virtual oculta que cuenta las combinaciones (`C08_observar.txt`, línea 25).

## Parte E · C12 · Estadísticas obsoletas
1. Filas según las estadísticas y reales; método de unión y lecturas antes y después.

Q12
Antes de actualizar las estadísticas, Oracle estimaba 100 filas (`E-Rows`), pero la ejecución devolvía unas 200.000 (`A-Rows`). La diferencia provocaba que eligiera un `NESTED LOOPS`, con 212.241 lecturas. El plan tenía el hash `3942147839` y el `SQL_ID` era `ffmscb8dkfswk` (`C12_diagnosticar.txt`, líneas 13, 19 y 24-28). Además, se habían realizado 200.000 `INSERTS`, las estadísticas indicaban `NUM_ROWS` 100 y aparecían como obsoletas (`STALE = YES`) (`C12_diagnosticar.txt`, líneas 46 y 52).

Después de recoger las estadísticas, Oracle estimó 200.000 filas y obtuvo 200.000 reales. Cambió el método de unión a `HASH JOIN` y las lecturas bajaron a 5.907; el nuevo plan hash fue `582079594` (`C12_solucionar.txt`, líneas 28 y 33-37). La validación confirma las estadísticas actualizadas y la reducción de 212.241 a 5.907 lecturas (`C12_validar.txt`, líneas 12-14). Por tanto, las estadísticas obsoletas provocaban una estimación muy inferior al número real de filas y llevaban a elegir un plan menos eficiente.

2. ¿Por qué la tarea automática no lo habría arreglado a tiempo? ¿Quién debe recoger y cuándo?

Q13
La tarea automática de recopilación de estadísticas está habilitada (`ENABLED`), así que el problema no es que esté desactivada (`C12_observar.txt`, línea 12). El problema es el horario: la ventana `MONDAY_WINDOW` empieza a las 22:00 y dura cuatro horas, por lo que termina a las 02:00 (`C12_observar.txt`, líneas 23-24). El caso pone como ejemplo una carga que termina a las 3:00: para entonces la ventana ya ha cerrado y la tarea no volverá a recoger estadísticas hasta la noche siguiente. Por eso, durante el día siguiente las estadísticas seguirían obsoletas y el informe de primera hora se ejecutaría con datos antiguos (`C12_observar.txt`, línea 35). En mi laboratorio, la carga se realizó a las 11:54 (`C12_entender.txt`).

El umbral de obsolescencia está configurado en `STALE_PERCENT = 10` (`C12_observar.txt`, línea 30). Para evitar que el informe utilice estadísticas antiguas, el proceso de carga debe recogerlas al terminar las inserciones, antes de generar el informe. La tarea automática puede seguir encargándose de la recopilación nocturna habitual (`C12_observar.txt`, línea 36).

## Parte E · C13 · El ciclo de estadísticas con red
1. Describe el ciclo que seguiste (pendientes, probar, publicar, restaurar, bloquear) con la vista que comprueba cada paso.

Q14
Primero dejé las estadísticas pendientes sin publicar, configurando `PUBLISH = FALSE` (`C13_solucionar.txt`, línea 12). Para comprobar la diferencia, consulté `DBA_TAB_STATISTICS`, que mostraba las estadísticas publicadas de las 12:00:12, y `DBA_TAB_PENDING_STATS`, que mostraba las pendientes de las 12:01:07 para una tabla de 1.000.000 de filas (`C13_solucionar.txt`, líneas 20-22 y 26-27).

Antes de publicarlas, probé su efecto sin que otras sesiones las vieran. Para ello, configuré `optimizer_use_pending_statistics = TRUE`, que hace que solo mi sesión utilice las estadísticas pendientes (`C13_solucionar.txt`, líneas 37-43). Después ejecuté `EXPLAIN PLAN` y consulté `PLAN_TABLE`: la estimación bajó de 250.000 filas, con las estadísticas anteriores (`C13_entender.txt`), a 185.277 con las pendientes (`C13_solucionar.txt`, líneas 45-49). Así comprobé que las nuevas estadísticas corregían la estimación antes de publicarlas.

Después publiqué las estadísticas con `PUBLISH_PENDING_STATS` y volví a dejar `PUBLISH = TRUE` (`C13_solucionar.txt`, líneas 63 y 67). Comprobé de nuevo `DBA_TAB_STATISTICS`: `LAST_ANALYZED` se había actualizado a las 12:01:07 y `STALE_STATS` indicaba que las estadísticas ya no estaban obsoletas (`C13_solucionar.txt`, líneas 73-75). La validación confirmó que la estimación de 185.277 coincidía con las filas reales, que el histograma era `FREQUENCY`, que no quedaban estadísticas pendientes y que `PUBLISH` estaba en `TRUE` (`C13_validar.txt`, líneas 12-15).

A continuación, revisé `DBA_TAB_STATS_HISTORY`, donde comprobé el historial de estadísticas y su retención de 31 días (`C13_observar.txt`, líneas 17-19 y 27). Después utilicé `RESTORE_TABLE_STATS` para volver a una versión anterior, tomando como referencia un momento de 60 segundos antes (`C13_observar.txt`, línea 33). Esta restauración sirve como vuelta atrás si publicar las estadísticas empeora el resultado: recuperé la versión anterior, que no tenía histograma. Lo comprobé en `DBA_TAB_COL_STATISTICS`, donde `HISTOGRAM` aparecía como `NONE` (`C13_observar.txt`, líneas 39 y 41).

Por último, bloqueé las estadísticas con `LOCK_TABLE_STATS` y consulté `DBA_TAB_STATISTICS`, donde la columna `STATTYPE_LOCKED` mostraba `ALL` (`C13_observar.txt`, líneas 47 y 55). Después las desbloqueé con `UNLOCK_TABLE_STATS` (`C13_observar.txt`, línea 74).

2. ¿Qué error obtuviste al recoger sobre estadísticas bloqueadas y cómo se recoge si de verdad hace falta?

Q15
Al intentar recoger estadísticas sobre una tabla cuyas estadísticas estaban bloqueadas, obtuve el error `ORA-20005: object statistics are locked (stattype = ALL)` (`C13_observar.txt`, línea 64). El bloqueo sirve para proteger las estadísticas de una tabla de trabajo frente a cambios de la tarea automática, como explica la idea 3 del caso. Si realmente necesito actualizarlas, puedo forzar la operación utilizando `force => TRUE`, como indica el caso (`C13_observar.txt`, líneas 100-101).

## Parte E · C14 · El índice invisible
1. Lecturas por apertura del panel antes y después. ¿Cómo probaste el índice sin que lo viera nadie más?

Q16
Antes de crear el índice, el panel necesitaba 24,9 ms y realizaba 5.265 lecturas por apertura (`C14_provocar.txt`, línea 20). Creé el índice como `INVISIBLE` y comprobé que estaba en estado `VALID` y tenía 3.206 bloques hoja (`C14_solucionar.txt`, líneas 9 y 17). Al ser invisible, Oracle siguió utilizando `TABLE ACCESS FULL`, con el mismo plan hash `2571571058` (`C14_solucionar.txt`, líneas 31 y 38).

Para probarlo sin que otras sesiones lo utilizaran, activé `optimizer_use_invisible_indexes = TRUE` únicamente en mi sesión (`C14_solucionar.txt`, línea 45). Así comprobé que Oracle podía usar el índice mediante `INDEX RANGE SCAN`, con el plan hash `2691093566` y 116 `Buffers` (`C14_solucionar.txt`, líneas 60, 65 y 68). Después volví a poner el parámetro en `FALSE` y publiqué el índice con `ALTER INDEX ... VISIBLE` (`C14_solucionar.txt`, líneas 78 y 84). Tras el cambio, el panel pasó a tardar 0,38 ms y a realizar 118 lecturas por apertura (`C14_solucionar.txt`, línea 94). La validación confirmó la mejora, comparando 118 lecturas frente a las 5.265 iniciales (`C14_validar.txt`, líneas 12-14).

2. Redo con el índice INVISIBLE y VISIBLE: ¿qué demuestra?

Q17
El consumo de redo fue de 9.008 KB sin índice, 10.403 KB con el índice invisible y 10.402 KB con el índice visible (`C14_observar.txt`, línea 9). Esto demuestra que un índice invisible también tiene coste al modificar datos: aunque no se utilice para las consultas de otras sesiones, Oracle debe mantenerlo durante las escrituras. Por tanto, hacerlo invisible permite probar su efecto en las consultas, pero no evita el coste de mantenimiento del índice (`C14_observar.txt`, línea 20).

La prueba se realiza en una sola sesión mediante `optimizer_use_invisible_indexes = TRUE` (`C14_observar.txt`, línea 21). Además, al diseñar un índice compuesto conviene colocar primero las columnas usadas en condiciones de igualdad y dejar al final la columna utilizada para el rango (`C14_observar.txt`, línea 23).

## Parte F · C17 · INC-604 con AWR, ASH y ADDM
1. SLI y SLO; p95 antes y después; instantáneas AWR que usaste.

Q18
Para evaluar el servicio utilicé las instantáneas AWR 47 y 48, correspondientes a las 12:41:18 y las 12:43:21 (`C17_provocar.txt`, líneas 7 y 12; `C17_entender.txt`, líneas 18-19). En V1 se registraron 3.750 llamadas, con un p50 de 63,9 ms y un p95 de 71,9 ms. El resultado incumplía el SLO, que exigía un p95 inferior a 20 ms (`C17_entender.txt`, línea 12).

Como referencia, la línea base `ANTES` registraba 3.611 ejecuciones, 73,66 ms y 5.318 lecturas (`C17_provocar.txt`, línea 20). Después del cambio, V2 consiguió reducir el p95 a 0,51 ms, frente a los 71,9 ms de V1 (`C17_validar.txt`, línea 5). Por tanto, V2 pasó a cumplir el objetivo de latencia.

2. ¿Qué dijeron ASH, AWR y ADDM, y qué no podían decirte? ¿Cuál fue el ÚNICO cambio?

Q19
ASH mostró que el SQL_ID `0dbx7196jdajy` acumulaba 233 muestras `ON CPU` y 34 muestras esperando por `resmgr:cpu quantum` (`C17_diagnosticar.txt`, líneas 14 y 16). Esto indicaba que la consulta consumía CPU y también sufría esperas para obtener tiempo de procesador. ADDM registró 325 segundos de `DB time` y 2,62 sesiones activas de media (`C17_diagnosticar.txt`, líneas 42-43). Entre sus hallazgos señaló el SQL principal, con un 96 %, el CPU Throttling, con un 24 %, y el código PL/SQL, también con un 24 % (`C17_diagnosticar.txt`, líneas 45-47). Además, recomendó ejecutar SQL Tuning Advisor sobre `0dbx7196jdajy` (`C17_diagnosticar.txt`, líneas 50-53).

AWR permitió situar el problema en el intervalo entre las instantáneas 47 y 48 (`C17_diagnosticar.txt`, línea 23). Identificó el bloque PL/SQL `4hyvggxmf6usw`, con 3 ejecuciones y 317,1 segundos, y la consulta `0dbx7196jdajy`, con 3.611 ejecuciones, 266 segundos y 5.318 lecturas por ejecución (`C17_diagnosticar.txt`, líneas 33-34). También registró el `INSERT` en `APP_LOG` y la propia ejecución de ADDM (`C17_diagnosticar.txt`, líneas 35-36). Sin embargo, ASH, AWR y ADDM mostraban dónde se concentraba la actividad y el coste, pero por sí solos no explicaban la causa exacta del problema ni demostraban qué cambio lo corregiría.

Al revisar el plan real, encontré un `TABLE ACCESS FULL` y el predicado `filter(TO_NUMBER("CODIGO_POSTAL")=:B1)` (`C17_diagnosticar.txt`, líneas 88 y 94). La causa era que en V1 el parámetro `P_CP` era `NUMBER`, mientras que en V2 era `VARCHAR2` (`C17_solucionar.txt`, líneas 17-18). El único cambio del despliegue fue llamar a `buscar_cp_v2(TO_CHAR(:cp))` (`C17_solucionar.txt`, línea 53). Así se evitó convertir la columna y V2 pudo utilizar el acceso por índice, con el plan hash `2982358210` y el predicado `access("CODIGO_POSTAL"=:B1)` (`C17_solucionar.txt`, líneas 35 y 49). La validación confirmó la mejora en latencia, capacidad y lecturas (`C17_validar.txt`, líneas 5-9).

## Parte F · C18 · SQL Plan Management
1. PLAN_HASH_VALUE y lecturas del lunes, del martes y con la línea base.

Q20
El lunes, la consulta utilizó el plan hash `1767728868`, con 189 lecturas y un tiempo de 5,5 ms (`C18_provocar.txt`, línea 5). El martes cambió al plan hash `2571571058`, que realizó 5.227 lecturas y tardó 20,8 ms (`C18_provocar.txt`, línea 11). Al revisar el plan del martes, comprobé que hacía un `TABLE ACCESS FULL` y estimaba 250.000 filas (`C18_diagnosticar.txt`, líneas 22 y 29). En cambio, el plan del lunes utilizaba un `INDEX RANGE SCAN` sobre `IX_T6_PED_ESTADO` (`C18_diagnosticar.txt`, líneas 47, 54 y 55).

Para recuperar el plan anterior, utilicé una línea base de SPM. Con ella, la consulta volvió al plan hash `1767728868` y realizó 191 lecturas, con un tiempo de 10,4 ms (`C18_solucionar.txt`, línea 44). La validación confirmó la reducción de 5.227 a 191 lecturas (`C18_validar.txt`, línea 15). Aunque el tiempo fue algo distinto al del lunes, las lecturas fueron prácticamente iguales, por lo que se recuperó el mismo plan.

2. ¿Qué hizo la evolución con el plan nuevo y por qué? ¿Qué queda pendiente para que no vuelva a pasar?

Q21
Cargué desde AWR el plan que se había utilizado el lunes, correspondiente a las instantáneas 52 y 53, y lo incorporé como línea base de SQL Plan Management (`C18_solucionar.txt`, líneas 28-29). La línea base `SQL_PLAN_0a27u7nan424ba00b9863` quedó aceptada y su origen fue `MANUAL-LOAD-FROM-AWR` (`C18_solucionar.txt`, línea 37). Comprobé que el informe utilizaba esa línea base para la sentencia (`C18_solucionar.txt`, línea 76).

Después, la evolución de SPM comparó el plan aceptado con un plan nuevo capturado automáticamente (`AUTO-CAPTURE`). El plan nuevo quedó como no aceptado, mientras que el plan anterior seguía aceptado (`C18_observar.txt`, líneas 13-14). La tarea `TASK_263`, de tipo `SPM EVOLVE`, realizó la comparación (`C18_observar.txt`, líneas 27 y 30). El resultado fue que el plan nuevo no superó el criterio de beneficio: su rendimiento fue 0,12962 veces el de la línea base, por lo que siguió sin aceptarse (`C18_observar.txt`, líneas 57-58 y 67-68).

Esto demuestra que SPM protege el plan que ya se ha probado y evita aceptar automáticamente uno nuevo que no ofrece una mejora (`C18_observar.txt`, línea 73). Sin embargo, queda pendiente corregir la causa del cambio de plan: las estadísticas de `ESTADO` se recogieron sin histograma (`HISTOGRAM = NONE`) porque la preferencia `METHOD_OPT` de `PEDIDO` era `FOR ALL COLUMNS SIZE 1` (`C18_provocar.txt`, línea 8; `C18_diagnosticar.txt`, líneas 66 y 68). El DBA debe revisar y corregir las estadísticas para evitar que vuelva a producirse el problema (`C18_observar.txt`, línea 76). Además, la sentencia debe analizarse con la cuenta de la aplicación, `T6_APP`, y no con `SYS`, ya que la evolución con `SYS` falla con `ORA-16963` (`C18_observar.txt`, línea 75).

## Parte G · Incidente 1 · INC-605
- **Síntoma (con números):**

El ticket indicaba que el informe tardaba aproximadamente un segundo. Sin embargo, la medición disponible antes del arreglo fue de 74,6 ms. Por tanto, el problema que pude medir claramente fue el coste de ejecución: 165.560 gets por ejecución.

Al revisar las estadísticas de `CESTA`, encontré `NUM_ROWS = 100` e `INSERTS = 156000`. La tabla había recibido 156.000 inserciones, un cambio del 156.000 % respecto a las 100 filas registradas, muy por encima del umbral de obsolescencia del 10 %. El optimizador estimaba 100 filas (`E-Rows`), mientras que la consulta devolvía unas 156.100 reales.

- **Playbook y pasos seguidos (herramientas y vistas):**

Primero ejecuté `incidente INC-605 romper` para provocar la avería y después `incidente INC-605 pistas` para consultar las indicaciones del caso. Ejecuté el informe desde la terminal 2 para obtener su `SQL_ID`, ya que inicialmente `t6 top 5 elapsed CESTA` no lo mostraba.

Después utilicé `t6 estad CESTA`, `t6 top 5 elapsed CESTA` y `t6 plan 5mwy25d0hcnu2` para revisar las estadísticas, las consultas más costosas y el plan de ejecución. Me fijé especialmente en `NUM_ROWS`, `INSERTS`, `STALE` y `LOCKED`, para comprobar el desfase entre las filas registradas y las inserciones, y si las estadísticas estaban obsoletas y bloqueadas.

- **Causa raíz:**

La carga de 156.000 filas hizo que las estadísticas de `CESTA` quedaran desactualizadas: seguían indicando `NUM_ROWS = 100`, aunque la consulta devolvía unas 156.100 filas. Por esa estimación tan baja, Oracle eligió `NESTED LOOPS`, recorriendo `CESTA` y realizando búsquedas por índice en `PEDIDO` para cada fila. Esto provocaba 165.560 gets por ejecución.

Además, las estadísticas estaban bloqueadas. La tarea automática de recopilación se salta las tablas con estadísticas bloqueadas, por lo que no podía actualizarlas y el optimizador continuaba trabajando con información antigua.

- **Arreglo aplicado (órdenes exactas) y por qué ese:**

Elegí desbloquear las estadísticas y recogerlas normalmente, en lugar de utilizar `force => TRUE`. Así se actualizan para corregir el problema actual y quedan desbloqueadas para que las futuras recopilaciones automáticas puedan mantenerlas al día después de nuevas cargas.

Primero entré en la PDB `FREEPDB1` y después ejecuté estas órdenes:

```sql
ALTER SESSION SET CONTAINER = FREEPDB1;

EXEC DBMS_STATS.UNLOCK_TABLE_STATS('T6','CESTA');

EXEC DBMS_STATS.GATHER_TABLE_STATS(ownname=>'T6', tabname=>'CESTA', estimate_percent=>DBMS_STATS.AUTO_SAMPLE_SIZE, method_opt=>'FOR ALL COLUMNS SIZE AUTO', cascade=>TRUE);
```

No elegí `force => TRUE` porque permite recoger las estadísticas aunque estén bloqueadas, pero no elimina el bloqueo. En este caso preferí desbloquearlas y dejarlas disponibles para las recopilaciones automáticas posteriores.

- **Verificación (archivo de evidencia con todo OK):**

Comprobé el resultado con el verificador `docs/bitacora/lab7/evidencia/incidentes/20261220T183938Z_INC-605_verificar.txt`, que mostró las tres comprobaciones `OK`. También contrasté los resultados con las salidas de `t6 top 5 elapsed CESTA` y `t6 plan 5mwy25d0hcnu2`.

Los gets bajaron de 165.560 a 5.726 por ejecución, y el plan cambió del hash `470663276` al `135156276`. Esto confirma que la recopilación de estadísticas permitió al optimizador elegir un plan mucho más eficiente. El verificador también mostró un mensaje `INFO` relacionado con el bloqueo; la tabla quedó desbloqueada a propósito para permitir que la tarea automática pueda mantener sus estadísticas actualizadas.

- **Prevención (qué evitaría que se repita):**

Mi política será dejar las estadísticas desbloqueadas para que la tarea automática pueda mantenerlas actualizadas después de futuras cargas. Solo las bloquearía temporalmente si necesitara proteger un plan o mantener estables las estadísticas durante un proceso controlado.

Si en algún caso decido bloquearlas, después de cada carga tendré que revisar si han quedado obsoletas y recogerlas manualmente. No debo dejar una tabla con estadísticas bloqueadas y antiguas, porque la tarea automática se las saltará y el optimizador podría seguir eligiendo planes ineficientes.


## Parte G · Incidente 2 · INC-609
- **Síntoma (con números):**

El informe de `PEDIDO` tardaba 8.312 ms y utilizaba TEMP durante su ejecución: aparecían valores de 30 MB y 3 MB en `Used-Tmp`. Esto ocurría a pesar de que la instancia tenía una PGA de 512 MB. La diferencia entre la memoria disponible en la instancia y los tamaños fijados para las áreas de trabajo (160 KB para ordenación y 320 KB para hash) apuntaba a una configuración incorrecta de las sesiones.

- **Playbook y pasos seguidos (herramientas y vistas):**

Primero ejecuté `romper` para provocar el incidente y después consulté `pistas` para conocer las comprobaciones necesarias. Ejecuté `t6 memoria`, cuyo resultado indicaba un acierto del 100 % con 512 MB de PGA, por lo que no parecía faltar memoria en la instancia. Después consulté `t6 plan` y observé que el informe utilizaba 30 MB y 3 MB de TEMP (`Used-Tmp`).

A continuación revisé `V$PARAMETER` desde la sesión de `T6_APP`. Encontré `workarea_size_policy = MANUAL`, `sort_area_size = 163840` y `hash_area_size = 327680`. Estos valores me llevaron a buscar el disparador que aplicaba esa configuración al iniciar sesión.

- **Causa raíz:**

La causa era el disparador `T6.TRG_SESION_APLICACION`, de tipo `SCHEMA`, con `TABLE_OWNER = T6_APP`. Por tanto, solo afectaba a las sesiones de esa cuenta, no a las de los demás usuarios. El disparador se ejecutaba después del inicio de sesión y aplicaba tres cambios mediante `ALTER SESSION`: establecía `workarea_size_policy = MANUAL`, `sort_area_size = 160 * 1024` (163840 bytes) y `hash_area_size = 160 * 2048` (327680 bytes). El código conservaba un comentario de 2019.

Al forzar la política `MANUAL`, Oracle dejaba de gestionar automáticamente las áreas de trabajo de esas sesiones y pasaban a mandar los tamaños fijados por `sort_area_size` y `hash_area_size`. Por eso las operaciones podían desbordarse a TEMP aunque la instancia tuviera 512 MB de PGA. Subir `pga_aggregate_target` no habría solucionado la causa: el asesor ya indicaba un acierto del 100 % y el problema estaba en la política manual impuesta por el disparador, no en la falta de PGA global.

- **Arreglo aplicado (órdenes exactas) y por qué ese:**

Elegí deshabilitar el disparador, porque eliminaba la causa para las nuevas sesiones de `T6_APP` sin cambiar la configuración global de memoria ni borrar el código del disparador.

Ejecuté en la base de datos:

```sql
ALTER TRIGGER t6.trg_sesion_aplicacion DISABLE;
```

La orden devolvió `Trigger altered.` con el prompt de las 18:52:16 y comprobé que aparecía como `DISABLED` con el prompt de las 18:52:24. Las horas corresponden al reloj del contenedor (18:52 allí equivale a 19:52 en Madrid).

- **Verificación (archivo de evidencia con todo OK):**

El archivo `docs/bitacora/lab7/evidencia/incidentes/20261220T185250Z_INC-609_verificar.txt` contiene la comprobación `OK` de que una sesión nueva de `T6_APP` trabaja con `AUTO`. El verificador también indica «una pasada: 0, varias: 0», por lo que no detecta desbordamientos a TEMP.

A las 18:52:29 consulté también los parámetros desde una sesión de `SYS`, donde aparecían `AUTO`, 131072 y 65536. Estos valores sirven como comparación de una sesión sin el disparador, pero no los utilizo como prueba de los parámetros de `T6_APP`: esa comprobación la aporta el `OK` del verificador.

No medí de nuevo el tiempo ni el uso de TEMP con el informe después del arreglo. Por tanto, no afirmo una mejora concreta en milisegundos. Los valores de 8.312 ms, 30 MB y 3 MB corresponden a la situación anterior al cambio.

- **Prevención (qué evitaría que se repita):**

La prevención consiste en no mantener disparadores de inicio de sesión que impongan políticas de memoria manuales a las sesiones de la aplicación sin una necesidad justificada. También conviene comprobar los parámetros efectivos desde una sesión nueva del usuario afectado, porque los cambios realizados por un disparador al iniciar sesión no se revierten al deshabilitarlo en una sesión que ya estaba abierta.

Este incidente muestra que aumentar la PGA de la instancia no soluciona una configuración incorrecta aplicada a nivel de sesión. La comprobación debe hacerse con una sesión nueva de `T6_APP` y con el informe real, diferenciando siempre las mediciones anteriores de las verificaciones posteriores al arreglo.


## Parte G · Incidente 3 · INC-610
- **Síntoma (con números):**

Varias pantallas de la aplicación empezaron a responder lentamente al mismo tiempo. En la consulta de `PEDIDO`, el plan actual hacía un `TABLE ACCESS FULL` con 13.841 gets y tardaba 327,5 ms para devolver una fila. En cambio, el plan que aparece en AWR en los snapshots 47, 49 y 50 utilizaba un índice y necesitaba aproximadamente 96 gets y 0,3 ms por ejecución. Esto supone unas 144 veces más lecturas lógicas. La diferencia de tiempo también es grande, aunque no es una comparación exacta: los 0,3 ms son una media de unas 32.000 ejecuciones y los 327,5 ms corresponden a una ejecución analizada.

- **Playbook y pasos seguidos (herramientas y vistas):**

Primero ejecuté `romper` para provocar el incidente y después consulté `pistas` para conocer las comprobaciones necesarias. Ejecuté `t6 salud`, que mostró un AAS cercano a cero y permitió descartar una carga general elevada como explicación de la lentitud.

Después consulté los parámetros. Mi primera búsqueda filtraba por `ISDEFAULT = 'FALSE'`, pero no encontró `optimizer_index_cost_adj`. Al consultarlo directamente por nombre vi que tenía el valor `4200`, aunque `ISDEFAULT` aparecía como `TRUE` y `ISMODIFIED` como `MODIFIED`. Por eso fue necesario buscarlo por nombre y revisar ambos campos. A continuación utilicé `t6 top` para localizar la consulta más costosa y `t6 plan` para examinar su plan de ejecución y sus lecturas.

- **Causa raíz:**

La causa era `optimizer_index_cost_adj = 4200` en la PDB. Este parámetro hace que el optimizador estime los accesos por índice como mucho más caros que con el valor predeterminado de 100; en este caso, los considera 42 veces más caros. Por ello descartaba el índice y elegía un `TABLE ACCESS FULL` sobre `PEDIDO`, aumentando mucho las lecturas lógicas.

Al ser un parámetro de la PDB, no afectaba únicamente a una consulta o pantalla, sino a todas las consultas de esa PDB cuyo plan dependía de la elección entre índices y accesos completos. Eso explica que varias pantallas se ralentizaran a la vez.

- **Arreglo aplicado (órdenes exactas) y por qué ese:**

Restablecí el parámetro con esta orden:

```sql
ALTER SYSTEM RESET optimizer_index_cost_adj SCOPE=BOTH;
```

La orden devolvió `System altered.` a las 19:01:10, según el reloj del contenedor (20:01:10 en Madrid). Elegí `RESET` en lugar de `SET optimizer_index_cost_adj = 100` porque no quería dejar guardado un valor explícito que coincidiera con el predeterminado. `RESET` elimina la configuración explícita del SPFILE de la PDB y permite que se aplique el valor predeterminado. Utilicé `SCOPE=BOTH` para aplicar el cambio en memoria y en el archivo de parámetros.

- **Verificación (archivo de evidencia con todo OK):**

El archivo `docs/bitacora/lab7/evidencia/incidentes/20261220T190132Z_INC-610_verificar.txt` contiene cuatro comprobaciones `OK`. La verificación se realizó a las 19:01:32, según el reloj del contenedor, después de provocar el incidente a las 18:54.

También comprobé los parámetros directamente:

- En `V$SYSTEM_PARAMETER`, el valor era `100` y `ISMODIFIED = FALSE`.
- En `V$SPPARAMETER`, `ISSPECIFIED = FALSE` para `CON_ID = 3`, correspondiente a la PDB. Esto confirma que el parámetro ya no estaba guardado explícitamente.

Al revisar el plan encontré dos hijos en memoria compartida. El hijo 0 tenía el plan malo, hash `2571571058`, con `TABLE ACCESS FULL`: era el plan que había elegido el optimizador con el parámetro alterado. El hijo 1 tenía el plan bueno, hash `2982358210`, con `INDEX RANGE SCAN` sobre `IX_T6_PED_CP` y `TABLE ACCESS BY INDEX ROWID BATCHED`. Este último coincide con el plan que AWR mostraba en los snapshots 47, 49 y 50.

Con el plan bueno, el coste bajó de 1453 a 94 y las lecturas, de 13.841 a 106 gets. La ejecución nueva tardó 3,3 ms. No comparo directamente ese tiempo con los 0,3 ms de AWR porque el primero corresponde a una ejecución y el segundo es una media de unas 32.000. La comparación de gets sí muestra claramente la recuperación del acceso por índice.

- **Prevención (qué evitaría que se repita):**

Para evitar que vuelva a ocurrir, cualquier cambio de parámetros de optimización debería quedar documentado, justificado y aprobado, indicando el motivo, el alcance, el valor anterior, el nuevo valor y cómo se va a validar. También conviene revisar periódicamente los parámetros no predeterminados de cada PDB y compararlos con una configuración de referencia.

Como comprobación preventiva, se podría consultar `V$SPPARAMETER` para localizar parámetros guardados explícitamente en la PDB:

```sql
SELECT name, value, isspecified, con_id
FROM v$spparameter
WHERE con_id = 3
  AND isspecified = 'TRUE'
ORDER BY name;
```

Esta consulta debería mostrar una entrada para `optimizer_index_cost_adj` cuando está guardado explícitamente, porque el verificador utiliza esa misma vista para comprobarlo. No ejecuté esta consulta antes del arreglo, así que la propongo como medida de prevención, no como una comprobación que haya realizado durante el incidente.

## Parte H · Reflexión
1. De todo el laboratorio, ¿qué cambio dio más mejora por menos riesgo? Justifícalo con tus números.

Q22
El cambio que más mejora consiguió con menos riesgo fue restablecer `optimizer_index_cost_adj` en el INC-610. Antes, la consulta utilizaba `TABLE ACCESS FULL` y necesitaba 13.841 gets; después volvió a utilizar el índice y bajó a 106 gets. Esto supone aproximadamente 131 veces menos lecturas lógicas. El plan pasó del hash `2571571058` al `2982358210`.
Considero que el riesgo fue relativamente bajo porque el cambio afectaba a un único parámetro de la PDB y podía revertirse restaurando su valor anterior, 4200, si los resultados no eran adecuados. Aun así, el cambio afectaba a todas las sesiones de la PDB y podía provocar que algunas consultas tuvieran que analizarse de nuevo. Elegí `ALTER SYSTEM RESET optimizer_index_cost_adj SCOPE=BOTH` en lugar de `SET ... = 100`, porque `RESET` elimina la configuración explícita del SPFILE y permite recuperar el valor predeterminado sin dejar un valor fijado. También descarté crear una línea base SPM para esa consulta, porque habría protegido un plan concreto, pero no habría corregido el parámetro que afectaba a las demás consultas.
2. Un caso no evaluable (sin ★) que hayas hecho y qué aprendiste de él (opcional, cuenta para la certificación).
