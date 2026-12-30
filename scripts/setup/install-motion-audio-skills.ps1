#requires -Version 7.0
[CmdletBinding()]param()
$ErrorActionPreference='Stop'
$studio=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$record="$studio/reports/skills-install/20261229-motion-audio"
$python='C:/Users/Admin/AppData/Local/Programs/Python/Python311/python.exe'
$helper='C:/Users/Admin/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py'
& $python -B "$PSScriptRoot/motion-audio-skill-records.py"
if($LASTEXITCODE -ne 0){throw 'Source review preparation failed'}
$plan=Get-Content "$record/plan.json" -Raw | ConvertFrom-Json
$missing=@($plan | Where-Object {-not(Test-Path "$studio/.agents/skills/$($_.name)/SKILL.md")})
foreach($group in $missing | Group-Object repository){
    $entries=@($group.Group)
    $arguments=@('-B',$helper,'--repo',$group.Name,'--ref',$entries[0].commit,'--dest',"$record/staging",'--method','download','--path')+@($entries.path)
    & $python @arguments 2>&1 | Tee-Object "$record/$($group.Name.Replace('/','--'))-install.log"
    if($LASTEXITCODE -ne 0){throw "Official installer failed: $($group.Name)"}
}
& $python -B "$PSScriptRoot/motion-audio-skill-records.py" --finish
if($LASTEXITCODE -ne 0){throw 'Installation validation failed'}
$result=[ordered]@{timestamp=Get-Date -Format o;installedThisRun=$missing.Count;selected=$plan.Count;validation='passed'}
$result | ConvertTo-Json | Set-Content "$record/install-latest.json"
Write-Host "Motion/audio guides: $($missing.Count) installed this run; $($plan.Count) verified."
