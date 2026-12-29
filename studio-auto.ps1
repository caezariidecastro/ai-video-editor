$ErrorActionPreference = "Stop"

Set-Location "C:\BytesStudio"

. "C:\BytesStudio\activate.ps1"

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host " BYTESSTUDIO AUTOMATIC PRODUCTION" -ForegroundColor Green
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

$CodexArgs = @(
    "--sandbox", "workspace-write",
    "--ask-for-approval", "never"
)

if (Test-Path "Y:\BytesStudio") {
    $CodexArgs += @("--add-dir", "Y:\BytesStudio")
    Write-Host "NAS connected." -ForegroundColor Green
}
else {
    Write-Host "NAS unavailable. Local mode enabled." -ForegroundColor Yellow
}

Write-Host "Automatic production enabled." -ForegroundColor Green

codex @CodexArgs
