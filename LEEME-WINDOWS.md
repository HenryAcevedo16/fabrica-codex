# Fábrica de YouTube en Windows (local)

Esta edición usa Codex CLI y render local en Windows.
`panel/instalar.sh` es solo para la VPS Ubuntu: en Windows NO se usa.

## Instalación automática

Descomprime el proyecto en una carpeta donde puedas escribir y abre instalar-windows.bat con doble clic, o ejecútalo desde CMD. Conserva los programas compatibles y prepara HyperFrames y su navegador. Usa internet para descargar lo que falte.

En CMD, puedes comprobar qué programas ya tienes sin instalar ni descargar nada:

    instalar-windows.bat -SoloComprobar

Para preparar y probar también la generación de un MP4 de demostración:

    instalar-windows.bat -ProbarRender

## Requisitos y de dónde salen

| Requisito | Versión y detección | Instalación manual si hace falta |
|---|---|---|
| WinGet, para instalar los programas que falten | Windows 10 1809 o posterior, o Windows 11. `winget --version` | [Instalador de aplicaciones de Microsoft](https://learn.microsoft.com/windows/msix/app-installer/install-update-app-installer) |
| Python | 3.11 o superior. `python --version` o `py -3 --version` | `winget install --id Python.Python.3.13 --exact --source winget` o [python.org](https://www.python.org/downloads/windows/). Selecciona agregar Python al PATH si usas su instalador. |
| Node.js con npm y npx | 22 o superior. Se recomienda 24 LTS, usado en las pruebas del motor. `node --version`, `npm --version`, `npx --version` | `winget install --id OpenJS.NodeJS.LTS --exact --source winget` o [nodejs.org](https://nodejs.org/en/download) |
| FFmpeg y ffprobe | Compilación completa con ambos programas. El motor se probó con FFmpeg 8.1.2. `ffmpeg -version` y `ffprobe -version` | `winget install --id Gyan.FFmpeg --exact --source winget` o [compilaciones Windows enlazadas por FFmpeg](https://ffmpeg.org/download.html#build-windows). Si lo instalas a mano, agrega su carpeta bin al PATH. |
| Codex CLI | Versión vigente con `codex exec` y `codex app-server`. `codex --version` | `npm install -g @openai/codex` |
| HyperFrames y navegador de render | HyperFrames 0.8.61, fijada en el motor. El navegador compatible se descarga con HyperFrames. | `npx --yes hyperframes@0.8.61 browser ensure` |

El panel usa la biblioteca estándar de Python. NumPy es opcional para detectar fotogramas sueltos en el control de calidad. Compruébalo con `python -c "import numpy; print(numpy.__version__)"` e instálalo con `python -m pip install numpy`. Si arrancas con `py -3`, usa también `py -3 -m pip install numpy`.


## Arrancar
1. Abre una terminal nueva y ejecuta `codex login` si todavía no tienes sesión iniciada.
2. Abre `iniciar-windows.bat` con doble clic.
3. Entra en `http://127.0.0.1:8421` y configura tu contraseña del panel. Para generar un MP4 narrado, añade una clave de ElevenLabs, Fish Audio o Cartesia en **Ajustes → Cuentas**.

## Voces en español (por API)
Con ElevenLabs o Fish, el selector «Voz» del panel muestra las voces de TU cuenta, las que hablan español primero.
Pruébalo antes: `python herramientas\voz.py voces-api es-ES` (con la clave puesta) y debe listar nombres e ids.
ElevenLabs: las voces añadidas a tu cuenta (como Dan Dan) salen en la lista; con eleven_multilingual_v2 cualquiera habla español.
Fish: salen las tuyas y las públicas en español más valoradas. Si una voz no sale, pega su id en `--voz <id>`.

## Prueba opcional del render
    python herramientas\probar-render.py
Comprueba Node, ffmpeg, Chrome y GPU; renderiza una escena de prueba de 20 s y dice si usó GPU o CPU y cuánto tardó.

## Biblioteca de música y efectos

El ZIP trae el código. La biblioteca necesaria para producir con música y efectos se descarga aparte. Reserva unos 15 GB para guardar el paquete y extraerlo. En CMD, dentro de la carpeta del proyecto, ejecuta estas líneas una por una:

    if not exist sonidos mkdir sonidos
    curl.exe -fL -C - -o sonidos.tar.parte https://recursos.skilio.com/fabrica-sonidos/sonidos.tar

Si se interrumpe la descarga, repite la línea de curl.exe para reanudarla. Al terminar sin errores:

    tar.exe -xf sonidos.tar.parte -C sonidos && python herramientas\biblioteca.py estado sonidos

Espera a que termine la extracción y se muestren los totales antes de borrar sonidos.tar.parte. Si ya tienes la biblioteca preparada en otro disco, define `FABRICA_SONIDOS` como variable de usuario de Windows con la ruta de la carpeta que contiene sonido.db, VERSION, musica y efectos. Abre una terminal nueva para que el panel herede esa variable. Si tienes una biblioteca de origen, conviértela con `python herramientas\biblioteca.py preparar "C:\ruta\a\la\biblioteca" sonidos`.

## Navegador y render local

Si falla el navegador de HyperFrames, puedes usar una instalación reciente de [Chrome](https://www.google.com/chrome/) o [Edge](https://www.microsoft.com/edge/download). Define `HYPERFRAMES_BROWSER_PATH` como variable de usuario de Windows con la ruta completa a chrome.exe o msedge.exe. Abre una terminal nueva y vuelve a ejecutar el instalador o el panel.

La GPU es opcional. El render local puede usar CPU y tardar más. El inicio en Windows usa este equipo y funciona sin una cuenta de Vast.ai.


## Sin verificar
- Los IDs de voz de ElevenLabs (`VOCES_EL`) están escritos de memoria: usa un voice_id de tu cuenta.
- Con Fish los tiempos de palabra son aproximados.
- El ritmo (`atempo`) está calibrado para Cartesia.

## Codex CLI

- El panel usa la sesión del CLI en `CODEX_HOME` o `%USERPROFILE%\.codex`. En Ajustes → Cuentas puedes pulsar **Comprobar sesión** tras iniciar sesión.
- En Estudio, GPT-6.2 Sol está seleccionado de forma predeterminada. Puedes elegir GPT-6.2 Astra en la tarjeta del modelo. Al trabajar por consola, `fabrica.py nuevo --modelo ID` fija el modelo del encargo.
- Para usar perfiles separados, define `FABRICA_CUENTAS` con sus carpetas de `CODEX_HOME` separadas por punto y coma. Inicia sesión en cada perfil antes de elegirlo en el panel. Codex administra sus credenciales.
- Los cinco perfiles especializados están en `.codex/agents`. Si Codex solicita confianza para este proyecto, revisa el contenido y decídelo en el CLI. El flujo también puede completar esas tareas directamente si los perfiles no están disponibles.
- El tope configurable se aplica a la ventana semanal general si Codex la informa. La pantalla muestra porcentajes y reinicios cuando están disponibles. Los totales registrados incluyen voz y render y dejan sin importe la parte de Codex.
- Si instalas en un servidor, ejecuta `codex login --device-auth` como el mismo usuario del sistema que ejecuta el panel.
