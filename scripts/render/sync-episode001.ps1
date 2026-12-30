#requires -Version 7.0
[CmdletBinding()]param([switch]$Execute)
$ErrorActionPreference='Stop'
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
. "$root/activate.ps1" -NoLocation -Quiet
$storage=Get-Content "$root/config/storage.json" -Raw | ConvertFrom-Json
$identifier='20261229-135734-A-it-man-ph-ep001-the-internet-is-down'
$project=Join-Path $storage.storage.working $identifier
$destination=Join-Path $storage.storage.projects "$identifier/recovery-20261229-v1"
$exports=Join-Path $storage.storage.exports "$identifier/recovery-20261229-v1"
foreach ($target in @($destination,$exports)) {
    $expected=[IO.Path]::GetFullPath($storage.storage.shared).TrimEnd('\','/')+'\'
    if (-not [IO.Path]::GetFullPath($target).StartsWith($expected,[StringComparison]::OrdinalIgnoreCase)) { throw 'Sync destination is outside the configured shared studio' }
}
$credentialFile=Join-Path ([Environment]::GetFolderPath('UserProfile')) '.config/.env'
# Check the configured credential location first. Existing authenticated drive access needs no credential values.
$credentialMetadata=if (Test-Path -LiteralPath $credentialFile -PathType Leaf) { 'available; not loaded because mapped-drive authentication is used' } else { 'unavailable; no new authentication attempted' }
$files=[Collections.Generic.List[object]]::new()
foreach ($name in @('SCREENPLAY.md','STORYBOARD.md','SPEC.md','README.md','characters.json','timeline.json','dialogue-manifest.json','render-manifest.json','production-status.json','production.log')) {
    $files.Add(@{source=(Join-Path $project $name);target=(Join-Path $destination $name)})
}
foreach ($directory in @('sources','subtitles','reports','recovery/jobs','recovery/browser-v3','recovery/stills-v2','recovery/subtitle-boundaries-v2')) {
    foreach ($file in Get-ChildItem -LiteralPath (Join-Path $project $directory) -Recurse -File | Where-Object { $_.FullName -notmatch '[\\/](\.hyperframes|node_modules)[\\/]' }) {
        $relative=[IO.Path]::GetRelativePath($project,$file.FullName)
        $files.Add(@{source=$file.FullName;target=(Join-Path $destination $relative)})
    }
}
foreach ($name in @('preservation.json','visual-review.json','measured-delivery.json','motion-results.json')) {
    $files.Add(@{source="$project/recovery/$name";target=(Join-Path $destination "recovery/$name")})
}
foreach ($file in @(if (Test-Path -LiteralPath "$project/exports") { Get-ChildItem -LiteralPath "$project/exports" -File }) | Where-Object { ($_.Name -match '^IT-Man-PH-EP001-(Animatic|Contact-Sheet|Thumbnail)' -and $_.Name -match '-v2\.(mp4|png)$') -or $_.Extension -eq '.srt' }) {
    $files.Add(@{source=$file.FullName;target=(Join-Path $exports $file.Name)})
}
$plan=[ordered]@{timestamp=(Get-Date -Format o);project=$project;sourceDestination=$destination;exportDestination=$exports;files=$files.ToArray();credentialLocation=$credentialFile;credentials=$credentialMetadata;status='planned';execute=[bool]$Execute}
if (-not $Execute) {
    $plan | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath "$project/recovery/nas-sync-plan.json" -Encoding utf8NoBOM
    [pscustomobject]@{sourceDestination=$destination;exportDestination=$exports;fileCount=$files.Count;nasAvailable=(Test-Path -LiteralPath $storage.storage.shared -PathType Container);credentialLocation=$credentialFile;credentials=$credentialMetadata;plan="$project/recovery/nas-sync-plan.json"} | ConvertTo-Json
    return
}
if (-not (Test-Path -LiteralPath $storage.storage.shared -PathType Container)) { throw 'Configured NAS is unavailable in this process; keep local production and record sync pending' }
$copied=0; $reused=0
try {
foreach ($file in $files) {
    if (-not (Test-Path -LiteralPath $file.source -PathType Leaf)) { throw "Required source missing: $($file.source)" }
    $sourceHash=(Get-FileHash -LiteralPath $file.source -Algorithm SHA256).Hash
    if (Test-Path -LiteralPath $file.target) {
        if ((Get-FileHash -LiteralPath $file.target -Algorithm SHA256).Hash -ne $sourceHash) { throw "Preserve existing NAS file; choose another version: $($file.target)" }
        $reused++
    } else {
        New-Item -ItemType Directory -Force (Split-Path $file.target -Parent) | Out-Null
        # Copy without replacement. Do not remap drives or change stored credentials.
        [IO.File]::Copy($file.source,$file.target,$false)
        if ((Get-FileHash -LiteralPath $file.target -Algorithm SHA256).Hash -ne $sourceHash) { throw "NAS checksum mismatch: $($file.target)" }
        $copied++
    }
    $file.sha256=$sourceHash
    if (($copied+$reused) % 20 -eq 0) { Write-Host "NAS verified $($copied+$reused)/$($files.Count) files." }
}
$plan.status='verified';$plan.finishedAt=Get-Date -Format o;$plan.copied=$copied;$plan.reused=$reused
$plan | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath "$project/recovery/nas-sync.json" -Encoding utf8NoBOM
$status=Get-Content "$project/production-status.json" -Raw|ConvertFrom-Json
$status.nas.status='verified';$status.nas.pendingFiles=@();$status.nas.observation="Checksum-verified project/export snapshot; final status is in completion/production-status-final.json. Receipt: recovery/nas-sync.json. $($plan.finishedAt)"
$status.updatedAt=Get-Date -Format o
$status|ConvertTo-Json -Depth 50|Set-Content "$project/production-status.json" -Encoding utf8NoBOM
$completion=Join-Path $destination 'completion'
New-Item -ItemType Directory -Force $completion | Out-Null
$finalStatus=Join-Path $completion 'production-status-final.json'
if (Test-Path -LiteralPath $finalStatus) { throw 'Preserve existing finalized NAS status; select a new snapshot version' }
[IO.File]::Copy("$project/production-status.json",$finalStatus,$false)
if ((Get-FileHash $finalStatus).Hash -ne (Get-FileHash "$project/production-status.json").Hash) { throw 'Final NAS status checksum mismatch' }
$remoteReceipt=Join-Path $destination 'recovery/nas-sync.json'
if (Test-Path -LiteralPath $remoteReceipt) { throw 'Preserve existing NAS receipt; select a new snapshot version' }
[IO.File]::Copy("$project/recovery/nas-sync.json",$remoteReceipt,$false)
if ((Get-FileHash $remoteReceipt).Hash -ne (Get-FileHash "$project/recovery/nas-sync.json").Hash) { throw 'NAS receipt checksum mismatch' }
Write-Host "NAS synchronization verified: $copied copied, $reused reused. Sources: $destination; exports: $exports"
} catch {
    $plan.status='pending';$plan.error=$_.Exception.Message;$plan.copied=$copied;$plan.reused=$reused;$plan.failedAt=Get-Date -Format o
    $plan|ConvertTo-Json -Depth 12|Set-Content -LiteralPath "$project/recovery/nas-sync.json" -Encoding utf8NoBOM
    $status=Get-Content "$project/production-status.json" -Raw|ConvertFrom-Json
    $status.nas.status='pending';$status.nas.observation="Transfer incomplete: $($_.Exception.Message). See recovery/nas-sync.json."
    $status|ConvertTo-Json -Depth 50|Set-Content -LiteralPath "$project/production-status.json" -Encoding utf8NoBOM
    throw
}
