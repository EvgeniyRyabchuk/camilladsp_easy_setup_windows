@echo off
cd /d "%~dp0"

start "" cmd /k ""%cd%\camillagui_backend.exe" -c "%cd%\gui.yml""

start "" powershell -WindowStyle Hidden -Command "Start-Sleep -Seconds 2; Start-Process 'http://localhost:5000'"

exit