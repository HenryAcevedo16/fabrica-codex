# Fábrica de YouTube

Shorts animados con IA mientras duermes. Escribes una idea (o eliges un nicho y te la propone), y la fábrica investiga la
historia, escribe el guion, pone la voz, monta las escenas 3D, elige música y efectos y te deja el vídeo vertical de
60 a 80 s, con 70 s como objetivo, listo para Shorts, TikTok y Reels, con su descripción y sus créditos.

## Windows

Abre `instalar-windows.bat` para preparar los programas y el render local. La [guía de Windows](LEEME-WINDOWS.md)
incluye la configuración de Codex y la voz, y la descarga por separado de la biblioteca de música y efectos.

## macOS

Desde Terminal, abre la carpeta del proyecto con `cd "/ruta/a/fabrica-codex"`. Instala Python 3.11 o posterior con SQLite FTS5, Node.js 22 o posterior con npm y npx (se recomienda Node.js 24 LTS) y FFmpeg con ffprobe. Si ya usas [Homebrew](https://docs.brew.sh/Installation), puedes instalarlos con `brew install python@3.13 node@24 ffmpeg`. En Apple Silicon, abre Terminal de forma nativa. En Intel, necesitas versiones x86_64 compatibles con tu versión de macOS. En ese caso, comprueba qué paquetes están disponibles antes de instalar.

1. **Instalar.** Ejecuta `/bin/bash instalar-macos.command`. Crea el entorno Python en `.fabrica-macos/`, reutiliza Codex CLI si lo tienes y, si hace falta, lo instala dentro del proyecto. Prepara las versiones de HyperFrames fijadas en el motor y su navegador. Al terminar, muestra el comando para iniciar sesión en Codex.
2. **Iniciar.** Ejecuta `/bin/bash iniciar-macos.command` y abre la dirección que aparece en Terminal. Crea la contraseña del panel y añade un proveedor de voz en **Ajustes → Cuentas**. El render corre en el Mac. Añade `--comprobar` al comando de inicio si solo quieres revisar el entorno.

Si prefieres abrirlos desde Finder, concede permiso de ejecución una vez con `chmod +x instalar-macos.command iniciar-macos.command`.

Si HyperFrames no puede preparar su navegador, instala [Chrome para tu Mac](https://www.google.com/chrome/) y, en la misma sesión de Terminal donde vas a instalar e iniciar, exporta su ruta:

```bash
export HYPERFRAMES_BROWSER_PATH="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
/bin/bash instalar-macos.command
```

La biblioteca de música y efectos se descarga aparte. Si ya tienes una copia, colócala en `sonidos/` o exporta `FABRICA_SONIDOS` con su ruta antes de iniciar. Para descargarla en la carpeta del proyecto, reserva unos 15 GB y ejecuta:

```bash
mkdir -p sonidos
curl -fL -C - -o sonidos.tar.parte https://recursos.skilio.com/fabrica-sonidos/sonidos.tar &&
  tar -xf sonidos.tar.parte -C sonidos &&
  .fabrica-macos/python/bin/python herramientas/biblioteca.py estado sonidos
```

## Qué necesitas en una VPS

- Una **VPS con Ubuntu 24.04**: una KVM 2 de Hostinger va sobrada (2 núcleos, 8 GB).
- Una cuenta de ChatGPT con acceso a **Codex**: es el director de cada vídeo.
- Una clave de **Cartesia** (la voz; el plan de 5 $ al mes da para unos 70 vídeos).
- Una cuenta de **Vast.ai** con saldo (el render en GPU por minutos: unos céntimos por vídeo).

La música y los efectos no piden nada: la fábrica trae su propia biblioteca de sonido (unos mil temas instrumentales y
unos ocho mil efectos, con licencias Creative Commons que permiten monetizar) y Codex elige de ahí en cada vídeo. La
atribución va sola en la descripción.

## Instalar en Ubuntu

En la consola web de tu VPS (en Hostinger: **VPS → Consola web**, como root), pega:

```bash
curl -fsSL https://recursos.skilio.com/fabrica-youtube/instalar.sh | bash
```

El instalador y el código se pueden leer antes de lanzarlos: están en esa misma carpeta (`instalar.sh` y
`fabrica-de-youtube.tar.gz`, que deja ahí `panel/empaquetar.py`). Tarda unos 7 minutos (la biblioteca de sonido son 6,6 GB). Al terminar te da un enlace: ábrelo, crea tu contraseña y el panel te guía por lo demás (conectar
Codex con el comando de terminal `codex login`, y pegar las claves de Cartesia y Vast.ai).

## Después

| Orden (en la consola de la VPS) | Qué hace |
|---|---|
| `fabrica estado` | Cómo está el panel |
| `fabrica enlace` | El enlace para crear la contraseña, si lo perdiste |
| `fabrica actualizar` | Baja la última versión (tus vídeos, claves y ajustes no se tocan) |
| `fabrica reiniciar` | Reinicia el panel (los vídeos en marcha siguen) |
| `fabrica registro` | Lo último que ha pasado |

## Cómo está hecho

- `panel/`: el panel web (Python estándar y HTML/CSS/JS sin compilar) y su instalador.
- `fabrica.py`: lanza y sigue cada vídeo; cada uno es una sesión de Codex que sigue `.agents/skills/short-animado/`.
- `formato/BIBLIA.md`: lo que hace que el formato funcione (guion, imagen, sonido) y la lista de comprobación.
- `motor/`: el motor de render (three.js sobre HyperFrames): mundos 3D de dibujos, personajes, cámara y subtítulos.
- `herramientas/`: la voz (Cartesia), el sonido (la biblioteca, `sonidos/`), las fotos de comprobación, las máquinas de
  Vast.ai, la mezcla y los idiomas (57 acentos de 40 idiomas, cada uno con su narrador nativo).

## Créditos

three.js (MIT), las tipografías Nunito y Noto Sans (SIL OFL 1.1), las banderas de flag-icons (MIT) y los iconos de marca de
Simple Icons (CC0) y de cada servicio. Las marcas son de sus dueños. Detalle en `motor/CREDITOS.md`.
