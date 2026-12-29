#requires -Version 7.0
[CmdletBinding()]param([switch]$CheckOnly)
$ErrorActionPreference='Stop'
$studio=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$record="$studio/reports/skills-install/20261229"
$plan=Get-Content "$record/install-plan.json" -Raw | ConvertFrom-Json
$stage="$record/staging"
$destination="$studio/.agents/skills"
$python='C:/Users/Admin/AppData/Local/Programs/Python/Python311/python.exe'
$installer='C:/Users/Admin/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py'
New-Item -ItemType Directory -Force $stage,"$studio/logs/setup/skills" | Out-Null
$results=[Collections.Generic.List[object]]::new()
$missing=@($plan.items | Where-Object {-not(Test-Path "$destination/$($_.name)/SKILL.md")})
foreach($group in $missing | Group-Object repository){
    $entries=@($group.Group)
    if($CheckOnly){Write-Host "Missing $($entries.Count) skills from $($group.Name)";continue}
    $unstaged=@($entries | Where-Object {-not(Test-Path "$stage/$($_.name)/SKILL.md")})
    if($unstaged.Count){
        $arguments=@('-B',$installer,'--repo',$group.Name,'--ref',$entries[0].commit,'--dest',$stage,'--method','download','--path')+@($unstaged.path)
        $log="$studio/logs/setup/skills/$(Get-Date -Format 'yyyyMMdd-HHmmss')-$($group.Name.Replace('/','--')).log"
        & $python @arguments 2>&1 | Tee-Object $log
        if($LASTEXITCODE -ne 0){throw "Official installer failed for $($group.Name); see $log"}
    }
}
if(-not $CheckOnly -and $missing.Count){
    & $python -B "$PSScriptRoot/patch-production-skills.py"
    if($LASTEXITCODE -ne 0){throw 'Staged source verification/adaptation failed'}
    foreach($item in $missing){
        $target=Join-Path $destination $item.name
        $resolved=[IO.Path]::GetFullPath($target)
        $prefix=[IO.Path]::GetFullPath($destination).TrimEnd('\','/')+[IO.Path]::DirectorySeparatorChar
        if(-not $resolved.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase)){throw 'Invalid installation target'}
        if(Test-Path $target){throw "Preserving existing destination: $target"}
        Copy-Item -LiteralPath "$stage/$($item.name)" -Destination $target -Recurse
        Write-Host "Installed project skill: $($item.name)"
    }
    if(Test-Path "$stage/references"){
        $support="$destination/references"
        if(-not(Test-Path $support)){Copy-Item -LiteralPath "$stage/references" -Destination $support -Recurse}
        else{throw 'Shared reference destination exists; preserving it for review'}
    }
}
foreach($item in $plan.items){
    $folder="$destination/$($item.name)";$exists=Test-Path "$folder/SKILL.md"
    $source=if(Test-Path "$folder/_bytesstudio-source.json"){Get-Content "$folder/_bytesstudio-source.json" -Raw | ConvertFrom-Json}else{$null}
    $valid=$exists -and $source.commit -eq $item.commit -and $source.installedSkillSha256 -eq (Get-FileHash "$folder/SKILL.md").Hash.ToLowerInvariant()
    $results.Add([ordered]@{name=$item.name;installed=$exists;identityVerified=$valid;commit=$item.commit;sourceUrl=$item.sourceUrl;conditions=$item.conditions})
}
$summary=[ordered]@{timestamp=Get-Date -Format o;checkOnly=[bool]$CheckOnly;installedThisRun=if($CheckOnly){0}else{$missing.Count};totalSelected=$plan.items.Count;skills=@($results.ToArray());failed=@($results | Where-Object identityVerified -ne $true).Count}
$summary | ConvertTo-Json -Depth 20 | Set-Content "$record/install-latest.json"
Write-Host "Skills: $($summary.totalSelected) selected; $($summary.installedThisRun) installed this run; $($summary.failed) failed identity checks"
if($summary.failed){exit 1};exit 0
