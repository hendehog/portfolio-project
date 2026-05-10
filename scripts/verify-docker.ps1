#Requires -Version 5.1
param (
    [switch] $KeepRunning
)
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
if (-not (Test-Path (Join-Path $root "docker-compose.yml"))) {
    Write-Error "docker-compose.yml not found under $root"
}
Set-Location $root

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Error "Docker CLI not found in PATH. Install Docker Desktop and retry."
}

docker compose version
docker compose build
docker compose up -d

$deadline = (Get-Date).AddMinutes(3)
while ((Get-Date) -lt $deadline) {
    try {
        $h = Invoke-RestMethod -Uri "http://127.0.0.1:8000/health" -TimeoutSec 2 -ErrorAction Stop
        if ($h.status -eq "ok") { break }
    } catch {}
    Start-Sleep -Seconds 2
}

Invoke-RestMethod -Uri "http://127.0.0.1:8000/health" | Write-Host

$frontendOk = $false
foreach ($i in 1..30) {
    try {
        $r = Invoke-WebRequest -Uri "http://127.0.0.1:8080/" -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop
        if ($r.StatusCode -eq 200) {
            $frontendOk = $true
            Write-Host "frontend index: OK ($($r.StatusCode))"
            break
        }
    } catch {}
    Start-Sleep -Milliseconds 800
}

if (-not $frontendOk) { Write-Warning "frontend index still not reachable" }

try {
    $api = Invoke-RestMethod -Uri "http://127.0.0.1:8080/api/health" -TimeoutSec 5
    Write-Host "nginx -> backend /api/health:"
    $api | ConvertTo-Json -Compress
} catch {
    Write-Warning "nginx proxy to /api/health failed: $_"
}

docker compose ps
if (-not $KeepRunning) {
    Write-Host "`nStopping stack (containers removed)..."
    docker compose down
}
