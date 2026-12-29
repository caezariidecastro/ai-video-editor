#requires -Version 7.0
[CmdletBinding()]param()
. "$PSScriptRoot/lib/common.ps1"
. "$PSScriptRoot/lib/workloads.ps1"
$work="$script:ReportRoot/benchmark/$script:Stamp"
New-Item -ItemType Directory -Force $work | Out-Null
Test-Case 'Blender startup' {
    $r=Invoke-Tool 'blender-startup' $env:BLENDER_PATH @('--background','--factory-startup','--disable-autoexec','--python-exit-code','17','--python-expr','import bpy; print("STARTUP_OK")')
    Assert-True ($r.stdout -match 'STARTUP_OK') 'Startup failed';@{seconds=$r.seconds}
}
Test-Case 'Blender EEVEE single frame' { Invoke-BlenderWorkload "$work/blender.png" }
foreach ($encoder in 'h264_nvenc','hevc_nvenc','libx264') { Test-Case "FFmpeg $encoder baseline" { Invoke-EncoderWorkload $encoder $work } }
Test-Case 'HyperFrames minimal render' { Invoke-HyperFramesWorkload "$work/hyperframes.mp4" }
$ram=@($script:Processes | Where-Object {$null -ne $_.peakSystemRamBytes} | ForEach-Object peakSystemRamBytes)
$gpu=@($script:Processes | Where-Object {$null -ne $_.peakGpuMemoryMiB} | ForEach-Object peakGpuMemoryMiB)
$extra=@{peakObservedSystemRamBytes=if($ram.Count){($ram | Measure-Object -Maximum).Maximum}else{$null};peakObservedGpuMemoryMiB=if($gpu.Count){($gpu | Measure-Object -Maximum).Maximum}else{$null};sampling='System RAM ~200ms, GPU ~2s; whole-system observations include other applications. Short peaks can be missed. Null means unavailable, zero is a valid sampled value.'}
$lines=@('# Phase 2 lightweight baseline',"",'Sequential 640x360 workloads. Process times include startup, logging and sampling overhead. This is not a production throughput forecast.',"",'| Test | Status | Seconds |','| --- | --- | --- |')
foreach ($r in $script:Results) { $seconds=if($r.details.seconds){$r.details.seconds}elseif($r.details.processSeconds){$r.details.processSeconds}else{'unavailable'};$lines+="| $($r.name) | $($r.status) | $seconds |" }
$lines+=@('',($extra | ConvertTo-Json),'','Comprehensive production benchmarks remain Phase 10.')
$lines | Set-Content "$work/benchmark.md"
$lines | Set-Content "$script:ReportRoot/benchmark-latest.md"
exit (Save-Report 'benchmark' $extra)
