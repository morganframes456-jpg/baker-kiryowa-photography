@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0INSTALL_BAKER_KIRYOWA_V4_IMAGE_REPAIR.ps1"
if errorlevel 1 pause
