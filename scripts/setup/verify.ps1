#requires -Version 7.0
[CmdletBinding()]param([switch]$SkipDesktop)
. "$PSScriptRoot/lib/common.ps1"
. "$PSScriptRoot/lib/workloads.ps1"
$work="$script:ReportRoot/ffmpeg/$script:Stamp"
New-Item -ItemType Directory -Force $work | Out-Null
Test-Case 'Blender background embedded Python and bpy' {
    $r=Invoke-Tool 'blender-python' $env:BLENDER_PATH @('--background','--factory-startup','--disable-autoexec','--python-exit-code','17','--python-expr','import bpy,sys; assert bpy.app.version[:3] == (4,5,18); print("BPY_OK",sys.version,bpy.app.version_string)')
    Assert-True ($r.stdout -match 'BPY_OK') 'Blender Python marker missing';$r.stdout.Trim()
}
Test-Case 'Blender EEVEE image' { Invoke-BlenderWorkload "$script:ReportRoot/blender-test.png" }
Test-Case 'Playwright CLI 0.1.27' { $r=Invoke-Tool 'playwright-version' $script:Node @($script:PwCli,'--version');Assert-True ($r.stdout.Trim() -eq '0.1.27') 'Playwright CLI mismatch';$r.stdout.Trim() }
Test-Case 'HyperFrames doctor' { $r=Invoke-Tool 'hyperframes-doctor' $script:Node @($script:HfCli,'doctor','--json');$d=$r.stdout | ConvertFrom-Json;Assert-True ($d.renderReady -eq $true) 'Not render ready';$d }
foreach ($encoder in 'h264_nvenc','hevc_nvenc','libx264') { Test-Case "FFmpeg $encoder encode/probe/decode" { Invoke-EncoderWorkload $encoder $work } }
Test-Case 'Audio generation and decoding' {
    $wav="$work/test-tone.wav"
    $null=Invoke-Tool 'audio-tone' $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-y','-f','lavfi','-i','sine=frequency=440:sample_rate=48000:duration=1','-c:a','pcm_s16le',$wav)
    $p=Invoke-Tool 'audio-probe' $env:HYPERFRAMES_FFPROBE_PATH @('-v','error','-show_streams','-of','json',$wav)
    $s=($p.stdout | ConvertFrom-Json).streams[0]
    Assert-True ($s.codec_name -eq 'pcm_s16le' -and $s.sample_rate -eq '48000') 'Audio properties incorrect'
    $null=Invoke-Tool 'audio-decode' $env:HYPERFRAMES_FFMPEG_PATH @('-v','error','-xerror','-i',$wav,'-f','null','-');$p.stdout | ConvertFrom-Json
}
Test-Case 'HyperFrames first workload' { Invoke-HyperFramesWorkload "$script:ReportRoot/hyperframes/test.mp4" }
if (-not $SkipDesktop) { . "$PSScriptRoot/lib/desktop.ps1";Invoke-DesktopWorkflows $work }
else { Add-Result 'Desktop workflows' 'pending' 'Explicitly skipped' }
exit (Save-Report 'verify')
