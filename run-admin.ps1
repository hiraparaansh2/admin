# Runs the HerHealth ADMIN PANEL in Chrome on http://localhost:5001
# The backend must be running first (herhealth-backend\run-backend.ps1).
# Usage (from this folder):  powershell -ExecutionPolicy Bypass -File .\run-admin.ps1
#   Other device:  ... -File .\run-admin.ps1 -ApiUrl https://api.example.com

param(
    [string]$Device = 'chrome',
    [string]$ApiUrl = ''
)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

# Use the portable Flutter SDK in %USERPROFILE%\dev if flutter is not on PATH
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    $env:Path = "$env:USERPROFILE\dev\flutter\bin;$env:Path"
}

flutter pub get

$runArgs = @('run', '-d', $Device)
if ($Device -eq 'chrome') {
    if (Get-NetTCPConnection -LocalPort 5001 -State Listen -ErrorAction SilentlyContinue) {
        Write-Host ''
        Write-Host 'Port 5001 is already in use: the admin panel is probably already running in another window.' -ForegroundColor Yellow
        Write-Host 'Close that window (Ctrl+C), or just open http://localhost:5001 in Chrome.' -ForegroundColor Yellow
        exit 1
    }
    $runArgs += @('--web-port', '5001')
}
if ($ApiUrl) { $runArgs += "--dart-define=API_BASE_URL=$ApiUrl" }

flutter @runArgs
