@echo off
setlocal
set "ROOT=%~dp0.."
cd /d "%ROOT%\backend"
if not exist ".env" (
  echo ERROR: backend\.env is missing. Copy .env.example to .env and configure it.
  pause
  exit /b 1
)
call npm start
