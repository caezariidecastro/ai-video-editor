#requires -Version 7.0
[CmdletBinding()]
param([Parameter(Mandatory)][string]$ManifestPath, [Parameter(Mandatory)][string]$AuthorizationId, [switch]$Execute, [switch]$ValidateExisting, [switch]$WaitForLock)
. "$PSScriptRoot/common.ps1"
$job=Get-RenderJob $ManifestPath $AuthorizationId
$plan=[ordered]@{project=$job.project;engine=$job.manifest.engine;operation=$job.manifest.operation;source=$job.source;output=$job.output;manifestSha256=$job.authorization.manifestSha256;reviewedBy=$job.authorization.reviewedBy;authorizationSource=$job.authorization.authorizationSource;execute=[bool]$Execute}
if (-not $Execute) { $plan | ConvertTo-Json; return }
# This flag records the caller's decision. It grants no OS/Codex permission and never retries a denial.
$locks=Join-Path $script:StudioRoot 'working/.render-manager'
New-Item -ItemType Directory -Force $locks | Out-Null
$lock=$null
try {
    $waitTimer=[Diagnostics.Stopwatch]::StartNew();$nextWaitMessage=0
    while (-not $lock) {
        try { $lock=[IO.File]::Open((Join-Path $locks 'workstation.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None) }
        catch [IO.IOException] {
            $code=$_.Exception.HResult -band 65535
            if (-not $WaitForLock -or $code -notin @(32,33) -or $waitTimer.Elapsed.TotalSeconds -ge 1800) { throw }
            if ($waitTimer.Elapsed.TotalSeconds -ge $nextWaitMessage) {
                Write-Host "Authorized job $AuthorizationId is waiting for the workstation render slot; $([int]$waitTimer.Elapsed.TotalSeconds)s. Existing owner is preserved."
                $nextWaitMessage=$waitTimer.Elapsed.TotalSeconds+20
            }
            Start-Sleep -Seconds 1
        }
    }
    $waitTimer.Stop()
    $job=Get-RenderJob $ManifestPath $AuthorizationId
    New-Item -ItemType Directory -Force $job.outputDirectory | Out-Null
    $logDirectory=Join-Path $job.project 'logs/render-manager'
    New-Item -ItemType Directory -Force $logDirectory | Out-Null
    $statePath=Join-Path $logDirectory "$AuthorizationId.status.json"
    $old=$null
    if ($ValidateExisting) {
        $validation=& "$PSScriptRoot/validate-output.ps1" -ManifestPath $ManifestPath -AuthorizationId $AuthorizationId
        $state=[ordered]@{projectId=$job.manifest.projectId;status='verified';attempts=0;manifestSha256=$job.authorization.manifestSha256;inputFingerprint=$job.inputFingerprint;output=$job.output;outputSha256=(Get-FileHash $job.output).Hash;validation=$validation;adoptedExisting=$true;verifiedAt=(Get-Date -Format o)}
        if (Test-Path -LiteralPath $statePath) {
            $previousState=Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
            $state.attempts=$previousState.attempts; $state.previousState=$previousState
        }
        Write-RenderJson $statePath $state
        Write-Host "Validated existing output without rerendering: $($job.output)"; return
    }
    if (Test-Path -LiteralPath $statePath) {
        $old=Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
        if ($old.status -eq 'running') {
            foreach ($command in Get-ChildItem $logDirectory -Filter "$AuthorizationId-*.command.json") {
                $previous=Get-Content $command.FullName -Raw | ConvertFrom-Json
                if ($previous.status -eq 'running' -and $previous.pid) {
                    $live=Get-Process -Id $previous.pid -ErrorAction SilentlyContinue
                    if ($live -and $live.Path -ieq $previous.executable -and [Math]::Abs(($live.StartTime.ToUniversalTime()-([datetime]$previous.startedAt).ToUniversalTime()).TotalSeconds) -lt 5) { throw "Recorded render process $($previous.pid) is still alive; inspect it before resuming" }
                }
            }
        }
        if ($old.status -eq 'verified' -and 'inputFingerprint' -in $old.PSObject.Properties.Name -and $old.inputFingerprint -eq $job.inputFingerprint -and $old.manifestSha256 -eq $job.authorization.manifestSha256 -and (Test-Path -LiteralPath $job.output) -and (Get-FileHash $job.output).Hash -eq $old.outputSha256) {
            & "$PSScriptRoot/validate-output.ps1" -ManifestPath $ManifestPath -AuthorizationId $AuthorizationId
            Write-Host "Reused verified output: $($job.output)"; return
        }
        if ($old.attempts -ge 3) { throw 'Three attempts already recorded; inspect/correct the job before authorizing a revised manifest' }
    }
    if (Test-Path -LiteralPath $job.output) { throw 'Output exists but is not a reusable verified result; choose a new versioned filename' }
    $state=[ordered]@{projectId=$job.manifest.projectId;status='running';attempts=1;manifestSha256=$job.authorization.manifestSha256;inputFingerprint=$job.inputFingerprint;startedAt=(Get-Date -Format o);output=$job.output;managerPid=$PID}
    if ($old) { $state.attempts=[int]$old.attempts+1 }
    Write-RenderJson $statePath $state
    $logBase=Join-Path $logDirectory "$AuthorizationId-$((Get-Date).ToString('yyyyMMdd-HHmmss-fff'))"
    try {
        $result=& "$PSScriptRoot/render-$($job.manifest.engine).ps1" -Job $job -LogBase $logBase
        $validation=& "$PSScriptRoot/validate-output.ps1" -ManifestPath $ManifestPath -AuthorizationId $AuthorizationId -LogBase "$logBase-validation"
        $state.status='verified'; $state.validation=$validation; $state.outputSha256=(Get-FileHash $job.output).Hash; $state.render=$result
        $state.finishedAt=Get-Date -Format o; Write-RenderJson $statePath $state
        Write-Host "Verified output: $($job.output)"
    } catch {
        $state.status='failed'; $state.error=$_.Exception.Message; $state.finishedAt=Get-Date -Format o
        Write-RenderJson $statePath $state; throw
    }
} finally { if ($lock) { $lock.Dispose() } }
