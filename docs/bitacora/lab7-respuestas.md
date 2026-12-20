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
2. ¿Por qué la tarea automática no lo habría arreglado a tiempo? ¿Quién debe recoger y cuándo?

## Parte E · C13 · El ciclo de estadísticas con red
1. Describe el ciclo que seguiste (pendientes, probar, publicar, restaurar, bloquear) con la vista que comprueba cada paso.
2. ¿Qué error obtuviste al recoger sobre estadísticas bloqueadas y cómo se recoge si de verdad hace falta?

## Parte E · C14 · El índice invisible
1. Lecturas por apertura del panel antes y después. ¿Cómo probaste el índice sin que lo viera nadie más?
2. Redo con el índice INVISIBLE y VISIBLE: ¿qué demuestra?

## Parte F · C17 · INC-604 con AWR, ASH y ADDM
1. SLI y SLO; p95 antes y después; instantáneas AWR que usaste.
2. ¿Qué dijeron ASH, AWR y ADDM, y qué no podían decirte? ¿Cuál fue el ÚNICO cambio?

## Parte F · C18 · SQL Plan Management
1. PLAN_HASH_VALUE y lecturas del lunes, del martes y con la línea base.
2. ¿Qué hizo la evolución con el plan nuevo y por qué? ¿Qué queda pendiente para que no vuelva a pasar?

## Parte G · Incidente 1 · INC-6NN
- **Síntoma (con números):**
- **Playbook y pasos seguidos (herramientas y vistas):**
- **Causa raíz:**
- **Arreglo aplicado (órdenes exactas) y por qué ese:**
- **Verificación (archivo de evidencia con todo OK):**
- **Prevención (qué evitaría que se repita):**

## Parte G · Incidente 2 · INC-6NN
- **Síntoma (con números):**
- **Playbook y pasos seguidos (herramientas y vistas):**
- **Causa raíz:**
- **Arreglo aplicado (órdenes exactas) y por qué ese:**
- **Verificación (archivo de evidencia con todo OK):**
- **Prevención (qué evitaría que se repita):**

## Parte G · Incidente 3 · INC-6NN
- **Síntoma (con números):**
- **Playbook y pasos seguidos (herramientas y vistas):**
- **Causa raíz:**
- **Arreglo aplicado (órdenes exactas) y por qué ese:**
- **Verificación (archivo de evidencia con todo OK):**
- **Prevención (qué evitaría que se repita):**

## Parte H · Reflexión
1. De todo el laboratorio, ¿qué cambio dio más mejora por menos riesgo? Justifícalo con tus números.
2. Un caso no evaluable (sin ★) que hayas hecho y qué aprendiste de él (opcional, cuenta para la certificación).
