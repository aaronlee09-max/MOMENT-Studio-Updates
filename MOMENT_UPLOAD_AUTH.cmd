@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0MOMENT_UPLOAD_AUTH.ps1"
set "result=%ERRORLEVEL%"
echo.
pause
exit /b %result%
