@echo off
rem Starts the local helper (if it isn't already running) and opens the briefing.
start "" /min powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0server.ps1"
timeout /t 1 /nobreak >nul
start "" http://localhost:8765/
