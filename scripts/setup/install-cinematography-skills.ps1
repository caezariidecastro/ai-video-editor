#requires -Version 7.0
[CmdletBinding()]
param([switch]$CheckOnly, [switch]$ReviewOnly)
$ErrorActionPreference = 'Stop'
$studio = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$record = Join-Path $studio 'reports/skills-install/20261229-cinematography'
$python = 'C:/Users/Admin/AppData/Local/Programs/Python/Python311/python.exe'
$helper = 'C:/Users/Admin/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py'
New-Item -ItemType Directory -Force -Path $record | Out-Null
if ($CheckOnly) {
    & $python -B "$PSScriptRoot/cinematography-skills.py" verify
    exit $LASTEXITCODE
}
if (-not (Test-Path -LiteralPath "$record/initial-git-status.txt")) {
    & 'C:/Program Files/Git/cmd/git.exe' -C $studio status --porcelain=v1 | Set-Content -LiteralPath "$record/initial-git-status.txt"
    if ($LASTEXITCODE -ne 0) { throw 'Git status capture failed' }
}
& $python -B "$PSScriptRoot/cinematography-skills.py" prepare
if ($LASTEXITCODE -ne 0) { throw 'Pinned source preparation failed' }
if ($ReviewOnly) { exit 0 }
$plan = @(Get-Content -LiteralPath "$record/plan.json" -Raw | ConvertFrom-Json)
$missing = @($plan | Where-Object { -not (Test-Path -LiteralPath "$studio/.agents/skills/$($_.name)/SKILL.md") })
foreach ($entry in $missing) {
    $staged = "$record/staging/$($entry.name)/SKILL.md"
    if (-not (Test-Path -LiteralPath $staged)) {
        & $python -B $helper --repo $entry.repository --ref $entry.commit --path $entry.path --name $entry.name --dest "$record/staging" --method download 2>&1 | Tee-Object -FilePath "$record/$($entry.name)-install.log"
        if ($LASTEXITCODE -ne 0) { throw "Official installer failed: $($entry.name)" }
    }
}
& $python -B "$PSScriptRoot/cinematography-skills.py" finalize
if ($LASTEXITCODE -ne 0) { throw 'Cinematography guide verification failed' }
$result = [ordered]@{ timestamp = Get-Date -Format o; installedThisRun = $missing.Count; selected = $plan.Count; retained = 'camera-cinematography'; validation = 'passed' }
$result | ConvertTo-Json | Set-Content -LiteralPath "$record/install-latest.json"
Write-Host "Cinematography guides: $($missing.Count) installed this run; $($plan.Count) additions verified; existing 3D camera guide preserved."
