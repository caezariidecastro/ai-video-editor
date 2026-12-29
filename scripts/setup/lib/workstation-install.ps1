#requires -Version 5.1
# Definitions only: dot-sourcing this file performs no installation.
function Get-StudioSetupLaunchArguments {
    param([string]$ScriptPath, [switch]$CheckOnly)
    $arguments = '-NoProfile -File "' + $ScriptPath + '" -NoNewWindow -KeepOpen'
    if ($CheckOnly) { $arguments += ' -CheckOnly' }
    return $arguments
}

function Resolve-StudioSetupPath {
    param([string]$Root, [string]$RelativePath)
    $rootPath = [IO.Path]::GetFullPath($Root).TrimEnd('\', '/')
    $path = [IO.Path]::GetFullPath((Join-Path $rootPath $RelativePath))
    if (-not $path.StartsWith($rootPath + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Setup path leaves the workspace: $RelativePath"
    }
    return $path
}

function Get-StudioSetupPackages {
    param([string]$Root)
    $manifest = Get-Content -LiteralPath (Join-Path $Root 'config/install-tools.json') -Raw | ConvertFrom-Json
    $dependencies = Get-Content -LiteralPath (Join-Path $Root $manifest.versionSource) -Raw | ConvertFrom-Json
    foreach ($entry in $manifest.packages) {
        $record = @($dependencies.components | Where-Object component -eq $entry.component)
        if ($record.Count -ne 1) { throw "Expected one version record for $($entry.component)." }
        $version = ($record[0].version -split ' ')[0] -replace '\.windows\.', '.'
        if ($entry.component -eq 'VLC') { $version = ([version]($version.Replace(',', '.'))).ToString(3) }
        if ($version -notmatch '^\d+(\.\d+){1,3}$') { throw "Invalid package version for $($entry.component): $version" }
        [pscustomobject]@{
            component = $entry.component; id = $entry.id; version = $version
            command = $entry.command; paths = @($entry.paths); recordedPath = $record[0].executable
        }
    }
}

function Find-StudioSetupTool {
    param($Package)
    $candidates = @($Package.paths | ForEach-Object { [Environment]::ExpandEnvironmentVariables($_) })
    # Recorded paths are additional evidence for this workstation, not prerequisites on a new PC.
    $candidates += $Package.recordedPath
    if ($Package.command) {
        $command = Get-Command $Package.command -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($command) { $candidates += $command.Source }
    }
    foreach ($candidate in $candidates) {
        if (-not $candidate) { continue }
        $files = @(Get-Item -Path $candidate -ErrorAction SilentlyContinue | Where-Object { -not $_.PSIsContainer -and $_.Length -gt 0 })
        if ($files.Count) { return $files[0].FullName }
    }
    return $null
}

function Get-StudioWingetInstallArguments {
    param($Package)
    return @('install', '--id', $Package.id, '--exact', '--version', $Package.version, '--source', 'winget',
        '--no-upgrade', '--silent', '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity')
}

function Install-StudioSetupPackage {
    param($Package)
    $winget = Get-Command winget.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $winget) { throw 'WinGet is missing. Install Microsoft App Installer, then rerun install.ps1.' }
    # Preserve registered installations even if they were placed in an unrecognized directory.
    & $winget.Source list --id $Package.id --exact --source winget --accept-source-agreements --disable-interactivity | Out-Host
    $listExit = $LASTEXITCODE
    if ($listExit -eq 0) { throw "$($Package.component) is registered as installed but its executable was not found. Locate it before repairing; no reinstall attempted." }
    # APPINSTALLER_CLI_ERROR_NO_APPLICATIONS_FOUND is the only safe reason to install.
    if ($listExit -ne -1978335212) { throw "WinGet inventory failed for $($Package.id) (exit $listExit); no installation attempted." }
    & $winget.Source show --id $Package.id --exact --version $Package.version --source winget --accept-source-agreements --disable-interactivity | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "Recorded version unavailable: $($Package.id) $($Package.version). No newer version was substituted." }
    $arguments = Get-StudioWingetInstallArguments -Package $Package
    & $winget.Source @arguments | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "WinGet failed for $($Package.id) (exit $LASTEXITCODE). Review its output before retrying." }
    # New package PATH entries are only imported into this process.
    $paths = @($env:PATH -split ';') + @([Environment]::GetEnvironmentVariable('PATH', 'Machine') -split ';') + @([Environment]::GetEnvironmentVariable('PATH', 'User') -split ';')
    $env:PATH = (@($paths | Where-Object { $_ } | Select-Object -Unique)) -join ';'
}

function Test-StudioPortableInstallation {
    param([string]$Folder, $Package)
    foreach ($binary in $Package.binaries) {
        $file = Join-Path $Folder $binary.path
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { return $false }
        if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ine $binary.sha256) {
            throw "Preserving changed binary: $file. Its SHA256 differs from the recorded installation."
        }
    }
    return $true
}

function Install-StudioPortablePackage {
    param([string]$Root, $Package)
    $parent = Resolve-StudioSetupPath -Root $Root -RelativePath $Package.destination
    $destination = Resolve-StudioSetupPath -Root $Root -RelativePath ($Package.destination + '/' + $Package.folder)
    if (Test-Path -LiteralPath $destination) { throw "Preserving partial installation: $destination. Review it before retrying." }
    $cache = Resolve-StudioSetupPath -Root $Root -RelativePath 'cache/downloads'
    $null = New-Item -ItemType Directory -Path $cache -Force
    $archive = Join-Path $cache ([uri]$Package.url).Segments[-1]
    if (-not (Test-Path -LiteralPath $archive -PathType Leaf)) {
        $partial = $archive + '.' + [guid]::NewGuid().ToString('N') + '.partial'
        Invoke-WebRequest -Uri $Package.url -OutFile $partial -TimeoutSec 1800
        if ((Get-FileHash -LiteralPath $partial -Algorithm SHA256).Hash -ine $Package.archiveSha256) { throw "Archive SHA256 mismatch: $partial" }
        Move-Item -LiteralPath $partial -Destination $archive
    }
    if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ine $Package.archiveSha256) { throw "Preserving changed cached archive: $archive" }
    $staging = Resolve-StudioSetupPath -Root $Root -RelativePath ('cache/install-' + [guid]::NewGuid().ToString('N'))
    Expand-Archive -LiteralPath $archive -DestinationPath $staging
    $source = Resolve-StudioSetupPath -Root $Root -RelativePath ('cache/' + (Split-Path $staging -Leaf) + '/' + $Package.folder)
    if (-not (Test-StudioPortableInstallation -Folder $source -Package $Package)) { throw "Verified archive lacks the expected binaries: $($Package.name)" }
    $null = New-Item -ItemType Directory -Path $parent -Force
    # Both absolute paths have been checked to remain inside this workspace.
    Move-Item -LiteralPath $source -Destination $destination
    if (-not (Test-StudioPortableInstallation -Folder $destination -Package $Package)) { throw "Portable installation incomplete: $($Package.name)" }
}

function Get-StudioNpmState {
    param([string]$Root)
    $lock = Get-Content -LiteralPath (Join-Path $Root 'package-lock.json') -Raw | ConvertFrom-Json -AsHashtable
    $package = Get-Content -LiteralPath (Join-Path $Root 'package.json') -Raw | ConvertFrom-Json -AsHashtable
    foreach ($kind in 'dependencies', 'devDependencies') {
        foreach ($name in $package[$kind].Keys) {
            if ($package[$kind][$name] -ne $lock.packages[''][$kind][$name]) { throw "package.json and package-lock.json disagree for $name." }
        }
    }
    $missing = [Collections.Generic.List[string]]::new()
    foreach ($key in $lock.packages.Keys) {
        if (-not $key.StartsWith('node_modules/')) { continue }
        $metadata = Join-Path (Join-Path $Root $key) 'package.json'
        if (-not (Test-Path -LiteralPath $metadata -PathType Leaf)) {
            if (-not $lock.packages[$key].optional) { $missing.Add($key) }
            continue
        }
        $installed = Get-Content -LiteralPath $metadata -Raw | ConvertFrom-Json
        if ($installed.version -ne $lock.packages[$key].version) { throw "Preserving different installed npm version: $key ($($installed.version))." }
    }
    return [pscustomobject]@{ ready = ($missing.Count -eq 0); missing = @($missing.ToArray()) }
}

function Install-StudioNpmPackages {
    param([string]$Root, [string]$Node)
    $tree = Join-Path $Root 'node_modules'
    if ((Test-Path -LiteralPath $tree) -and @(Get-ChildItem -LiteralPath $tree -Force).Count) {
        throw 'The npm installation is partial. Existing node_modules is preserved; review a scoped repair rather than deleting it with npm ci.'
    }
    $npm = Join-Path (Split-Path $Node -Parent) 'node_modules/npm/bin/npm-cli.js'
    if (-not (Test-Path -LiteralPath $npm -PathType Leaf)) { throw 'Node exists but its bundled npm CLI is missing. Repair the Node installation explicitly.' }
    $before = @(Get-FileHash -LiteralPath (Join-Path $Root 'package.json'), (Join-Path $Root 'package-lock.json'))
    $oldBrowserSetting = [Environment]::GetEnvironmentVariable('PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD', 'Process')
    Push-Location -LiteralPath $Root
    try {
        $env:PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = '1'
        & $Node $npm ci --ignore-scripts --include=dev --no-audit --no-fund | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "Locked npm installation failed (exit $LASTEXITCODE). Existing sources and lockfiles were retained." }
        foreach ($file in $before) {
            if ((Get-FileHash -LiteralPath $file.Path).Hash -ne $file.Hash) { throw "Protected npm manifest changed: $($file.Path)" }
        }
    } finally {
        Pop-Location
        [Environment]::SetEnvironmentVariable('PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD', $oldBrowserSetting, 'Process')
    }
    if (-not (Get-StudioNpmState -Root $Root).ready) { throw 'Locked npm packages are still incomplete.' }
}

function Invoke-StudioWorkstationInstall {
    param([string]$Root, [switch]$CheckOnly)
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or [Runtime.InteropServices.RuntimeInformation]::OSArchitecture -ne 'X64') { throw 'This installer targets Windows x64.' }
    $manifest = Get-Content -LiteralPath (Join-Path $Root 'config/install-tools.json') -Raw | ConvertFrom-Json
    $config = Get-Content -LiteralPath (Join-Path $Root 'config/workstation.json') -Raw | ConvertFrom-Json
    $results = [Collections.Generic.List[object]]::new()
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
    $reportPath = Resolve-StudioSetupPath -Root $Root -RelativePath "reports/install/workstation-$stamp.json"
    $logPath = Resolve-StudioSetupPath -Root $Root -RelativePath "logs/setup/workstation-$stamp.log"
    if (-not $CheckOnly) {
        $null = New-Item -ItemType Directory -Path (Split-Path $reportPath -Parent), (Split-Path $logPath -Parent) -Force
    }
    function Write-SetupResult([string]$Name, [string]$Status, [string]$Detail) {
        $results.Add([ordered]@{ component = $Name; status = $Status; detail = $Detail; timestamp = Get-Date -Format o })
        $line = "[$($Status.ToUpperInvariant())] $Name - $Detail"
        Write-Host $line
        if (-not $CheckOnly) {
            $line | Add-Content -LiteralPath $logPath
            [ordered]@{ schemaVersion = 1; root = $Root; timestamp = Get-Date -Format o; results = @($results.ToArray()) } |
                ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $reportPath
        }
    }
    Write-Host 'BytesStudio workstation setup: preserve existing tools; restore missing recorded versions.'
    if ($CheckOnly) { Write-Host 'Check-only: no downloads, installations, reports or configuration changes.' }
    foreach ($package in @(Get-StudioSetupPackages -Root $Root)) {
        try {
            $path = Find-StudioSetupTool -Package $package
            if ($path) {
                $observed = (Get-Item -LiteralPath $path).VersionInfo.ProductVersion
                Write-SetupResult $package.component 'reused' "Found $path (recorded $($package.version); file version $observed)."
            } elseif ($CheckOnly) {
                Write-SetupResult $package.component 'missing' "Install $($package.id) $($package.version)."
            } else {
                Install-StudioSetupPackage -Package $package
                $path = Find-StudioSetupTool -Package $package
                if (-not $path) { throw 'Installer returned success but no executable was found. Reopen PowerShell and inspect the installation.' }
                Write-SetupResult $package.component 'installed' "$($package.id) $($package.version): $path"
            }
        } catch { Write-SetupResult $package.component 'failed' $_.Exception.Message }
    }
    foreach ($package in $manifest.portable) {
        try {
            $folder = Resolve-StudioSetupPath -Root $Root -RelativePath ($package.destination + '/' + $package.folder)
            if (Test-StudioPortableInstallation -Folder $folder -Package $package) {
                Write-SetupResult $package.name 'reused' 'Installed executable SHA256 identities match.'
            } elseif ($CheckOnly) {
                Write-SetupResult $package.name 'missing' "Restore the verified portable package into $folder."
            } else {
                Install-StudioPortablePackage -Root $Root -Package $package
                Write-SetupResult $package.name 'installed' "Verified portable installation: $folder"
            }
        } catch { Write-SetupResult $package.name 'failed' $_.Exception.Message }
    }
    try {
        if ((Get-StudioNpmState -Root $Root).ready) {
            Write-SetupResult 'Project npm packages' 'reused' 'Installed package versions match package-lock.json.'
        } elseif ($CheckOnly) {
            Write-SetupResult 'Project npm packages' 'missing' 'Restore package-lock.json with npm ci; no lifecycle scripts or browser downloads.'
        } else {
            $nodePackage = Get-StudioSetupPackages -Root $Root | Where-Object component -eq 'Node' | Select-Object -First 1
            $node = Find-StudioSetupTool -Package $nodePackage
            if (-not $node) { throw 'Node is unavailable; npm installation cannot continue.' }
            $version = & $node --version
            if ($LASTEXITCODE -ne 0 -or [version]($version.TrimStart('v')) -lt [version]$config.tools.hyperframes.minNodeVersion) { throw 'Installed Node does not meet the configured HyperFrames minimum. Existing Node was preserved.' }
            Install-StudioNpmPackages -Root $Root -Node $node
            Write-SetupResult 'Project npm packages' 'installed' 'Restored and checked package-lock.json; package manifests preserved.'
        }
    } catch { Write-SetupResult 'Project npm packages' 'failed' $_.Exception.Message }
    # uv-managed interpreters support the existing research guides; no Python packages or models are added.
    foreach ($version in @($config.tools.python.otherDetectedVersions)) {
        try {
            $uvPackage = Get-StudioSetupPackages -Root $Root | Where-Object component -eq 'uv' | Select-Object -First 1
            $uv = Find-StudioSetupTool -Package $uvPackage
            if (-not $uv) {
                if ($CheckOnly) { Write-SetupResult "Managed Python $version" 'missing' 'uv must be restored first.'; continue }
                throw 'uv is unavailable.'
            }
            $python = & $uv python find --managed-python --offline --no-cache --no-config --no-python-downloads $version 2>$null
            if ($LASTEXITCODE -eq 0) {
                Write-SetupResult "Managed Python $version" 'reused' "$python"
            } elseif ($CheckOnly) {
                Write-SetupResult "Managed Python $version" 'missing' 'Restore the exact interpreter using uv python install.'
            } else {
                & $uv python install --no-config $version | Out-Host
                if ($LASTEXITCODE -ne 0) { throw "uv interpreter installation failed (exit $LASTEXITCODE)." }
                Write-SetupResult "Managed Python $version" 'installed' 'Exact managed interpreter restored.'
            }
        } catch { Write-SetupResult "Managed Python $version" 'failed' $_.Exception.Message }
    }
    Write-Host 'Project skills ship in .agents/skills. Optional AI, speech models and pending desktop acceptance tests remain separate.'
    $failed = @($results | Where-Object { $_.status -eq 'failed' }).Count
    $missing = @($results | Where-Object { $_.status -eq 'missing' }).Count
    Write-Host "Setup finished: $failed failed, $missing missing."
    if (-not $CheckOnly) { Write-Host "Report: $reportPath`nLog: $logPath" }
    if ($failed) { return 1 }
    if ($missing) { return 2 }
    return 0
}
