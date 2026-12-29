#requires -Version 7.0
[CmdletBinding()]param([ValidateSet('doctor','verify','update','benchmark','idempotency','remaining','finalize')][string]$Stage='doctor')
$ErrorActionPreference='Stop'
$root=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$pwsh=(Get-Process -Id $PID).Path
if ($Stage -eq 'finalize') {
    & $pwsh -NoProfile -File "$PSScriptRoot/finalize-phase2.ps1" | Out-Host
    $documentExit=$LASTEXITCODE
    & $pwsh -NoProfile -File "$PSScriptRoot/audit-phase2.ps1" | Out-Host
    $auditExit=$LASTEXITCODE
    if($auditExit -ne 0){exit $auditExit};exit $documentExit
}
if ($Stage -eq 'remaining') {
    $runs=foreach ($step in 'doctor','update','benchmark','idempotency') {
        & $pwsh -NoProfile -File $PSCommandPath -Stage $step | Out-Host
        [ordered]@{stage=$step;exitCode=$LASTEXITCODE;timestamp=Get-Date -Format o}
    }
    $runs | ConvertTo-Json -Depth 5 | Set-Content "$root/reports/phase-2/remaining-runs.json"
    if (@($runs | Where-Object exitCode -ne 0).Count) {exit 1};exit 0
}
if ($Stage -ne 'idempotency') {
    & $pwsh -NoProfile -File "$PSScriptRoot/$Stage.ps1"
    exit $LASTEXITCODE
}
$before=Get-FileHash "$root/package.json","$root/package-lock.json","$root/config/storage.json","$root/animation-test/index.html","$root/animation-test/assets/render.js","$root/scripts/setup/blender-smoke.py"
Push-Location ([IO.Path]::GetTempPath())
try {
    & $pwsh -NoProfile -File "$PSScriptRoot/install.ps1" -CheckOnly
    $checkOnlyExit=$LASTEXITCODE
    & $pwsh -NoProfile -File "$PSScriptRoot/install.ps1"
    $installExit=$LASTEXITCODE
} finally { Pop-Location }
$after=Get-FileHash ($before.Path)
$same=$true
foreach ($b in $before) { if (($after | Where-Object Path -eq $b.Path).Hash -ne $b.Hash) {$same=$false} }
. "$root/activate.ps1" -NoLocation -Quiet
$pathBefore=$env:PATH
. "$root/activate.ps1" -NoLocation -Quiet
$pathSame=$pathBefore -ceq $env:PATH
$r=[ordered]@{timestamp=Get-Date -Format o;installerExit=$installExit;checkOnlyExit=$checkOnlyExit;executionFromOtherDirectory=[IO.Path]::GetTempPath();filesUnchanged=$same;pathStable=$pathSame;before=$before;after=$after;install=Get-Content "$root/reports/phase-2/install-latest.json" -Raw | ConvertFrom-Json}
$r | ConvertTo-Json -Depth 40 | Set-Content "$root/reports/phase-2/idempotency.json"
Write-Host "Idempotency: installer=$installExit filesUnchanged=$same pathStable=$pathSame"
if ($installExit -ne 0 -or $checkOnlyExit -ne 0 -or -not $same -or -not $pathSame) {exit 1}
exit 0
