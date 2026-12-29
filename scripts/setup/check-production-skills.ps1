#requires -Version 7.0
[CmdletBinding()]param()
$ErrorActionPreference='Stop'
$studio=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$record="$studio/reports/skills-install/20261229"
$python='C:/Users/Admin/AppData/Local/Programs/Python/Python311/python.exe'
$pwsh=(Get-Process -Id $PID).Path
$results=[Collections.Generic.List[object]]::new()
function Check([string]$Name,[scriptblock]$Body){try{$details=& $Body;$results.Add(@{name=$Name;status='pass';details=$details});Write-Host "PASS $Name"}catch{$results.Add(@{name=$Name;status='fail';details=$_.Exception.Message});Write-Host "FAIL $Name : $($_.Exception.Message)"}}
Check 'Installed metadata, source hashes, references and Python syntax' {
    & $python -B "$PSScriptRoot/validate-production-skills.py" > "$record/validation-console.json"
    if($LASTEXITCODE -ne 0){throw 'Skill validation failed'}
    Get-Content "$record/validation.json" -Raw | ConvertFrom-Json
}
Check 'PowerShell helper syntax (no capture executed)' {
    $tokens=$null;$errors=$null
    [void][Management.Automation.Language.Parser]::ParseFile("$studio/.agents/skills/screenshot/scripts/take_screenshot.ps1",[ref]$tokens,[ref]$errors)
    if($errors.Count){throw ($errors.Message -join '; ')}
    $body=Get-Content "$studio/.agents/skills/screenshot/scripts/take_screenshot.ps1" -Raw
    if($body -match '\$home\s*='){throw 'Reserved HOME assignment remains'}
    'Windows capture helper parsed; no desktop image or recording was taken'
}
Check 'Native video QA against completed synthetic sample' {
    & $python -B "$studio/.agents/skills/video-qa/scripts/probe.py" "$studio/working/20261229-bytesstudio-sample-2d-v001/exports/BytesStudio-Little-Steps-Big-Ideas-v002.mp4" --expect-width 1920 --expect-height 1080 --expect-fps 24 --max-seconds 10.1 2>&1 | Set-Content "$record/video-qa-smoke.log"
    if($LASTEXITCODE -ne 0){throw 'Video QA helper failed'}
    Get-Content "$record/video-qa-smoke.log" -Raw
}
Check 'Export planner dry run uses protected executable and no overwrite' {
    & $python -B "$studio/.agents/skills/platform-export/scripts/export_platforms.py" "$studio/working/20261229-bytesstudio-sample-2d-v001/exports/BytesStudio-Little-Steps-Big-Ideas-v002.mp4" --targets vertical --dry-run --out "$record/dry-run-only" 2>&1 | Set-Content "$record/export-dry-run.log"
    if($LASTEXITCODE -ne 0){throw 'Export planning failed'}
    $log=Get-Content "$record/export-dry-run.log" -Raw
    if($log -notmatch 'ffmpeg-8\.0\.1-full_build/bin/ffmpeg\.exe' -or $log -notmatch '-n ' -or $log -match '-y '){throw 'Exporter did not preserve explicit binary/nonoverwrite behavior'}
    if(Get-ChildItem "$record/dry-run-only" -File){throw 'Dry-run unexpectedly rendered media'}
    'Printed reviewed command only; no render or source change'
}
Check 'Transcription offline dry run (no SDK install or API call)' {
    $tone="$studio/reports/phase-2/ffmpeg/20261229-135314-229/test-tone.wav"
    & $python -B "$studio/.agents/skills/transcribe/scripts/transcribe_diarize.py" $tone --dry-run 2>&1 | Set-Content "$record/transcribe-dry-run.log"
    if($LASTEXITCODE -ne 0){throw 'Transcription dry-run failed'}
    'Input and request schema validated offline using the existing diagnostic tone'
}
Check 'Second installer run is a no-op' {
    $before=@(Get-ChildItem "$studio/.agents/skills" -Recurse -File | Get-FileHash)
    & $pwsh -NoProfile -File "$PSScriptRoot/install-production-skills.ps1" 2>&1 | Set-Content "$record/second-install.log"
    if($LASTEXITCODE -ne 0){throw 'Second installer failed'}
    $after=@(Get-FileHash ($before.Path))
    foreach($b in $before){if(($after | Where-Object Path -eq $b.Path).Hash -ne $b.Hash){throw "Installer changed a skill file: $($b.Path)"}}
    $r=Get-Content "$record/install-latest.json" -Raw | ConvertFrom-Json
    if($r.installedThisRun -ne 0){throw 'Installer repeated installations'}
    'Zero reinstalls/downloads; all installed skill file hashes unchanged'
}
$report=[ordered]@{timestamp=Get-Date -Format o;failed=@($results | Where-Object status -eq 'fail').Count;checks=@($results.ToArray())}
$report | ConvertTo-Json -Depth 25 | Set-Content "$record/checks.json"
if($report.failed){exit 1};exit 0
