@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0INSTALL_BAKER_KIRYOWA_V4.ps1"
if errorlevel 1 pause
endlocal
