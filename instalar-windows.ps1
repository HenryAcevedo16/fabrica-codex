param([switch]$ProbarRender)

$ErrorActionPreference = "Stop"
$env:HYPERFRAMES_NO_TELEMETRY = "1"
$env:DO_NOT_TRACK = "1"
$env:PYTHONUTF8 = "1"

function Actualiza-Path {
    $rutas = @(
        [Environment]::GetEnvironmentVariable("Path", "Machine")
        [Environment]::GetEnvironmentVariable("Path", "User")
        "$env:LOCALAPPDATA\Microsoft\WinGet\Links"
        "$env:APPDATA\npm"
        $env:Path
    )
    $env:Path = (($rutas -join ";") -split ";" | Where-Object { $_ } | Select-Object -Unique) -join ";"
}

function Detecta-Python {
    $ErrorActionPreference = "Continue"
    foreach ($nombre in @("py.exe", "python.exe")) {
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
    [bool](Get-Command ffmpeg.exe -ErrorAction SilentlyContinue) -and
        [bool](Get-Command ffprobe.exe -ErrorAction SilentlyContinue)
}

function Tiene-Chrome {
    foreach ($base in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)) {
        if ($base -and (Test-Path -LiteralPath (Join-Path $base "Google\Chrome\Application\chrome.exe") -PathType Leaf)) {
            return $true
        }
    }
    return $false
}

function Instala-Paquete([string]$Id) {
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    if (-not $winget) {
        throw "Falta WinGet. Instala o actualiza el Instalador de aplicaciones de Microsoft Store y vuelve a ejecutar este archivo."
    }
    Write-Host "Instalando $Id..."
    & $winget.Source install --id $Id --exact --source winget
    if ($LASTEXITCODE -ne 0) { throw "WinGet no pudo instalar $Id (codigo $LASTEXITCODE)." }
    Actualiza-Path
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
    Actualiza-Path
    $python = Detecta-Python
    if (-not $python) { Instala-Paquete "Python.Python.3.13"; $python = Detecta-Python }
    if (-not $python) { throw "Python 3.11 o superior sigue sin estar disponible." }
    if (-not (Tiene-Node)) { Instala-Paquete "OpenJS.NodeJS.LTS" }
    if (-not (Tiene-Node)) { throw "Hace falta Node.js 22 o superior con npm y npx." }
    if (-not (Tiene-FFmpeg)) { Instala-Paquete "Gyan.FFmpeg" }
    if (-not (Tiene-FFmpeg)) { throw "FFmpeg y ffprobe tienen que estar disponibles en el PATH." }
    if (-not (Tiene-Chrome)) { Instala-Paquete "Google.Chrome" }
    if (-not (Tiene-Chrome)) { throw "No se encontro Google Chrome despues de instalarlo." }

    $codex = Detecta-Codex
    if (-not $codex) {
        Write-Host "Instalando Codex CLI..."
        & npm.cmd install --global --no-fund --no-audit '@openai/codex'
        if ($LASTEXITCODE -ne 0) { throw "npm no pudo instalar Codex CLI." }
        $prefijo = & npm.cmd prefix --global
        if ($LASTEXITCODE -eq 0 -and $prefijo) { $env:Path += ";$prefijo" }
        Actualiza-Path
        $codex = Detecta-Codex
    }
    if (-not $codex) { throw "Codex se instalo, pero su comando no esta disponible." }
    & $codex --version
    if ($LASTEXITCODE -ne 0) { throw "Codex CLI no pudo arrancar." }

    $versiones = @("motor/plantilla/version-hyperframes.txt", "motor/demo/version-hyperframes.txt") |
        ForEach-Object { (Get-Content -LiteralPath $_ -Raw).Trim() } | Select-Object -Unique
    foreach ($version in $versiones) {
        if ($version -notmatch '^\d+\.\d+\.\d+([+-][\w.\-]+)?$') { throw "Version de HyperFrames no valida: $version" }
        Write-Host "Preparando HyperFrames $version y su navegador..."
        & npx.cmd --yes "hyperframes@$version" browser ensure
        if ($LASTEXITCODE -ne 0) { throw "No se pudo preparar el navegador de HyperFrames $version." }
    }
    if ($ProbarRender) {
        & $python herramientas/probar-render.py
        if ($LASTEXITCODE -ne 0) { throw "La prueba de render fallo. Revisa el mensaje anterior." }
    }
    Write-Host "Requisitos listos. Si todavia no tienes sesion, ejecuta codex login. Abre iniciar-windows.bat para usar el panel."
} catch {
    Write-Host "Instalacion incompleta: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
} finally {
    Pop-Location
}
