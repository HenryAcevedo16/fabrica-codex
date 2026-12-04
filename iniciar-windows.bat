@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
rem ---- Ajustes (edita estas líneas) ----
set MANOS_LOCAL=1
rem Proveedor automático según las claves guardadas en el panel.
rem set VOZ_PROVEEDOR=elevenlabs
rem set VOZ_PROVEEDOR=fish
rem set FABRICA_CODEX_MODELO=
rem set FABRICA_SONIDOS=E:\fabrica\sonidos
set PYTHONUTF8=1
set HYPERFRAMES_NO_TELEMETRY=1
set DO_NOT_TRACK=1
rem Las claves NO van aquí: pégalas en el panel (pantalla de claves) o ponlas como variables de usuario de Windows.
rem --------------------------------------
set "FABRICA_PY=python"
python -c "import sys; sys.exit(sys.version_info < (3, 11))" >nul 2>nul || set "FABRICA_PY=py -3"
%FABRICA_PY% -c "import sys; sys.exit(sys.version_info < (3, 11))" >nul 2>nul || (echo Falta Python 3.11 o superior. Ejecuta instalar-windows.bat. & pause & exit /b 1)
for %%C in (node npm.cmd npx.cmd ffmpeg ffprobe) do (
  where %%C >nul 2>nul || (echo Falta %%C. Ejecuta instalar-windows.bat y abre una terminal nueva. & pause & exit /b 1)
)
set "PATH=%PATH%;%APPDATA%\npm"
for /f "delims=" %%P in ('npm.cmd prefix --global 2^>nul') do set "PATH=%PATH%;%%P"
if not defined FABRICA_CODEX_BIN (
  where codex >nul 2>nul || (echo Falta el CLI de Codex: npm install -g @openai/codex & pause & exit /b 1)
)
if not defined NOCTURNO_PUERTO set "NOCTURNO_PUERTO=8421"
start "" "http://127.0.0.1:%NOCTURNO_PUERTO%"
%FABRICA_PY% panel\servidor.py
set "FABRICA_RESULTADO=%ERRORLEVEL%"
pause
exit /b %FABRICA_RESULTADO%
