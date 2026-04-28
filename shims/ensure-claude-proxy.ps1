$ErrorActionPreference = "Stop"

$Port = 34156
$HostAddress = "127.0.0.1"

# Resolve the proxy.js path. Override with $env:OMO_PROXY_SCRIPT if you keep
# the repo somewhere other than the default below.
if ($env:OMO_PROXY_SCRIPT) {
  $ProxyScript = $env:OMO_PROXY_SCRIPT
} else {
  $ProxyScript = Join-Path $env:USERPROFILE 'omo_proxy\proxy.js'
}
$ProxyDir = Split-Path -Parent $ProxyScript

if (-not (Test-Path $ProxyScript)) {
  Write-Error "proxy.js not found at $ProxyScript. Set OMO_PROXY_SCRIPT or clone the repo to that location."
  exit 1
}

function Get-ProxyListenerProcess {
  $listeners = Get-NetTCPConnection -LocalAddress $HostAddress -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
  foreach ($listener in $listeners) {
    $proc = Get-CimInstance Win32_Process -Filter "ProcessId = $($listener.OwningProcess)" -ErrorAction SilentlyContinue
    if ($proc -and $proc.CommandLine -like "*$ProxyScript*") {
      return $proc
    }
  }
  return $null
}

function Get-PortOccupants {
  $listeners = Get-NetTCPConnection -LocalAddress $HostAddress -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
  foreach ($listener in $listeners) {
    Get-CimInstance Win32_Process -Filter "ProcessId = $($listener.OwningProcess)" -ErrorAction SilentlyContinue
  }
}

function Test-ProxyHealth {
  try {
    $response = Invoke-RestMethod -Uri "http://$HostAddress`:$Port/health" -TimeoutSec 3
    return $response.status -eq "ok"
  } catch {
    return $false
  }
}

$existing = Get-ProxyListenerProcess
if ($existing) {
  if (-not (Test-ProxyHealth)) {
    Write-Warning "Claude OAuth proxy is running (PID $($existing.ProcessId)) but /health is not OK. Re-run 'claude auth login --claudeai' if requests fail."
  }
  exit 0
}

$occupants = @(Get-PortOccupants | Where-Object { $_ })
if ($occupants.Count -gt 0) {
  $summary = ($occupants | ForEach-Object { "PID=$($_.ProcessId) CommandLine=$($_.CommandLine)" }) -join "; "
  Write-Error "Port $Port is already occupied by a non-target process: $summary"
  exit 1
}

Start-Process -FilePath "node" -ArgumentList ('"{0}"' -f $ProxyScript) -WorkingDirectory $ProxyDir -WindowStyle Hidden

for ($i = 0; $i -lt 20; $i++) {
  Start-Sleep -Milliseconds 250
  $started = Get-ProxyListenerProcess
  if ($started) {
    if (-not (Test-ProxyHealth)) {
      Write-Warning "Claude OAuth proxy started (PID $($started.ProcessId)) but /health is not OK. Re-run 'claude auth login --claudeai' if requests fail."
    }
    exit 0
  }
}

Write-Error "Claude OAuth proxy did not start listening on $HostAddress`:$Port"
exit 1
