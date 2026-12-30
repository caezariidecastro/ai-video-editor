function Invoke-DesktopWorkflows([string]$Directory) {
    $apps=@(Get-DesktopApps)
    $apps | ConvertTo-Json -Depth 5 | Set-Content "$script:ReportRoot/desktop-applications.json"
    Test-Case 'Inkscape SVG export' {
        $svg="$Directory/inkscape.svg";$png="$Directory/inkscape.png"
        '<svg xmlns="http://www.w3.org/2000/svg" width="640" height="360"><rect width="640" height="360" fill="#102030"/><circle cx="320" cy="180" r="90" fill="#249fff"/></svg>' | Set-Content $svg
        $app=$apps | Where-Object name -eq 'Inkscape'
        $null=Invoke-Tool 'inkscape-export' $app.path @($svg,'--export-type=png',"--export-filename=$png",'--export-width=640','--export-height=360')
        Test-Png $png
    }
    Test-Case 'VLC audio decode and export' {
        $app=$apps | Where-Object name -eq 'VLC';$output="$Directory/vlc-decoded.wav"
        $null=Invoke-Tool 'vlc-decode' $app.path @('--intf=dummy','--no-one-instance','--no-media-library','--no-video-title-show',"--config=$Directory/vlc-test.ini",'--play-and-exit',"$Directory/test-tone.wav","--sout=#transcode{acodec=s16l}:std{access=file,mux=wav,dst=$output}") -TimeoutSeconds 45
        Assert-True ((Get-Item $output).Length -gt 1000) 'VLC output missing or empty'
        $p=Invoke-Tool 'vlc-output-probe' $env:HYPERFRAMES_FFPROBE_PATH @('-v','error','-show_streams','-of','json',$output)
        $d=$p.stdout | ConvertFrom-Json;Assert-True ($d.streams[0].codec_type -eq 'audio') 'VLC output invalid';$d
    }
    Test-Case 'Kdenlive compatible MLT backend render' {
        $melt="$env:LOCALAPPDATA/Programs/Kdenlive/bin/melt.exe"
        $output="$Directory/mlt-render.mp4"
        $null=Invoke-Tool 'mlt-render' $melt @("$Directory/libx264.mp4",'in=0','out=23','-consumer',"avformat:$output",'vcodec=libx264','acodec=an','threads=2','real_time=-1') (Split-Path $melt) -TimeoutSeconds 60
        $p=Invoke-Tool 'mlt-probe' $env:HYPERFRAMES_FFPROBE_PATH @('-v','error','-show_streams','-show_format','-of','json',$output)
        $d=$p.stdout | ConvertFrom-Json;Assert-True ($d.streams[0].codec_type -eq 'video') 'MLT video stream missing';$d
    }
    Test-Case 'VS Code CLI workflow' {
        $codeRoot="$env:LOCALAPPDATA/Programs/Microsoft VS Code"
        $launcher=Get-Content "$codeRoot/bin/code.cmd" -Raw
        $match=[regex]::Match($launcher,'%~dp0\.\.\\([^"\r\n]+\\cli\.js)')
        Assert-True $match.Success 'Cannot resolve official Code CLI from its existing launcher'
        $cli=Join-Path $codeRoot $match.Groups[1].Value
        (Invoke-Tool 'vscode-version' $script:Node @($cli,'--version')).stdout.Trim()
        'CLI invocation passed; interactive editing remains manual'
    }
    foreach ($entry in @(
        @('Audacity import/export','Open generated test-tone.wav; export PCM 16-bit WAV into reports/phase-2/manual/. Reimport and confirm 1 s, 48 kHz mono. Scripting pipe is not enabled or changed.'),
        @('Krita image load/save','Open reports/phase-2/blender-test.png; Save As reports/phase-2/manual/krita-test.kra; export a copy as PNG; reopen and confirm 640x360. Do not overwrite source.'),
        @('OBS encoder discovery','In OBS review Settings > Output in Advanced mode > Recording encoder list; record H.264/HEVC NVENC availability and cancel without applying. Do not record or stream.'),
        @('Kdenlive editor roundtrip','Import generated clips into a new unsaved test project; preview and export a 1 s selection under reports/phase-2/manual/. MLT backend test does not verify GUI editing.'),
        @('VS Code editing','Open a new untitled document, type a line and close without saving; existing profiles and settings remain unchanged.')
    )) { Add-Result $entry[0] 'pending' $entry[1] }
}
