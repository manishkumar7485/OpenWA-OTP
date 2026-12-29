@echo off
setlocal
set "ROOT=%~dp0.."
echo Installing OpenWA-OTP frontend...
cd /d "%ROOT%\frontend"
call npm install
if errorlevel 1 exit /b 1
echo Installing OpenWA-OTP backend...
cd /d "%ROOT%\backend"
call npm install
if errorlevel 1 exit /b 1
echo.
echo Installation complete.
echo Copy frontend\.env.example to frontend\.env.local
echo Copy backend\.env.example to backend\.env and configure secrets.
pause
