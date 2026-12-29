#requires -Version 7.0
$ErrorActionPreference='Stop'
# Recheck the corrected v2 assembly. These stages only read media and create new QA/package artifacts.
& "$PSScriptRoot/recover-episode001.ps1" -Stage ContactSheet
& "$PSScriptRoot/qa-episode001.ps1"
