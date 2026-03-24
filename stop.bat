@echo off
setlocal

set "PORTABLE_ROOT=%~dp0"
if "%PORTABLE_ROOT:~-1%"=="\" set "PORTABLE_ROOT=%PORTABLE_ROOT:~0,-1%"

set "ENV_FILE=%PORTABLE_ROOT%\config\.env"
set "PORT=8088"

if exist "%ENV_FILE%" (
  for /f "usebackq tokens=1,* delims==" %%A in ("%ENV_FILE%") do (
    if /i "%%~A"=="COPAW_PORT" set "PORT=%%~B"
  )
)

echo [portable] Stopping CoPaw on port %PORT%...
for /f %%P in ('powershell -NoProfile -Command "Get-NetTCPConnection -LocalPort %PORT% -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique"') do (
  echo [portable] Terminating PID %%P
  taskkill /F /T /PID %%P >nul 2>&1
)

set /a RETRIES=30
:wait_loop
set "FOUND="
for /f %%P in ('powershell -NoProfile -Command "Get-NetTCPConnection -LocalPort %PORT% -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique"') do (
  set "FOUND=1"
)

if not defined FOUND (
  echo [portable] CoPaw stopped.
  exit /b 0
)

set /a RETRIES-=1
if %RETRIES% LEQ 0 (
  echo [portable] Some listener processes are still present on port %PORT%.
  exit /b 1
)

timeout /t 2 /nobreak >nul
goto wait_loop
