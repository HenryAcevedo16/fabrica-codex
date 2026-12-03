#!/bin/bash
# Entorno compartido por los dos .command. Compatible con Bash 3.2 de macOS.

falla() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

[[ "$(uname -s)" == Darwin ]] || falla "Este archivo se ejecuta en macOS."
arquitectura="$(uname -m)"
case "$arquitectura" in
    arm64) prefijo_brew=/opt/homebrew ;;
    x86_64)
        if [[ "$(sysctl -in sysctl.proc_translated 2>/dev/null || true)" == 1 ]]; then
            falla "Abre Terminal sin Rosetta y vuelve a ejecutar el instalador."
        fi
        prefijo_brew=/usr/local
        ;;
    *) falla "Arquitectura no prevista: $arquitectura." ;;
esac

entorno="$PWD/.fabrica-macos"
export PATH="$entorno/python/bin:$entorno/npm/bin:$PATH:$prefijo_brew/bin:$prefijo_brew/sbin:$prefijo_brew/opt/node@24/bin"
export MANOS_LOCAL=1 PYTHONUTF8=1 HYPERFRAMES_NO_TELEMETRY=1 DO_NOT_TRACK=1
export NOCTURNO_HOST=127.0.0.1

versiones_hf() {
    local archivo version
    for archivo in motor/plantilla/version-hyperframes.txt motor/demo/version-hyperframes.txt; do
        version="$(tr -d '\r\n' < "$archivo")" || return 1
        [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+([-+][a-zA-Z0-9.-]+)?$ ]] || return 1
        printf '%s\n' "$version"
    done
}

versiones="$(versiones_hf)" || falla "Revisa los archivos version-hyperframes.txt del motor."
versiones="$(printf '%s\n' "$versiones" | sort -u)"

requisitos_render() {
    if ! node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 22 ? 1 : 0)' 2>/dev/null &&
        [[ -x "$prefijo_brew/opt/node@24/bin/node" ]]; then
        export PATH="$prefijo_brew/opt/node@24/bin:$PATH"
    fi
    node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 22 ? 1 : 0)' 2>/dev/null &&
        npm --version >/dev/null 2>&1 && npx --version >/dev/null 2>&1 ||
        falla "Necesitas Node.js 22 o posterior con npm y npx. Instala el LTS desde https://nodejs.org/ o usa brew install node@24."
    ffmpeg -version >/dev/null 2>&1 && ffprobe -version >/dev/null 2>&1 ||
        falla "Necesitas FFmpeg y ffprobe. Puedes instalarlos con brew install ffmpeg."
    if [[ -n "${HYPERFRAMES_BROWSER_PATH:-}" && ! -x "$HYPERFRAMES_BROWSER_PATH" ]]; then
        falla "HYPERFRAMES_BROWSER_PATH debe apuntar al ejecutable de un navegador."
    fi
}

detecta_codex() {
    codex_bin="$(command -v "${FABRICA_CODEX_BIN:-codex}")" || return 1
    [[ -x "$codex_bin" ]] &&
        "$codex_bin" --version >/dev/null &&
        "$codex_bin" exec --help >/dev/null &&
        "$codex_bin" app-server --help >/dev/null
}

firma_entorno() {
    printf '%s\n' "$arquitectura" "$versiones" "${HYPERFRAMES_BROWSER_PATH:-}"
}
