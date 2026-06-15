@echo off
powershell -NoProfile -Command "Get-PnpDevice -Class AudioEndpoint | Select-Object FriendlyName, Status | Format-Table -AutoSize"
pause