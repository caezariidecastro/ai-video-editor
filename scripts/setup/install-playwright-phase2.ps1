#requires -Version 7.0
$ErrorActionPreference='Stop'
$root=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
Set-Location $root
$existing=if(Test-Path 'node_modules/@playwright/cli/package.json'){Get-Content 'node_modules/@playwright/cli/package.json' -Raw | ConvertFrom-Json}else{$null}
$project=Get-Content package.json -Raw | ConvertFrom-Json
if ($existing.version -eq '0.1.27' -and $project.devDependencies.'@playwright/cli' -eq '0.1.27') { Write-Host 'Reusing project-local Playwright CLI 0.1.27';exit 0 }
$stamp=Get-Date -Format 'yyyyMMdd-HHmmss'
$backup=Join-Path $root "reports/phase-2/backups/$stamp"
New-Item -ItemType Directory -Force $backup | Out-Null
Copy-Item package.json,package-lock.json,activate.ps1,config/workstation.json,scripts/setup/blender-smoke.py -Destination $backup
$meta=Get-Content reports/phase-2/playwright-registry-metadata.json -Raw | ConvertFrom-Json
$official=Get-Content reports/phase-2/playwright-official-package.json -Raw | ConvertFrom-Json
if ($meta.name -ne '@playwright/cli' -or $meta.version -ne '0.1.27' -or $meta.repository.url -ne 'git+https://github.com/microsoft/playwright-cli.git' -or $official.name -ne $meta.name -or $official.version -ne $meta.version) { throw 'Publisher/package identity mismatch' }
if ([version]((& 'C:/Program Files/nodejs/node.exe' --version).TrimStart('v')) -lt [version]'20.0') { throw 'Node incompatible' }
$before=Get-Content package-lock.json -Raw | ConvertFrom-Json -AsHashtable
$env:PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD='1'
& 'C:/Program Files/nodejs/npm.cmd' install --save-dev --save-exact '@playwright/cli@0.1.27' --no-audit --no-fund 2>&1 | Tee-Object "logs/setup/playwright-install-$stamp.log"
if ($LASTEXITCODE -ne 0) { throw "npm install failed: $LASTEXITCODE" }
$after=Get-Content package-lock.json -Raw | ConvertFrom-Json -AsHashtable
$changes=foreach ($key in $after.packages.Keys) {
    if (-not $before.packages.ContainsKey($key)) { [ordered]@{action='added';package=$key;metadata=$after.packages[$key]} }
    elseif (($before.packages[$key] | ConvertTo-Json -Depth 30 -Compress) -ne ($after.packages[$key] | ConvertTo-Json -Depth 30 -Compress)) { [ordered]@{action='changed';package=$key;before=$before.packages[$key];after=$after.packages[$key]} }
}
$changes | ConvertTo-Json -Depth 35 | Set-Content reports/phase-2/npm-lock-delta.json
if ($after.packages['node_modules/hyperframes'].version -ne '0.10.81' -or $after.packages[''].devDependencies.hyperframes -ne '0.10.81') { throw 'HyperFrames pin changed' }
if ($after.packages['node_modules/@playwright/cli'].integrity -ne $meta.dist.integrity) { throw 'Playwright integrity mismatch' }
& 'C:/Program Files/nodejs/node.exe' node_modules/@playwright/cli/playwright-cli.js --version
Write-Host "Backups: $backup"
