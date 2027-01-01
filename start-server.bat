@echo off
rem Starts the Everything Alpha game server. Add a port if you like: start-server.bat --port 8001
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo The server needs Node.js. Install it from https://nodejs.org and run this again.
  pause
  exit /b 1
)
node server.mjs %*
pause
