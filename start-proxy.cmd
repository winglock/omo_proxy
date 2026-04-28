@echo off
REM Starts the cc-proxy (Node.js). Keep this window open while using opencode.
cd /d "%~dp0"
node proxy.js %*
