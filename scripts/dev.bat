@echo off
setlocal
set "ROOT=%~dp0.."
start "OpenWA-OTP Backend" cmd /k "cd /d "%ROOT%\backend" && npm run dev"
start "OpenWA-OTP Frontend" cmd /k "cd /d "%ROOT%\frontend" && npm run dev"
