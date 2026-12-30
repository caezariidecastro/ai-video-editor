#requires -Version 7.0
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
$project=Join-Path $script:StudioRoot 'working/20261229-135734-A-it-man-ph-ep001-the-internet-is-down'
& "$PSScriptRoot/measure-episode001-motion.ps1"
& "$PSScriptRoot/check-episode001-subtitles.ps1"
$log=Join-Path $project 'recovery/thumbnail-v2'
$null=Invoke-RenderNative $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-v','error','-n','-ss','10.5','-i',"$project/exports/IT-Man-PH-EP001-Animatic-1080p-v2.mp4",'-frames:v','1',"$project/exports/IT-Man-PH-EP001-Thumbnail-v2.png") $project $log
$subtitle="$project/exports/IT-Man-PH-EP001.srt"
if (Test-Path -LiteralPath $subtitle) {
    if ((Get-FileHash $subtitle).Hash -ne (Get-FileHash "$project/subtitles/IT-Man-PH-EP001.srt").Hash) { throw 'Preserve differing subtitle export' }
} else { [IO.File]::Copy("$project/subtitles/IT-Man-PH-EP001.srt",$subtitle,$false) }
Write-Host 'Motion and subtitle-boundary measurements, thumbnail and original subtitle sidecar saved.'
