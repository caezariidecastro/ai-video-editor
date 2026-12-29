#requires -Version 7.0
[CmdletBinding()]
param([switch]$CheckOnly, [switch]$ReviewOnly, [switch]$Smoke)
$ErrorActionPreference = 'Stop'
$studio = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$record = "$studio/reports/skills-install/20261229-story-research"
$python = 'C:/Users/Admin/AppData/Roaming/uv/python/cpython-3.13-windows-x86_64-none/python.exe'
$helper = 'C:/Users/Admin/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py'
& $python -I -B -c 'import sys; raise SystemExit(0 if sys.version_info >= (3,12) else 1)'
if ($LASTEXITCODE -ne 0) { throw 'Existing Python does not meet the last30days version gate' }
if ($CheckOnly) {
    & $python -B "$PSScriptRoot/story-research-skills.py" verify
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    if ($Smoke) {
        & $python -I -B "$studio/.agents/skills/last30days/scripts/last30days.py" --help *> "$record/last30days-help.log"
        $helpExit = $LASTEXITCODE
        $helpText = Get-Content -LiteralPath "$record/last30days-help.log" -Raw
        if ($helpExit -ne 0 -or $helpText -notmatch 'usage:') { throw "last30days startup/help failed; see $record/last30days-help.log" }
        $smokeResult = [ordered]@{
            timestamp = Get-Date -Format o
            last30daysVersion = '5.1.2'
            python = $python
            pythonVersion = (& $python -I -B -c 'import platform; print(platform.python_version())')
            helpExitCode = $helpExit
            liveResearchRun = $false
            authenticatedSourcesValidated = $false
            localSkillValidation = 'Passed explicit naming/frontmatter/JSON-scalar/reference/hash checks'
            upstreamQuickValidator = 'Unavailable: PyYAML is absent in the existing Python installations; no dependency installed solely for guide validation'
        }
        if ($LASTEXITCODE -ne 0) { throw 'Python identity check failed' }
        $smokeResult | ConvertTo-Json | Set-Content -LiteralPath "$record/smoke.json"
        Write-Host 'last30days startup/help passed using existing Python; no live source or account used.'
    }
    exit 0
}
New-Item -ItemType Directory -Force -Path $record | Out-Null
if (-not (Test-Path -LiteralPath "$record/initial-git-status.txt")) {
    & 'C:/Program Files/Git/cmd/git.exe' -C $studio status --porcelain=v1 | Set-Content -LiteralPath "$record/initial-git-status.txt"
    if ($LASTEXITCODE -ne 0) { throw 'Could not capture Git status' }
}
& $python -B "$PSScriptRoot/story-research-skills.py" prepare
if ($LASTEXITCODE -ne 0) { throw 'Pinned source review failed' }
if ($ReviewOnly) { exit 0 }
$plan = @(Get-Content -LiteralPath "$record/plan.json" -Raw | ConvertFrom-Json)
$missing = @($plan | Where-Object { -not (Test-Path -LiteralPath "$studio/.agents/skills/$($_.name)/SKILL.md") })
foreach ($group in $missing | Group-Object repository) {
    $entries = @($group.Group)
    $arguments = @('-B', $helper, '--repo', $group.Name, '--ref', $entries[0].commit, '--dest', "$record/staging", '--method', 'download', '--path') + @($entries.path)
    & $python @arguments 2>&1 | Tee-Object -FilePath "$record/$($group.Name.Replace('/','--'))-install.log"
    if ($LASTEXITCODE -ne 0) { throw "Official skill installation failed: $($group.Name)" }
}
& $python -B "$PSScriptRoot/story-research-skills.py" finalize
if ($LASTEXITCODE -ne 0) { throw 'Skill preservation verification failed' }
$result = [ordered]@{ timestamp = Get-Date -Format o; installedUpstreamThisRun = $missing.Count; selectedUpstream = $plan.Count; localGuide = 'content-performance-research'; validation = 'passed' }
$result | ConvertTo-Json | Set-Content -LiteralPath "$record/install-latest.json"
if (-not (Test-Path -LiteralPath "$record/install-first.json")) { $result | ConvertTo-Json | Set-Content -LiteralPath "$record/install-first.json" }
Write-Host "Story/research guides: $($missing.Count) upstream skills installed this run; existing guides and software preserved."
