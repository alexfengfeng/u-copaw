@echo off
setlocal

set "PORTABLE_ROOT=%~dp0"
if "%PORTABLE_ROOT:~-1%"=="\" set "PORTABLE_ROOT=%PORTABLE_ROOT:~0,-1%"

set "RUNTIME_PYTHON=%PORTABLE_ROOT%\runtime\python.exe"
set "LAUNCHER=%PORTABLE_ROOT%\launch\start_copaw.py"
set "ENV_TEMPLATE=%PORTABLE_ROOT%\config\.env.template"
set "ENV_FILE=%PORTABLE_ROOT%\config\.env"

if not exist "%RUNTIME_PYTHON%" (
  echo [portable] Missing runtime: %RUNTIME_PYTHON%
  exit /b 1
)

if not exist "%LAUNCHER%" (
  echo [portable] Missing launcher: %LAUNCHER%
  exit /b 1
)

if not exist "%ENV_FILE%" (
  copy "%ENV_TEMPLATE%" "%ENV_FILE%" >nul
)

set "COPAW_PORTABLE_ROOT=%PORTABLE_ROOT%"
set "PATH=%PORTABLE_ROOT%\runtime;%PATH%"
set "PYTHONUTF8=1"

"%RUNTIME_PYTHON%" "%LAUNCHER%"
exit /b %ERRORLEVEL%
