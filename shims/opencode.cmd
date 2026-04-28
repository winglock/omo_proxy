@echo off
REM opencode shim: transparently starts the Claude OAuth proxy if not running,
REM sets ANTHROPIC_BASE_URL/API_KEY to point at it, then execs the real opencode.
REM
REM Place this file (and ensure-claude-proxy.ps1) on PATH ahead of npm's opencode.
REM Override the proxy script path with: setx OMO_PROXY_SCRIPT "C:\path\to\proxy.js"
setlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ensure-claude-proxy.ps1"
if errorlevel 1 exit /b %errorlevel%

set "ANTHROPIC_BASE_URL=http://127.0.0.1:34156/v1"
set "ANTHROPIC_API_KEY=proxy-placeholder"

REM Delegate to the real npm-installed opencode (absolute path avoids recursion).
call "%APPDATA%\npm\opencode.cmd" %*
endlocal
