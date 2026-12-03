#!/bin/bash
set -euo pipefail
cd -- "$(dirname "$0")"
source herramientas/macos-entorno.sh
[[ $# -eq 0 || ( $# -eq 1 && "${1:-}" == --comprobar ) ]] ||
    falla "Uso: /bin/bash iniciar-macos.command [--comprobar]"

[[ -r "$entorno/listo" && "$(cat "$entorno/listo")" == "$(firma_entorno)" ]] ||
    falla "Ejecuta primero /bin/bash instalar-macos.command para preparar este equipo y las versiones del navegador."
python_local="$entorno/python/bin/python"
"$python_local" --version >/dev/null 2>&1 || falla "El Python local no está disponible. Ejecuta instalar-macos.command."
requisitos_render
detecta_codex || falla "Codex CLI no funciona. Ejecuta instalar-macos.command."
export FABRICA_CODEX_BIN="$codex_bin"

sonidos="${FABRICA_SONIDOS:-sonidos}"
if [[ ! -f "$sonidos/sonido.db" || ! -f "$sonidos/VERSION" || ! -d "$sonidos/musica" || ! -d "$sonidos/efectos" ]]; then
    printf 'Falta la biblioteca de música y efectos. Consulta el README para instalarla.\n' >&2
fi
if [[ "${1:-}" == --comprobar ]]; then
    printf 'Entorno listo para iniciar el panel.\n'
    exit 0
fi

printf 'Abre http://127.0.0.1:%s cuando arranque el panel.\n' "${NOCTURNO_PUERTO:-8421}"
exec "$python_local" panel/servidor.py
