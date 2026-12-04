param([switch]$ProbarRender, [switch]$SoloComprobar)

$ErrorActionPreference = "Stop"
$env:HYPERFRAMES_NO_TELEMETRY = "1"
$env:DO_NOT_TRACK = "1"
$env:PYTHONUTF8 = "1"

function Actualiza-Path {
    $rutas = @(
        [Environment]::GetEnvironmentVariable("Path", "Machine")
        [Environment]::GetEnvironmentVariable("Path", "User")
        "$env:LOCALAPPDATA\Microsoft\WinGet\Links"
        "$env:ProgramFiles\WinGet\Links"
        "$env:APPDATA\npm"
        $env:Path
    )
    $env:Path = (($rutas -join ";") -split ";" | Where-Object { $_ } | Select-Object -Unique) -join ";"
}

function Detecta-Python {
    $ErrorActionPreference = "Continue"
    foreach ($nombre in @("python.exe", "py.exe")) {
        $app = Get-Command $nombre -ErrorAction SilentlyContinue
        if (-not $app) { continue }
        $opciones = @()
        if ($nombre -eq "py.exe") { $opciones = @("-3") }
        $ruta = & $app.Source @opciones -c "import sys; assert sys.version_info >= (3, 11); print(sys.executable)" 2>$null
        if ($LASTEXITCODE -eq 0 -and $ruta -and (Test-Path -LiteralPath $ruta -PathType Leaf)) {
            return $ruta
        }
    }
}

function Tiene-Node {
    $ErrorActionPreference = "Continue"
    $node = Get-Command node.exe -ErrorAction SilentlyContinue
    if (-not $node) { return $false }
    $version = & $node.Source --version 2>$null
    return ($LASTEXITCODE -eq 0 -and $version -match '^v(\d+)\.' -and [int]$Matches[1] -ge 22 -and
        [bool](Get-Command npm.cmd -ErrorAction SilentlyContinue) -and [bool](Get-Command npx.cmd -ErrorAction SilentlyContinue))
}

function Tiene-FFmpeg {
    $ErrorActionPreference = "Continue"
    foreach ($nombre in @("ffmpeg.exe", "ffprobe.exe")) {
        $app = Get-Command $nombre -ErrorAction SilentlyContinue
        if (-not $app) { return $false }
        & $app.Source -version 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) { return $false }
    }
    $true
}

function Instala-Paquete([string]$Id) {
    if ($SoloComprobar) { throw "Falta $Id. Ejecuta instalar-windows.bat para instalarlo." }
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    if (-not $winget) {
        throw "Falta WinGet. Instala o actualiza el Instalador de aplicaciones de Microsoft Store y vuelve a ejecutar este archivo."
    }
    Write-Host "Instalando $Id..."
    & $winget.Source install --id $Id --exact --source winget
    if ($LASTEXITCODE -ne 0) { throw "WinGet no pudo instalar $Id (codigo $LASTEXITCODE)." }
    Actualiza-Path
}

function Agrega-PathNpm {
    $ErrorActionPreference = "Continue"
    $prefijo = & npm.cmd prefix --global 2>$null
    if ($LASTEXITCODE -eq 0 -and $prefijo -and (($env:Path -split ";") -notcontains $prefijo)) {
        $env:Path += ";$prefijo"
    }
}

function Detecta-Codex {
    if ($env:FABRICA_CODEX_BIN) {
        return (Get-Command $env:FABRICA_CODEX_BIN -ErrorAction Stop).Source
    }
    $codex = Get-Command codex.exe, codex.cmd -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($codex) { return $codex.Source }
}

Push-Location -LiteralPath $PSScriptRoot
try {
    if ($SoloComprobar -and $ProbarRender) { throw "Usa -SoloComprobar o -ProbarRender por separado." }
    Actualiza-Path
    $python = Detecta-Python
    if (-not $python) { Instala-Paquete "Python.Python.3.13"; $python = Detecta-Python }
    if (-not $python) { throw "Python 3.11 o superior sigue sin estar disponible." }
    if (-not (Tiene-Node)) { Instala-Paquete "OpenJS.NodeJS.LTS" }
    if (-not (Tiene-Node)) { throw "Hace falta Node.js 22 o superior con npm y npx." }
    if (-not (Tiene-FFmpeg)) { Instala-Paquete "Gyan.FFmpeg" }
    if (-not (Tiene-FFmpeg)) { throw "FFmpeg y ffprobe tienen que estar disponibles en el PATH." }
    Write-Host "Python, Node.js con npm/npx, FFmpeg y ffprobe disponibles."

    Agrega-PathNpm
    $codex = Detecta-Codex
    if (-not $codex) {
        if ($SoloComprobar) { throw "Falta Codex CLI. Ejecuta instalar-windows.bat para instalarlo." }
        Write-Host "Instalando Codex CLI..."
        & npm.cmd install --global --no-fund --no-audit '@openai/codex'
        if ($LASTEXITCODE -ne 0) { throw "npm no pudo instalar Codex CLI." }
        Actualiza-Path
        Agrega-PathNpm
        $codex = Detecta-Codex
    }
    if (-not $codex) { throw "Codex se instalo, pero su comando no esta disponible." }
    & $codex --version
    if ($LASTEXITCODE -ne 0) { throw "Codex CLI no pudo arrancar." }

    $versiones = @("motor/plantilla/version-hyperframes.txt", "motor/demo/version-hyperframes.txt") |
        ForEach-Object { (Get-Content -LiteralPath $_ -Raw).Trim() } | Select-Object -Unique
    foreach ($version in $versiones) {
        if ($version -notmatch '^\d+\.\d+\.\d+([+-][\w.\-]+)?$') { throw "Version de HyperFrames no valida: $version" }
    }
    if ($env:HYPERFRAMES_BROWSER_PATH -and -not (Test-Path -LiteralPath $env:HYPERFRAMES_BROWSER_PATH -PathType Leaf)) {
        throw "HYPERFRAMES_BROWSER_PATH debe apuntar al ejecutable de Chrome o Edge."
    }
    if (-not $SoloComprobar) {
        foreach ($version in $versiones) {
            if ($env:HYPERFRAMES_BROWSER_PATH) {
                Write-Host "Preparando HyperFrames $version con el navegador configurado..."
                & npx.cmd --yes "hyperframes@$version" --version
            } else {
                Write-Host "Preparando HyperFrames $version y su navegador..."
                & npx.cmd --yes "hyperframes@$version" browser ensure
            }
            if ($LASTEXITCODE -ne 0) { throw "No se pudo preparar HyperFrames $version. Revisa la salida de npm o la seccion de navegador en LEEME-WINDOWS.md." }
        }
    } else {
        Write-Host "Comprobacion local de programas lista. HyperFrames $($versiones -join ', ') y el render se comprueban con -ProbarRender."
    }

    $sonidos = $env:FABRICA_SONIDOS
    if (-not $sonidos) { $sonidos = Join-Path $PSScriptRoot "sonidos" }
    if (@("sonido.db", "VERSION", "musica", "efectos") | Where-Object { -not (Test-Path -LiteralPath (Join-Path $sonidos $_)) }) {
        Write-Warning "Para producir videos con musica y efectos, instala la biblioteca segun LEEME-WINDOWS.md."
    } else {
        Write-Host "Biblioteca de sonido detectada en $sonidos."
    }

    if ($ProbarRender) {
        & $python herramientas/probar-render.py
        if ($LASTEXITCODE -ne 0) { throw "La prueba de render fallo. Revisa el mensaje anterior." }
    }
    Write-Host "Abre una terminal nueva. Si falta la sesion de Codex, ejecuta codex login."
    Write-Host "Abre iniciar-windows.bat y configura un proveedor de voz en Ajustes > Cuentas."
} catch {
    Write-Host "Instalacion incompleta: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
} finally {
    Pop-Location
}
