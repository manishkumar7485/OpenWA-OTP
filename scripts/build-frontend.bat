@echo off
setlocal
set "ROOT=%~dp0.."
cd /d "%ROOT%\frontend"
call npm run build
if errorlevel 1 (
  echo Frontend build failed.
  pause
  exit /b 1
)
echo Frontend build completed: frontend\dist
pause
