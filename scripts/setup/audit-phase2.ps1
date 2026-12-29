#requires -Version 7.0
[CmdletBinding()]param()
. "$PSScriptRoot/lib/common.ps1"
Test-Case 'PowerShell source syntax' {
    foreach ($file in Get-ChildItem $PSScriptRoot -Recurse -Filter '*.ps1') {
        $tokens=$null;$parseErrors=$null
        [void][Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$parseErrors)
        Assert-True ($parseErrors.Count -eq 0) "$($file.Name): $($parseErrors.Message -join '; ')"
    };'All setup scripts parse under PowerShell 7'
}
Test-Case 'Latest script results' {
    $runs=foreach ($name in 'doctor','install','verify','update','benchmark') {
        $r=Get-Content "$script:ReportRoot/$name-latest.json" -Raw | ConvertFrom-Json
        Assert-True ($r.failed -eq 0) "$name has current failures"
        [ordered]@{script=$name;timestamp=$r.timestamp;failed=$r.failed;pending=$r.pending;exitCode=if($r.failed){1}elseif($r.pending){2}else{0}}
    }
    $runs | ConvertTo-Json -Depth 8 | Set-Content "$script:ReportRoot/execution-summary.json"
    $runs
}
Test-Case 'Idempotency evidence' {
    $i=Get-Content "$script:ReportRoot/idempotency.json" -Raw | ConvertFrom-Json
    Assert-True ($i.installerExit -eq 0 -and $i.checkOnlyExit -eq 0 -and $i.filesUnchanged -and $i.pathStable) 'Idempotency incomplete'
    Assert-True (@($i.install.extra.actions).Count -eq 0) 'Installer repeated mutation'
    $i | Select-Object timestamp,installerExit,checkOnlyExit,executionFromOtherDirectory,filesUnchanged,pathStable
}
Test-Case 'Manifest and configuration' {
    $dep=Get-Content "$script:Root/config/dependencies.lock.json" -Raw | ConvertFrom-Json
    $b=$dep.components | Where-Object component -eq 'Blender'
    Assert-True ($b.version -eq '4.5.18 LTS' -and $b.integrity.expected -eq $b.integrity.actual.ToLowerInvariant()) 'Blender manifest mismatch'
    $p=$dep.components | Where-Object component -eq '@playwright/cli'
    Assert-True ($p.version -eq '0.1.27') 'Playwright manifest mismatch'
    $w=Get-Content "$script:Root/config/workstation.json" -Raw | ConvertFrom-Json
    Assert-True ($w.tools.blender.eeveeVerified -and $w.tools.hyperframes.renderVerified -and $w.tools.hyperframes.version -eq '0.10.81') 'Configuration evidence incomplete'
    $pkg=Get-Content "$script:Root/package.json" -Raw | ConvertFrom-Json
    Assert-True ($pkg.devDependencies.hyperframes -eq '0.10.81' -and $pkg.devDependencies.'@playwright/cli' -eq '0.1.27') 'Pins changed'
    "Manifest records $($dep.components.Count) components"
}
Test-Case 'Original Phase 1 configuration/evidence preserved' {
    $initial=Get-Content "$script:ReportRoot/initial-state.json" -Raw | ConvertFrom-Json
    foreach ($path in 'config/storage.json','scripts/setup/blender-smoke.py') {
        $file=Get-Item "$script:Root/$path"
        $expected=($initial.hashes | Where-Object Path -eq $file.FullName).Hash
        Assert-True ((Get-FileHash $file.FullName).Hash -eq $expected) "$path changed"
    }
    $r=Invoke-Tool 'phase1-preservation' 'C:/Program Files/Git/cmd/git.exe' @('diff','--exit-code','--','cache/phase1-ffmpeg-a510a279','animation-test/index.html','animation-test/assets/render.js')
    $historical=Invoke-Tool 'phase1-audit-baseline' 'C:/Program Files/Git/cmd/git.exe' @('show',':documentation/hardware-audit.md')
    $current=Get-Content "$script:Root/documentation/hardware-audit.md" -Raw
    $oldEvidence=(($historical.stdout -replace "`r`n","`n") -split '## Phase 1 defaults')[0].Trim()
    $newEvidence=(($current -replace "`r`n","`n") -split '## Phase 1 defaults')[0].Trim()
    Assert-True ($oldEvidence -ceq $newEvidence) 'Historical hardware measurements or completion evidence changed'
    'Historical measurements, Phase 1 media, animation sources and storage preserved. A concurrent policy-only edit to hardware-audit.md defaults was observed and retained; this task did not modify that file.'
}
Test-Case 'Required documentation and honest completion state' {
    foreach($name in 'phase-2-report','installation','software-inventory','compatibility-matrix','troubleshooting') {
        Assert-True ((Get-Item "$script:Root/documentation/$name.md").Length -gt 100) "$name missing"
    }
    $s=Get-Content "$script:ReportRoot/phase2-status.json" -Raw | ConvertFrom-Json
    Assert-True ($s.automatedChecksPassed -and -not $s.phase3Ready -and $s.pendingManual.Count -eq 5) 'Manual acceptance not accurately recorded'
    $s.status
}
$r=Invoke-Tool 'final-git-status' 'C:/Program Files/Git/cmd/git.exe' @('status','--porcelain=v1')
$r.stdout | Set-Content "$script:ReportRoot/final-git-status.txt"
exit (Save-Report 'audit')
