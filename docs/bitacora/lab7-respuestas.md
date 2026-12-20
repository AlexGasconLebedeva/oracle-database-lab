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
2. ¿Por qué FORCE es un puente y no la solución? ¿Qué ve el DBA en V$SQL que lo delata (FORCE_MATCHING_SIGNATURE)?

## Parte C · C04 · El informe que se desborda a TEMP
1. Bloques de TEMP, tipo de pasada y tiempo del informe antes y después. ¿Qué hacía el disparador de logon?
2. ¿Por qué el TOP 100 cabe en memoria y el informe completo no?

## Parte D · C07 · EXPLAIN PLAN frente al plan real
1. Copia el predicado que delata el problema en el plan real y explica de dónde sale.
2. Lecturas y p95 de V1 y V2. ¿Por qué EXPLAIN PLAN no lo vio?

## Parte D · C08 · E-Rows frente a A-Rows
1. Estimación y filas reales antes y después del grupo de columnas. ¿En qué línea del plan se separan por primera vez?
2. ¿Por qué el optimizador multiplicaba mal las dos selectividades?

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
