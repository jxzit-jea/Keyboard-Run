@echo off
rem Keyboard Run: install or update this computer. Double-click after every "Pull origin" in GitHub Desktop.
rem Runs tools\Setup-Developer.ps1 from this folder, wherever the repository lives.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\Setup-Developer.ps1" %*
echo.
pause
