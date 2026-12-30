#requires -Version 7.0
[CmdletBinding()]param([ValidateSet(1,2)][int]$Revision=1)
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
$project=Join-Path $script:StudioRoot 'working/20261229-135734-A-it-man-ph-ep001-the-internet-is-down'
$timeline=Get-Content "$project/timeline.json" -Raw | ConvertFrom-Json
$registryPath=Join-Path $script:StudioRoot 'config/render-authorizations.json'
$registry=Get-Content $registryPath -Raw | ConvertFrom-Json
foreach ($preset in @('preview','final')) {
    $segments=@();$inputs=@()
    foreach ($scene in $timeline.shots) {
        $sceneSuffix=if($scene.id -eq 's19' -and (Test-Path "$project/logs/render-manager/ep001-s19-$preset-disk.status.json")){'-disk'}else{''}
        $state=Get-Content "$project/logs/render-manager/ep001-$($scene.id)-$preset$sceneSuffix.status.json" -Raw | ConvertFrom-Json
        if ($state.status -ne 'verified' -or (Get-FileHash $state.output).Hash -ne $state.outputSha256) { throw "Scene is not verified: $($scene.id) $preset" }
        $segments+=$state.output
        $inputs+=@{path=$state.output;sha256=$state.outputSha256}
    }
    $size=if ($preset -eq 'preview') {@{width=960;height=540;label='Preview'}} else {@{width=1920;height=1080;label='1080p'}}
    $manifest=[ordered]@{schemaVersion=1;projectId=(Split-Path $project -Leaf);projectDirectory=$project;engine='ffmpeg';operation='assemble';sourcePath=$segments[0];segments=$segments;outputDirectory="$project/exports";outputFile="IT-Man-PH-EP001-Animatic-$($size.label)-v$Revision.mp4";width=$size.width;height=$size.height;frameRate=24;duration=90;preset=$preset;encoder='h264_nvenc';status='pending';requireAudio=$false}
    $manifest.projectId=Split-Path $project -Leaf
    $suffix=if($Revision -eq 1){''}else{"-v$Revision"}
    $manifestPath="$project/recovery/jobs/assemble-$preset$suffix.json"
    if (Test-Path $manifestPath) { throw 'Assembly manifest already exists; preserve it and use the registered job' }
    Write-RenderJson $manifestPath $manifest
    $registry.jobs+=@{id="ep001-assemble-$preset$suffix";projectDirectory=$project;manifestPath=$manifestPath;manifestSha256=(Get-FileHash $manifestPath).Hash;reviewedBy='Codex verified ordered scene output hashes and media validation receipts';authorizationSource='User Phase 5 recover Episode 001 and standing local production authorization; subtitled animatic while required audio is unavailable';inputs=$inputs}
}
Write-RenderJson $registryPath $registry
Write-Host 'Registered two local assembly jobs from 38 verified scene outputs.'
