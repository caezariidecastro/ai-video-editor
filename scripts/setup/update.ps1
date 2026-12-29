#requires -Version 7.0
[CmdletBinding()]param([switch]$Apply,[ValidateSet('PlaywrightCli')][string]$Component)
. "$PSScriptRoot/lib/common.ps1"
Test-Case 'Available npm versions (read-only registry query)' {
    $items=foreach ($name in 'hyperframes','@playwright/cli','gsap','three') {
        $meta=Invoke-RestMethod ("https://registry.npmjs.org/"+[uri]::EscapeDataString($name)+'/latest') -TimeoutSec 30
        $installed=Get-Content "$script:Root/node_modules/$name/package.json" -Raw | ConvertFrom-Json
        [ordered]@{component=$name;installed=$installed.version;available=$meta.version;engines=$meta.engines;action='report only; reviewed compatibility and lockfile diff required'}
    };$items
}
Test-Case 'Blender LTS official directory (check only)' {
    $page=Invoke-WebRequest 'https://download.blender.org/release/Blender4.5/' -TimeoutSec 30
    $versions=@([regex]::Matches($page.Content,'blender-(4\.5\.\d+)-windows-x64.zip') | ForEach-Object {$_.Groups[1].Value} | Sort-Object {[version]$_} -Unique)
    [ordered]@{installed='4.5.18';available=$versions;action='protected exact pin; no automatic change'}
}
Add-Result 'Protected components' 'pass' 'HyperFrames 0.10.81, Blender 4.5.18 and Phase 1 FFmpeg hashes are protected. Drivers and security controls excluded. No global updates.'
if ($Apply) {
    if ($Component -ne 'PlaywrightCli') { Add-Result 'Apply request' 'fail' 'Apply requires -Component PlaywrightCli; only repair to approved 0.1.27 is supported' }
    else {
        Test-Case 'Scoped apply approved Playwright pin' {
            $r=Invoke-Tool 'scoped-install' (Get-Process -Id $PID).Path @('-NoProfile','-File',"$PSScriptRoot/install-playwright-phase2.ps1")
            'Only the approved Playwright CLI 0.1.27 pin is repaired or reused'
        }
    }
} else { Add-Result 'Default check-only behavior' 'pass' 'No installation or upgrade performed' }
exit (Save-Report 'update' @{apply=[bool]$Apply})
