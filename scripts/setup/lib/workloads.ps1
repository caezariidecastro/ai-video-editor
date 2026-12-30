function Invoke-EncoderWorkload([string]$Encoder,[string]$Directory) {
    New-Item -ItemType Directory -Force $Directory | Out-Null
    $output="$Directory/$Encoder.mp4"
    $a=@('-hide_banner','-nostdin','-y','-f','lavfi','-i','testsrc2=size=640x360:rate=24','-t','2','-an','-c:v',$Encoder,'-pix_fmt','yuv420p','-threads','2')
    if ($Encoder -eq 'hevc_nvenc') { $a+=@('-profile:v','main') }
    if ($Encoder -eq 'libx264') { $a+=@('-preset','ultrafast') }
    $r=Invoke-Tool "encode-$Encoder" $env:HYPERFRAMES_FFMPEG_PATH ($a+@($output))
    $p=Invoke-Tool "probe-$Encoder" $env:HYPERFRAMES_FFPROBE_PATH @('-v','error','-count_frames','-show_streams','-show_format','-of','json',$output)
    $probe=$p.stdout | ConvertFrom-Json;$stream=$probe.streams[0]
    Assert-True ($stream.width -eq 640 -and $stream.height -eq 360 -and $stream.pix_fmt -eq 'yuv420p' -and [int]$stream.nb_read_frames -eq 48) "Unexpected $Encoder stream"
    $expected=if($Encoder -eq 'hevc_nvenc'){'hevc'}else{'h264'}
    Assert-True ($stream.codec_name -eq $expected) 'Codec mismatch'
    $null=Invoke-Tool "decode-$Encoder" $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-v','error','-xerror','-i',$output,'-f','null','-')
    $p.stdout | Set-Content "$Directory/$Encoder-probe.json"
    [ordered]@{file=$output;seconds=$r.seconds;codec=$stream.codec_name;pixelFormat=$stream.pix_fmt;frames=$stream.nb_read_frames;peakSystemRamBytes=$r.peakSystemRamBytes;peakGpuMemoryMiB=$r.peakGpuMemoryMiB;log=$r.log}
}
function Invoke-BlenderWorkload([string]$Output) {
    $r=Invoke-Tool 'blender-eevee' $env:BLENDER_PATH @('--background','--factory-startup','--disable-autoexec','--threads','2','--python-exit-code','17','--python',"$script:Root/scripts/setup/blender-phase2.py",'--',$Output) -TimeoutSeconds 240
    $image=Test-Png $Output
    $detail=Get-Content ([IO.Path]::ChangeExtension($Output,'.json')) -Raw | ConvertFrom-Json
    [ordered]@{processSeconds=$r.seconds;detail=$detail;image=$image;log=$r.log;peakSystemRamBytes=$r.peakSystemRamBytes;peakGpuMemoryMiB=$r.peakGpuMemoryMiB}
}
function Invoke-HyperFramesWorkload([string]$Output) {
    $dir="$script:ReportRoot/hyperframes"
    $gsap="$dir/gsap.min.js"
    if (-not (Test-Path $gsap)) { Copy-Item "$script:Root/node_modules/gsap/dist/gsap.min.js" $gsap }
    Assert-True ((Get-FileHash $gsap).Hash -eq (Get-FileHash "$script:Root/node_modules/gsap/dist/gsap.min.js").Hash) 'Test GSAP source differs from installed pin'
    $null=Invoke-Tool 'hyperframes-lint' $script:Node @($script:HfCli,'lint',$dir,'--json')
    $check=Invoke-Tool 'hyperframes-check' $script:Node @($script:HfCli,'check',$dir,'--json') -TimeoutSeconds 180
    $check.stdout | Set-Content "$dir/check-latest.json"
    $checkData=$check.stdout | ConvertFrom-Json
    Assert-True ($checkData.ok -eq $true -and -not $checkData.browserSkipped) 'HyperFrames browser check did not pass'
    $r=Invoke-Tool 'hyperframes-render' $script:Node @($script:HfCli,'render',$dir,'--output',$Output,'--workers','1','--quality','draft','--fps','24','--no-browser-gpu') -TimeoutSeconds 300
    $p=Invoke-Tool 'hyperframes-probe' $env:HYPERFRAMES_FFPROBE_PATH @('-v','error','-count_frames','-show_streams','-show_format','-of','json',$Output)
    $p.stdout | Set-Content ([IO.Path]::ChangeExtension($Output,'.probe.json'))
    $probe=$p.stdout | ConvertFrom-Json;$s=$probe.streams | Where-Object codec_type -eq 'video'
    Assert-True ($s.width -eq 640 -and $s.height -eq 360 -and [int]$s.nb_read_frames -eq 72 -and [Math]::Abs([double]$probe.format.duration-3) -lt 0.1) 'HyperFrames stream dimensions/duration/frames incorrect'
    $null=Invoke-Tool 'hyperframes-decode' $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-v','error','-xerror','-i',$Output,'-f','null','-')
    $hashes=Invoke-Tool 'hyperframes-motion' $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-v','error','-i',$Output,'-map','0:v:0','-f','framemd5','-')
    $hashes.stdout | Set-Content ([IO.Path]::ChangeExtension($Output,'.framemd5'))
    $values=@($hashes.stdout -split "`n" | Where-Object {$_ -match '^0,'} | ForEach-Object {($_ -split ',')[-1].Trim()} | Sort-Object -Unique)
    Assert-True ($values.Count -gt 10) 'Video does not contain enough changing frames'
    $frame=[IO.Path]::ChangeExtension($Output,'.png')
    $null=Invoke-Tool 'hyperframes-frame' $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-v','error','-y','-ss','1.5','-i',$Output,'-frames:v','1',$frame)
    $image=Test-Png $frame
    [ordered]@{file=$Output;seconds=$r.seconds;uniqueFrames=$values.Count;image=$image;probe=$probe;peakSystemRamBytes=$r.peakSystemRamBytes;peakGpuMemoryMiB=$r.peakGpuMemoryMiB;log=$r.log}
}
