@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0letras-vivas.ps1" aplicar %*
echo.
pause
