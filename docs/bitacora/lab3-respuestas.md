# Laboratorio 3 — Respuestas de comprobación

## Docker

**1. Imagen frente a contenedor.** La imagen es la plantilla de solo lectura (en G2, `hello-world`; en G4, `alpine:3.20`). El contenedor es una instancia creada a partir de ella: en G4 `docker run -it --name prueba alpine:3.20 sh` creó el contenedor `prueba` desde la imagen `alpine`. De una misma imagen se pueden crear muchos contenedores.

**2. Por qué `nota.txt` desapareció en G5 y no en G6.** En G5 escribí el archivo en el sistema de archivos del contenedor, que es temporal: al hacer `docker rm prueba`, desapareció y `prueba2` partió de la imagen limpia. En G6 lo escribí en un volumen (`datos-prueba`), que vive fuera del contenedor, así que un contenedor nuevo lo encontró.

**3. `docker ps` y `docker ps -a`.** `docker ps` solo lista contenedores en marcha; `docker ps -a` lista también los detenidos. `Exited (0)` significa que el proceso principal terminó sin error; `Exited (1)` o mayor indica que terminó con error (a mí me pasó con `prueba2`, porque el último comando, `cat`, falló).

**4. Orden de puertos.** En `-p 8181:8181`, el primer número es el de mi equipo y el segundo el del contenedor (formato anfitrión:contenedor). Con `-p 80:8080` en el ejercicio de nginx, mi puerto 80 se reenviaría al 8080 del contenedor, donde nginx no escucha, y la página no cargaría.

**5. Oracle sigue en marcha y `hello-world` termina.** Un contenedor vive lo que vive su proceso principal. `hello-world` imprime su mensaje y termina; en Oracle el proceso principal es el motor de la base de datos, que no termina mientras no se detenga el contenedor.

**6. El digest.** Es la huella `sha256` exacta de la imagen. Lo registramos porque `:latest` apunta a versiones distintas según el día, y el digest permite saber con precisión qué versión instalé. El mío es `sha256:f5a1791bf5628fd1a97e07584ff5ac5537da5021c23e70f5083f48c8fcd6476e`.

**7. Qué borraría los datos de Oracle.** `docker volume rm oralab-26ai-data`. `docker rm oralab-26ai` solo borra el contenedor; los datos están en el volumen con nombre, que sobrevive, así que se puede crear otro contenedor y recuperarlos.

## Git, organización y evidencia

**8. Por qué en el repositorio, con Issue, branch y PR.** Porque instalar un entorno es un cambio de infraestructura: debe ser reproducible, verificable por otra persona y quedar documentado. Una carpeta aparte perdería la conexión con GitHub, el historial y la protección de `main`, y el entorno acabaría siendo un servidor irrepetible hecho a mano (*snowflake server*).

**9. `source` frente a `bash`.** `bash script.sh` ejecuta el script en una terminal hija que desaparece al terminar, así que las variables se pierden. `source script.sh` lo ejecuta en mi propia terminal y las variables y la función `ts` quedan disponibles. Por eso `00-config.sh` se carga con `source`.

**10. El nombre `20260915T091230Z_02-docker.script.log`.** `20260915T091230Z` es la fecha y hora en UTC (formato ISO 8601 compacto, la `Z` indica UTC); `02` es el número del paso que la produjo; `docker` es la descripción en kebab-case; `script.log` indica que es una salida de terminal (`spool.log` sería una sesión SQL).

**11. `.gitattributes`.** Declara que los `.sh`, `.sql` y `.md` usan finales de línea LF. Evita que un script creado en Windows (CRLF) falle en Linux con errores como `$'\r': command not found` y que los diffs se llenen de cambios invisibles.

**12. Merge commit en lugar de squash.** Cada commit corresponde a una Parte del laboratorio y tiene valor propio: permite ver cuándo y cómo se verificó cada herramienta. Un squash los reduciría a uno solo y perdería ese historial paso a paso.

## Seguridad

**13. Las cuatro capas.** (1) Añadir `config/.env` al `.gitignore` antes de crearlo; (2) una plantilla versionada, `config/.env.example`, sin secretos; (3) mi archivo real `config/.env`, local, verificado con `git check-ignore -v`; (4) cargar las variables con `set -a; source config/.env; set +a`, sin teclear nunca la contraseña. Si me saltara la primera, un `git add` podría subir el `.env` con la contraseña, que quedaría para siempre en el historial.

**14. Por qué no escribirla en el comando `docker run`.** Todo lo que se teclea queda en `~/.bash_history` en texto plano, aunque el script no se suba a Git. Usando `"$ORACLE_PWD"`, en el historial solo queda el nombre de la variable.

**15. Contraseña en un commit ya publicado.** No basta con borrarla en un commit nuevo, porque sigue en el historial. Hay que darla por comprometida y rotarla (cambiarla, recrear el contenedor con otra) y avisar al docente para limpiar la branch.

## Oracle y herramientas

**16. SPOOL y `@archivo.sql` con `sqlplus` dentro del contenedor.** `sqlplus` se ejecuta dentro del contenedor: un `SPOOL` escribiría el archivo en el sistema de archivos del contenedor, no en mi repositorio, y `@archivo.sql` buscaría el archivo dentro del contenedor, donde no existe (`SP2-0310`). Lo resolví con `docker exec -i ... < archivo.sql | tee log`, que lee el archivo y guarda la salida desde mi equipo.

**17. `WHENEVER SQLERROR EXIT SQL.SQLCODE`.** Detiene el script en la primera sentencia que falla y devuelve el código de error. Sin esa línea, SQL*Plus seguiría ejecutando las siguientes sobre un estado a medias, y el script `08` no se enteraría del fallo.

**18. Migraciones.** Una migración es un script SQL versionado y numerado que lleva la base de datos de un estado al siguiente. V000 y V001 no se editan una vez aplicadas porque otros entornos ya las ejecutaron: si algo hay que corregir, se crea una migración nueva, para que todos reconstruyan la base en el mismo orden.

**19. `FREEPDB1` y no `FREE` ni un SID.** `FREEPDB1` es el servicio de la base de datos de trabajo (una PDB). `FREE` o el SID llevan al contenedor raíz (CDB), y en SQL Developer provocan errores como `ORA-12505`.

**20. SQLcl y SQL*Plus.** SQLcl es la herramienta moderna: autocompletado, historial, formato automático, conexiones guardadas y `SPOOL` directo en mi equipo. SQL*Plus existe en cualquier servidor Oracle desde hace décadas y a veces es lo único disponible, por eso un DBA debe dominar ambas.

## Entorno de trabajo

**21. De Git Bash a Ubuntu en WSL 2.** Git Bash es una emulación: convierte rutas `/opt/...` en rutas de Windows y rompe argumentos de Docker, necesita trucos como `winpty` para las terminales interactivas y no trae utilidades como `free`, `ss` o `htop`. En Ubuntu no hay emulación, y los comandos son los mismos que en un servidor real.

**22. Clonar en `~` y bash frente a zsh.** Trabajar en `/mnt/c/...` cruza dos sistemas de archivos, haciendo Git y Docker mucho más lentos, y no conserva los permisos de Linux ni los finales de línea. Recomendamos bash para los scripts porque es la shell que existe en todos los servidores, y así un comando escrito a mano y uno dentro de un script se comportan igual.
