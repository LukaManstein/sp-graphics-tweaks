@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0SPTweaks.ps1" -Uninstall %*
pause
