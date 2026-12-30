#requires -Version 5.1
<#
.SYNOPSIS
Opens PowerShell and restores the recorded BytesStudio workstation tools.
.EXAMPLE
.\install.ps1
.EXAMPLE
.\install.ps1 -CheckOnly -NoNewWindow
#>
[CmdletBinding()]
param(
    [Alias('DryRun')][switch]$CheckOnly,
    [switch]$NoNewWindow,
    [Parameter(DontShow)][switch]$KeepOpen
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'scripts/setup/lib/workstation-install.ps1')
$installExit = 1
try {
    $packages = @(Get-StudioSetupPackages -Root $PSScriptRoot)
    $powerShellPackage = $packages | Where-Object component -eq 'PowerShell' | Select-Object -First 1
    if (-not $powerShellPackage) { throw 'The installer manifest has no PowerShell package.' }
    $pwsh = Find-StudioSetupTool -Package $powerShellPackage
    if (-not $NoNewWindow) {
        $shell = if ($pwsh) { $pwsh } else { Join-Path $env:SystemRoot 'System32/WindowsPowerShell/v1.0/powershell.exe' }
        $arguments = Get-StudioSetupLaunchArguments -ScriptPath $PSCommandPath -CheckOnly:$CheckOnly
        # The requested interactive installation runs in a visible window.
        $process = Start-Process -FilePath $shell -ArgumentList $arguments -WorkingDirectory $PSScriptRoot -PassThru -Wait
        exit $process.ExitCode
    }
    if (-not $pwsh) {
        if ($CheckOnly) {
            Write-Host "Missing: PowerShell $($powerShellPackage.version). Run .\install.ps1 to install the recorded prerequisite."
            $installExit = 2
        } else {
            Install-StudioSetupPackage -Package $powerShellPackage
            $pwsh = Find-StudioSetupTool -Package $powerShellPackage
            if (-not $pwsh) { throw 'PowerShell installation completed but pwsh.exe could not be located. Reopen PowerShell and retry.' }
        }
    }
    if ($pwsh) {
        $workerArguments = @('-NoProfile', '-File', (Join-Path $PSScriptRoot 'scripts/setup/install-workstation.ps1'))
        if ($CheckOnly) { $workerArguments += '-CheckOnly' }
        & $pwsh @workerArguments
        $installExit = $LASTEXITCODE
    }
} catch {
    Write-Host "Installation failed: $($_.Exception.Message)" -ForegroundColor Red
    $installExit = 1
} finally {
    if ($KeepOpen) { $null = Read-Host 'Press Enter to close the installation window' }
}
exit $installExit
