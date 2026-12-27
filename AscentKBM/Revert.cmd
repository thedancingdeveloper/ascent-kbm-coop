@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0KBM.ps1" -Action Revert
if errorlevel 1 (pause & exit /b 1)
pause
