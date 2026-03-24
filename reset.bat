@echo off
setlocal

set "PORTABLE_ROOT=%~dp0"
if "%PORTABLE_ROOT:~-1%"=="\" set "PORTABLE_ROOT=%PORTABLE_ROOT:~0,-1%"

powershell -NoProfile -ExecutionPolicy Bypass -File "%PORTABLE_ROOT%\launch\reset_portable.ps1" -PortableRoot "%PORTABLE_ROOT%"
exit /b %ERRORLEVEL%
