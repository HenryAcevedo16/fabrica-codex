@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar-windows.ps1" %*
set "FABRICA_RESULTADO=%ERRORLEVEL%"
pause
exit /b %FABRICA_RESULTADO%
