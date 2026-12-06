@echo off
setlocal
set "uninstaller=%~dp0Mods\melvor2-japanese\Remove-Japanese.ps1"
if not exist "%uninstaller%" (
    echo Japanese patch uninstaller not found. See README-Japanese.md in the ZIP.
    pause
    exit /b 1
)
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%uninstaller%" -GameDirectory "%~dp0."
set "result=%errorlevel%"
pause
exit /b %result%
