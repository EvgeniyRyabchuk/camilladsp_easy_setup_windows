@echo off
cd /d "%~dp0"

"%~dp0\camilladsp.exe" -p 1234 -s "%~dp0\state.yml" "%~dp0\config.yml"

pause