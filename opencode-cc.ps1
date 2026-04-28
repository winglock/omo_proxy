# Launches opencode pointed at the local cc-proxy.
# Requires proxy.js to already be running (node proxy.js).
$env:ANTHROPIC_BASE_URL = "http://127.0.0.1:34156/v1"
$env:ANTHROPIC_API_KEY  = "proxy-placeholder"
& opencode @args
