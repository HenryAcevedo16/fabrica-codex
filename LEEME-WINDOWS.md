# Fábrica de YouTube en Windows (local)

Esta edición usa Codex CLI y render local en Windows.
`panel/instalar.sh` es solo para la VPS Ubuntu: en Windows NO se usa.

## Instalación automática

Descomprime el proyecto en una carpeta y abre `instalar-windows.bat` con doble clic. Comprueba Python, Node.js, FFmpeg, Chrome y Codex CLI, instala lo que falta y prepara la versión de HyperFrames y su navegador.

WinGet está disponible a través de **Instalador de aplicaciones** en Microsoft Store. Windows puede pedir permiso antes de instalar algunos programas.

Para instalar y renderizar la escena de prueba en la misma ejecución, abre PowerShell en la carpeta y ejecuta `.\instalar-windows.bat -ProbarRender`.

## Arrancar
1. Abre una terminal nueva y ejecuta `codex login` si todavía no tienes sesión iniciada.
2. Abre `iniciar-windows.bat` con doble clic.
3. Entra en `http://127.0.0.1:8421` y configura tu contraseña del panel. Para generar un MP4 narrado, añade una clave de ElevenLabs, Fish Audio o Cartesia en **Ajustes → Cuentas**.

## Voces en español (por API)
Con ElevenLabs o Fish, el selector «Voz» del panel muestra las voces de TU cuenta, las que hablan español primero.
Pruébalo antes: `python herramientas\voz.py voces-api es-ES` (con la clave puesta) y debe listar nombres e ids.
ElevenLabs: las voces añadidas a tu cuenta (como Dan Dan) salen en la lista; con eleven_multilingual_v2 cualquiera habla español.
Fish: salen las tuyas y las públicas en español más valoradas. Si una voz no sale, pega su id en `--voz <id>`.

## Probar el render (hazlo antes de crear shorts)
    python herramientas\probar-render.py
Comprueba Node, ffmpeg, Chrome y GPU; renderiza una escena de prueba de 20 s y dice si usó GPU o CPU y cuánto tardó.

## Sonido (7 GB)
La biblioteca de música/efectos NO viene en el zip. Sin ella los vídeos salen sin música ni efectos.
Con la carpeta ya bajada: `python herramientas\biblioteca.py preparar <origen> sonidos` y, si la pones en otro sitio, `set FABRICA_SONIDOS=...`.

## Render con tu RX 9060 XT
Chrome usa la tarjeta con `--browser-gpu`; si no llega a ella cae a CPU solo (más lento, mismo resultado). Verás "GPU" o "CPU" en el registro.
Si falla con la tarjeta, prueba el render en CPU. HyperFrames se descarga con npm la primera vez.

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
