[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('A','B','C')][string]$Mode,[switch]$PrepareOnly)
if ($PSVersionTable.PSVersion.Major -lt 7) {
    $forward=@('-NoProfile','-File',$PSCommandPath,'-Mode',$Mode)
    if ($PrepareOnly) { $forward+='-PrepareOnly' }
    & pwsh.exe @forward
    exit $LASTEXITCODE
}
$ErrorActionPreference='Stop'
. "$PSScriptRoot/activate.ps1" -NoLocation -Quiet
$promptFile=Join-Path $PSScriptRoot "prompts/mode-$($Mode.ToLower()).md"
if (-not (Test-Path -LiteralPath $promptFile -PathType Leaf)) { throw "Production prompt missing: $promptFile" }
$codexPath=(Get-Command codex.exe -CommandType Application).Source
$logDirectory=Join-Path $PSScriptRoot 'logs/production'
New-Item -ItemType Directory -Force $logDirectory | Out-Null
$stamp=Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$launchFile=Join-Path $logDirectory "$stamp-mode-$Mode-interactive.json"
$prompt="Read AGENTS.md and documentation/production-workflow.md, then $promptFile. Follow the requested production workflow. Preserve completed work and resume an existing matching project when applicable. Keep the current sandbox and human approval settings. Request specific execution approvals through this interactive session. Write actual media measurements and the production outcome to the project's reports; never call a rejected command executed."
$arguments=@('--cd',$PSScriptRoot,'--no-alt-screen',$prompt)
$launch=[ordered]@{timestamp=(Get-Date -Format o);mode=$Mode;promptFile=$promptFile;executable=$codexPath;arguments=$arguments;interactiveRequired=$true;processStarted=$false;exitCode=$null;status='prepared';approvalConfiguration='inherited unchanged'}
$launch | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $launchFile -Encoding utf8NoBOM
if ($PrepareOnly) { Write-Host "Prepared interactive launch: $launchFile"; return }
if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) {
    throw "Human approvals require an interactive terminal. Run .\render-auto.ps1 -Mode $Mode directly in PowerShell 7, without pipes/redirection. For a reviewed local render job use scripts/render/render-project.ps1 from an approval-capable session. Prepared launch: $launchFile"
}
Write-Host 'Starting interactive Codex with the existing approval and sandbox configuration.'
Write-Host "Launch record: $launchFile"
# Keep terminal streams attached. Noninteractive codex exec cannot receive human approvals.
$launch.status='starting'; $launch | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $launchFile -Encoding utf8NoBOM
try {
    & $codexPath @arguments
    $launch.exitCode=$LASTEXITCODE; $launch.processStarted=$true
    $launch.status=if ($LASTEXITCODE -eq 0) {'session_ended'} else {'session_failed'}
} catch { $launch.status='launch_failed'; $launch.error=$_.Exception.Message; throw }
finally {
    $launch.finishedAt=Get-Date -Format o
    $launch | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $launchFile -Encoding utf8NoBOM
}
# Session exit is not evidence of a completed production. Media QA remains project-local.
exit $launch.exitCode
