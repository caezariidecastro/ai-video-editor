#requires -Version 7.0
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
$project=Join-Path $script:StudioRoot 'working/20261229-135734-A-it-man-ph-ep001-the-internet-is-down'
$log=Join-Path $project 'recovery/motion-v2'
$null=Invoke-RenderNative $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-v','error','-i',"$project/exports/IT-Man-PH-EP001-Animatic-1080p-v2.mp4",'-map','0:v:0','-f','framemd5','-') $project $log
$hashes=@(Get-Content "$log.stdout.log"|Where-Object{$_ -match '^0,'}|ForEach-Object{($_ -split ',')[-1].Trim()})
if ($hashes.Count -ne 2160) { throw "Unexpected decoded frame count $($hashes.Count)" }
$measurements=foreach ($scene in (Get-Content "$project/timeline.json" -Raw|ConvertFrom-Json).shots) {
    $first=[int]($scene.start*24);$last=$first+[int]($scene.duration*24)-1
    $distinct=@($hashes[$first..$last]|Sort-Object -Unique).Count
    if ($distinct -lt 10) { throw "Insufficient changing frames: $($scene.id)" }
    @{scene=$scene.id;frames=($last-$first+1);uniqueDecodedFrames=$distinct;interpretation='Pixel motion evidence; gesture quality requires visual inspection'}
}
Write-RenderJson "$project/recovery/motion-results.json" @{frames=$hashes.Count;scenes=@($measurements);time=(Get-Date -Format o)}
$measurements | Format-Table
