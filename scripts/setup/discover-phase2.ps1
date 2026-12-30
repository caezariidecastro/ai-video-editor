#requires -Version 7.0
$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$out = Join-Path $root 'reports/phase-2'
if (Test-Path "$out/initial-state.json") { Write-Host 'Initial discovery already captured; preserving original evidence.';exit 0 }
New-Item -ItemType Directory -Force $out,(Join-Path $root 'logs/setup'),(Join-Path $root 'scripts/setup/lib') | Out-Null
Set-Location $root
git status --porcelain=v1 | Set-Content "$out/initial-git-status.txt"
git diff --stat | Set-Content "$out/initial-git-diff-stat.txt"
& 'C:/Program Files/nodejs/npm.cmd' ls --all --json 2>&1 | Set-Content "$out/initial-npm-tree.json"
$paths = foreach ($name in 'node','npm.cmd','py','uv','git','codex','code.cmd','nvidia-smi') {
    $c = Get-Command $name -ErrorAction SilentlyContinue
    [pscustomobject]@{name=$name;path=$c.Source}
}
$apps = Get-ItemProperty 'HKLM:/Software/Microsoft/Windows/CurrentVersion/Uninstall/*','HKLM:/Software/WOW6432Node/Microsoft/Windows/CurrentVersion/Uninstall/*','HKCU:/Software/Microsoft/Windows/CurrentVersion/Uninstall/*' -ErrorAction SilentlyContinue |
    Where-Object DisplayName -Match 'Kdenlive|Audacity|Inkscape|Krita|OBS Studio|VLC|Visual Studio Code|Python 3.11' |
    Select-Object DisplayName,DisplayVersion,InstallLocation,DisplayIcon
$initial = [ordered]@{
    timestamp=(Get-Date -Format o); powerShell=$PSVersionTable.PSVersion.ToString();pwsh=(Get-Process -Id $PID).Path
    cpu=Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors
    os=Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,TotalVisibleMemorySize,FreePhysicalMemory
    gpu=(& nvidia-smi --query-gpu=name,driver_version,memory.total,memory.used --format=csv,noheader)
    disks=Get-PSDrive -PSProvider FileSystem | Select-Object Name,Root,Free,Used
    nasAvailable=Test-Path 'Y:/BytesStudio';executables=$paths;desktop=$apps
    hashes=Get-FileHash package.json,package-lock.json,activate.ps1,config/workstation.json,config/storage.json,scripts/setup/blender-smoke.py -Algorithm SHA256
}
$initial | ConvertTo-Json -Depth 12 | Set-Content "$out/initial-state.json"
$initial | ConvertTo-Json -Depth 12
Invoke-WebRequest 'https://download.blender.org/release/Blender4.5/' -OutFile "$out/blender-official-directory.html"
Invoke-WebRequest 'https://download.blender.org/release/Blender4.5/blender-4.5.18.sha256' -OutFile "$out/blender-official.sha256"
Get-FileHash 'cache/downloads/blender-4.5.18-windows-x64.zip' -Algorithm SHA256 | ConvertTo-Json | Set-Content "$out/blender-archive-hash.json"
$meta = Invoke-RestMethod 'https://registry.npmjs.org/@playwright%2fcli/0.1.27'
$meta | ConvertTo-Json -Depth 30 | Set-Content "$out/playwright-registry-metadata.json"
$meta | Select-Object name,version,engines,repository,maintainers,dist,scripts,dependencies | ConvertTo-Json -Depth 10
Invoke-WebRequest 'https://raw.githubusercontent.com/microsoft/playwright-cli/v0.1.27/package.json' -OutFile "$out/playwright-official-package.json"
Get-Content "$out/blender-official.sha256"
Get-Content "$out/blender-archive-hash.json"
