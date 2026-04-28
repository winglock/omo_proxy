@echo off
REM Launches opencode pointed at the local cc-proxy.
REM Requires start-proxy.cmd to already be running in another window.
setlocal
set ANTHROPIC_BASE_URL=http://127.0.0.1:34156/v1
set ANTHROPIC_API_KEY=proxy-placeholder
opencode %*
endlocal
