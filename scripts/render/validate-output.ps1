#requires -Version 7.0
[CmdletBinding()]
param([Parameter(Mandatory)][string]$ManifestPath,[Parameter(Mandatory)][string]$AuthorizationId,[string]$LogBase)
if (-not (Get-Command Get-RenderJob -ErrorAction SilentlyContinue)) { . "$PSScriptRoot/common.ps1" }
$job=Get-RenderJob $ManifestPath $AuthorizationId; $m=$job.manifest
if (-not (Test-Path -LiteralPath $job.output -PathType Leaf) -or (Get-Item $job.output).Length -le 0) { throw 'Rendered output is missing/empty' }
if (-not $LogBase) {
    $directory=Join-Path $job.project 'logs/render-manager'; New-Item -ItemType Directory -Force $directory | Out-Null
    $LogBase=Join-Path $directory "validation-$((Get-Date).ToString('yyyyMMdd-HHmmss-fff'))"
}
$null=Invoke-RenderNative $env:HYPERFRAMES_FFPROBE_PATH @('-v','error','-count_frames','-show_streams','-show_format','-of','json',$job.output) $job.project "$LogBase-probe"
$probe=Get-Content "$LogBase-probe.stdout.log" -Raw | ConvertFrom-Json
$video=@($probe.streams | Where-Object codec_type -eq 'video')
if ($video.Count -ne 1 -or $video[0].width -ne $m.width -or $video[0].height -ne $m.height) { throw 'Video dimensions/stream count differ from the manifest' }
$video=$video[0]
if ($job.output.EndsWith('.mp4')) {
    $ratio=$video.avg_frame_rate -split '/'; $fps=[double]$ratio[0]/[double]$ratio[1]
    if ([Math]::Abs($fps-$m.frameRate) -gt 0.001 -or [Math]::Abs([double]$probe.format.duration-$m.duration) -gt 0.15) { throw 'Duration or frame rate differs from the manifest' }
    if ($video.codec_name -ne 'h264' -or $video.pix_fmt -ne 'yuv420p') { throw 'Expected H.264, yuv420p' }
    if ([int]$video.nb_read_frames -ne [Math]::Round($m.duration*$m.frameRate)) { throw 'Decoded frame count differs from the manifest' }
    $audio=@($probe.streams | Where-Object codec_type -eq 'audio')
    if ($m.requireAudio -and ($audio.Count -eq 0 -or $audio[0].codec_name -ne 'aac')) { throw 'Required AAC audio is missing' }
    if ($audio.Count -gt 0 -and [Math]::Abs([double]$audio[0].start_time-[double]$video.start_time) -gt 0.15) { throw 'Audio/video stream starts differ by more than 150ms' }
}
$null=Invoke-RenderNative $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-v','error','-xerror','-i',$job.output,'-f','null','-') $job.project "$LogBase-decode"
[pscustomobject]@{verifiedAt=(Get-Date -Format o);path=$job.output;sha256=(Get-FileHash $job.output).Hash;width=$video.width;height=$video.height;codec=$video.codec_name;probe="$LogBase-probe.stdout.log";decodeExitCode=0;visualAndSpeechReview='separate required QA'}
