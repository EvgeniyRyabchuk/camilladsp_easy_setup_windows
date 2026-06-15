@echo off


cd /d "%~dp0"

start "" "%~dp0\server\server.bat"
timeout /t 1 /nobreak >nul
start "" "%~dp0\client\client.bat"

exit