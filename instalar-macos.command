#!/bin/bash
set -euo pipefail
cd -- "$(dirname "$0")"
source herramientas/macos-entorno.sh
[[ $# -eq 0 ]] || falla "Uso: /bin/bash instalar-macos.command"

printf 'Preparando la fábrica en macOS (%s).\n' "$arquitectura"
requisitos_render
mkdir -p "$entorno"
: > "$entorno/listo"

python_compatible() {
    "$1" -c 'import sqlite3, sys; assert sys.version_info >= (3, 11); sqlite3.connect(":memory:").execute("create virtual table prueba using fts5(texto)")' 2>/dev/null
}

if ! python_compatible "$entorno/python/bin/python"; then
    python_base=
    for candidato in "$prefijo_brew/bin/python3.13" python3 python3.13 python3.12 python3.11; do
        if python_compatible "$candidato"; then
            python_base="$candidato"
            break
        fi
    done
    [[ -n "$python_base" ]] ||
        falla "Instala Python 3.11 o posterior con SQLite FTS5 desde https://www.python.org/downloads/macos/ o con brew install python@3.13."
    "$python_base" -m venv --without-pip "$entorno/python" ||
        falla "No se pudo preparar Python en $entorno/python. Comprueba los permisos de la carpeta."
    python_compatible "$entorno/python/bin/python" || falla "El Python del entorno local no arranca."
fi

if ! detecta_codex; then
    [[ -z "${FABRICA_CODEX_BIN:-}" ]] || falla "El ejecutable indicado en FABRICA_CODEX_BIN no funciona."
    printf 'Instalando Codex CLI dentro del proyecto.\n'
    mkdir -p "$entorno/npm"
    if [[ -f "$entorno/npm/package-lock.json" ]]; then
        npm ci --prefix "$entorno/npm" --no-audit --no-fund || falla "No se pudo restaurar Codex CLI con npm."
    else
        npm install --prefix "$entorno/npm" --save-exact --no-audit --no-fund @openai/codex ||
            falla "No se pudo instalar Codex CLI con npm."
    fi
    detecta_codex || falla "Codex CLI no arranca en este equipo."
fi

while IFS= read -r version; do
    printf 'Preparando HyperFrames %s.\n' "$version"
    if [[ -n "${HYPERFRAMES_BROWSER_PATH:-}" ]]; then
        npx --yes "hyperframes@$version" --version || falla "No se pudo preparar HyperFrames $version."
    else
        npx --yes "hyperframes@$version" browser ensure ||
            falla "No se pudo preparar HyperFrames $version y su navegador. Revisa el README para elegir Chrome instalado."
    fi
done <<< "$versiones"

firma_entorno > "$entorno/listo.tmp"
mv -f "$entorno/listo.tmp" "$entorno/listo"
printf '\nSi hace falta iniciar sesión en Codex, ejecuta:\n  "%s" login\n' "$codex_bin"
printf 'Para arrancar, ejecuta: /bin/bash iniciar-macos.command\n'
