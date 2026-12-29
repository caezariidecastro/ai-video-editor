#requires -Version 7.0
[CmdletBinding()]
param([Alias('DryRun')][switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib/workstation-install.ps1')
$studioRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
exit (Invoke-StudioWorkstationInstall -Root $studioRoot -CheckOnly:$CheckOnly)
