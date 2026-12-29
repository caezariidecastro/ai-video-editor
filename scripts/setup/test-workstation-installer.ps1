#requires -Version 7.0
# Offline tests. All installation entry points are replaced by failure sentinels.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $PSScriptRoot 'lib/workstation-install.ps1')
$testRoot = Join-Path $root ('cache/installer-tests-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path (Join-Path $testRoot 'config') -Force
$script:checks = 0
function Assert-SetupTest([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
    $script:checks++
    Write-Host "PASS: $Message"
}
function Write-TestJson([string]$Path, $Value) { $Value | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $Path }
function Assert-SetupThrows([scriptblock]$Action, [string]$Pattern, [string]$Message) {
    $caught = $false
    try { & $Action | Out-Null } catch { $caught = $_.Exception.Message -like $Pattern }
    Assert-SetupTest $caught $Message
}

# Parse all shipped entry points without invoking them, including the Windows PowerShell launcher.
foreach ($relative in 'install.ps1', 'scripts/setup/install-workstation.ps1', 'scripts/setup/lib/workstation-install.ps1') {
    $tokens = $null; $parseErrors = $null
    $null = [Management.Automation.Language.Parser]::ParseFile((Join-Path $root $relative), [ref]$tokens, [ref]$parseErrors)
    Assert-SetupTest ($parseErrors.Count -eq 0) "PowerShell syntax: $relative"
}
$arguments = Get-StudioSetupLaunchArguments -ScriptPath 'C:\Studio with spaces\install.ps1' -CheckOnly
Assert-SetupTest ($arguments -eq '-NoProfile -File "C:\Studio with spaces\install.ps1" -NoNewWindow -KeepOpen -CheckOnly') 'Launcher quotes paths with spaces and forwards check-only.'
Assert-SetupTest ($arguments -notmatch 'ExecutionPolicy|RunAs|EncodedCommand') 'Launcher preserves execution policy and normal privilege prompts.'
Assert-SetupThrows { Resolve-StudioSetupPath -Root $testRoot -RelativePath '../outside' } '*leaves the workspace*' 'Portable paths cannot leave the workspace.'
$package = [pscustomobject]@{ component = 'Node'; id = 'OpenJS.NodeJS.LTS'; version = '26.15.1' }
$arguments = Get-StudioWingetInstallArguments -Package $package
Assert-SetupTest (($arguments -join ' ') -like '*--exact --version 26.15.1 --source winget --no-upgrade*') 'WinGet commands select the exact recorded version and prevent upgrades.'
Assert-SetupTest (-not ($arguments | Where-Object { $_ -in '--force', '--allow-reboot', '--ignore-security-hash' })) 'WinGet commands retain integrity checks and do not force installs or reboots.'

# Build a standalone fixture; no live configuration, installed application or production is modified.
Write-TestJson (Join-Path $testRoot 'config/dependencies.lock.json') @{ components = @(@{ component = 'Node'; version = '26.15.1'; executable = '' }) }
Write-TestJson (Join-Path $testRoot 'config/workstation.json') @{ tools = @{ python = @{ otherDetectedVersions = @() }; hyperframes = @{ minNodeVersion = '22.19.0' } } }
$portableFolder = Join-Path $testRoot 'tools/sample/sample-1'
$null = New-Item -ItemType Directory -Path $portableFolder -Force
$binary = Join-Path $portableFolder 'sample.exe'
'test fixture, never executed' | Set-Content -LiteralPath $binary
$portable = @{ name = 'Sample'; destination = 'tools/sample'; folder = 'sample-1'; binaries = @(@{ path = 'sample.exe'; sha256 = (Get-FileHash -LiteralPath $binary).Hash }) }
$manifest = @{ versionSource = 'config/dependencies.lock.json'; packages = @(@{ component = 'Node'; id = 'OpenJS.NodeJS.LTS'; command = ''; paths = @() }); portable = @($portable) }
Write-TestJson (Join-Path $testRoot 'config/install-tools.json') $manifest
Write-TestJson (Join-Path $testRoot 'package.json') @{ dependencies = @{ sample = '1.0.0' }; devDependencies = @{} }
$npmLock = @{ packages = @{ '' = @{ dependencies = @{ sample = '1.0.0' }; devDependencies = @{} }; 'node_modules/sample' = @{ version = '1.0.0' } } }
Write-TestJson (Join-Path $testRoot 'package-lock.json') $npmLock

function Install-StudioSetupPackage { throw 'TEST: unexpected WinGet installation' }
function Install-StudioPortablePackage { throw 'TEST: unexpected download/extraction' }
function Install-StudioNpmPackages { throw 'TEST: unexpected npm installation' }
function Find-StudioSetupTool { return $null }

$exitCode = Invoke-StudioWorkstationInstall -Root $testRoot -CheckOnly
Assert-SetupTest ($exitCode -eq 2) 'Check-only returns incomplete for missing packages without invoking an installer.'
Assert-SetupTest (-not (Test-Path -LiteralPath (Join-Path $testRoot 'reports'))) 'Check-only writes no reports.'
Assert-SetupTest (-not (Test-Path -LiteralPath (Join-Path $testRoot 'logs'))) 'Check-only writes no logs.'

$npmFolder = Join-Path $testRoot 'node_modules/sample'
$null = New-Item -ItemType Directory -Path $npmFolder -Force
Write-TestJson (Join-Path $npmFolder 'package.json') @{ version = '1.0.0' }
function Find-StudioSetupTool { return $binary }
Assert-SetupTest (Get-StudioNpmState -Root $testRoot).ready 'Installed npm packages are checked against the lockfile.'
$protected = @(Get-FileHash -LiteralPath $binary, (Join-Path $testRoot 'package.json'), (Join-Path $testRoot 'package-lock.json'))
$exitCode = Invoke-StudioWorkstationInstall -Root $testRoot
Assert-SetupTest ($exitCode -eq 0) 'Re-running a complete installation reuses tools without invoking any installer.'
Assert-SetupTest (@(Get-ChildItem -LiteralPath (Join-Path $testRoot 'reports/install') -Filter '*.json').Count -eq 1) 'Apply mode preserves per-step results in a local report.'
foreach ($file in $protected) {
    Assert-SetupTest ((Get-FileHash -LiteralPath $file.Path).Hash -eq $file.Hash) "Existing file retained: $(Split-Path $file.Path -Leaf)"
}

'modified fixture' | Set-Content -LiteralPath $binary
$exitCode = Invoke-StudioWorkstationInstall -Root $testRoot -CheckOnly
Assert-SetupTest ($exitCode -eq 1) 'A changed portable binary fails validation without being replaced.'
Write-TestJson (Join-Path $npmFolder 'package.json') @{ version = '2.0.0' }
Assert-SetupThrows { Get-StudioNpmState -Root $testRoot } '*Preserving different installed npm version*' 'A different installed npm version is preserved for review.'
Write-TestJson (Join-Path $testRoot 'package.json') @{ dependencies = @{ sample = '3.0.0' }; devDependencies = @{} }
Assert-SetupThrows { Get-StudioNpmState -Root $testRoot } '*disagree*' 'Out-of-sync package manifests fail before installing dependencies.'

# Exercise the real root launcher while replacing process creation with a harmless recorder.
$global:StudioSetupTestLaunch = $null
function Start-Process {
    param([string]$FilePath, [string]$ArgumentList, [string]$WorkingDirectory, [switch]$PassThru, [switch]$Wait)
    $global:StudioSetupTestLaunch = @{ file = $FilePath; arguments = $ArgumentList; directory = $WorkingDirectory; wait = [bool]$Wait }
    return [pscustomobject]@{ ExitCode = 0 }
}
& (Join-Path $root 'install.ps1') -CheckOnly
Assert-SetupTest ($LASTEXITCODE -eq 0 -and $null -ne $global:StudioSetupTestLaunch) 'Root entry point launches PowerShell and propagates its exit code.'
Assert-SetupTest ($global:StudioSetupTestLaunch.arguments -like '*-NoNewWindow -KeepOpen -CheckOnly') 'Child session receives installation mode and stays open for review.'
Assert-SetupTest ($global:StudioSetupTestLaunch.directory -eq $root -and $global:StudioSetupTestLaunch.wait) 'Launcher uses the repository directory and waits for the installation session.'
Remove-Variable -Name StudioSetupTestLaunch -Scope Global
Write-Host "Installer tests passed: $script:checks. Fixtures retained under $testRoot"
