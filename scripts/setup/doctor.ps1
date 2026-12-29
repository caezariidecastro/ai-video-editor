#requires -Version 7.0
[CmdletBinding()]param()
. "$PSScriptRoot/lib/common.ps1"
Test-Case 'Operating system' { Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,OSArchitecture,TotalVisibleMemorySize,FreePhysicalMemory }
Test-Case 'PowerShell 7' { Assert-True ($PSVersionTable.PSVersion.Major -ge 7) 'PowerShell 7 required';$PSVersionTable.PSVersion.ToString() }
Test-Case 'CPU' { Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors }
Test-Case 'RAM' { Get-CimInstance Win32_PhysicalMemory | Select-Object Capacity,Speed }
Test-Case 'GPU and NVIDIA driver' { (Invoke-Tool 'nvidia-smi' 'C:/Windows/System32/nvidia-smi.exe' @('--query-gpu=name,driver_version,memory.total,memory.used,compute_cap','--format=csv')).stdout.Trim() }
Test-Case 'Local disk reserve' { $d=[IO.DriveInfo]::new([IO.Path]::GetPathRoot($script:Root));Assert-True ($d.AvailableFreeSpace -gt 20GB) 'Below 20 GiB reserve';@{freeBytes=$d.AvailableFreeSpace;totalBytes=$d.TotalSize} }
if (Test-Path $env:BYTES_STUDIO_SHARED) { Add-Result 'NAS connectivity' 'pass' 'Configured path available; no remote writes' } else { Add-Result 'NAS connectivity' 'optional' 'Disconnected; local verification enabled' }
$versions=@{
    Node=@($script:Node,@('--version'));npm=@($script:Node,@($script:NpmCli,'--version'))
    Python=@('C:/Windows/py.exe',@('-3.11','-I','-c','import sys; print(sys.version); print(sys.executable)'))
    uv=@((Get-Command uv -ErrorAction SilentlyContinue).Source,@('--version'))
    Git=@('C:/Program Files/Git/cmd/git.exe',@('--version'))
    Codex=@("$env:LOCALAPPDATA/Programs/OpenAI/Codex/bin/codex.exe",@('--version'))
    FFmpeg=@($env:HYPERFRAMES_FFMPEG_PATH,@('-version'));FFprobe=@($env:HYPERFRAMES_FFPROBE_PATH,@('-version'))
    Blender=@($env:BLENDER_PATH,@('--version'));HyperFrames=@($script:Node,@($script:HfCli,'--version'));Playwright=@($script:Node,@($script:PwCli,'--version'))
}
foreach ($name in $versions.Keys) { Test-Case $name { $v=$versions[$name];(Invoke-Tool $name $v[0] $v[1]).stdout.Trim() } }
Test-Case 'NVENC encoder availability (listing only)' {
    $r=Invoke-Tool 'encoders' $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-encoders')
    foreach ($e in 'h264_nvenc','hevc_nvenc','libx264') { Assert-True ($r.stdout -match $e) "Encoder missing: $e" };'h264_nvenc, hevc_nvenc, libx264 exposed; verify.ps1 tests runtime'
}
Test-Case 'HyperFrames doctor' { $r=Invoke-Tool 'hyperframes-doctor' $script:Node @($script:HfCli,'doctor','--json');$d=$r.stdout | ConvertFrom-Json;Assert-True ($d.renderReady -eq $true) 'HyperFrames not render ready';$d }
foreach ($app in Get-DesktopApps) { if ($app.exists) { Add-Result "Desktop discovery: $($app.name)" 'pass' $app } else { Add-Result "Desktop discovery: $($app.name)" 'fail' $app } }
Test-Case 'Browser executables' { foreach ($b in $script:Config.tools.hyperframes.browserPath,'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe') { $f=Get-Item $b;[ordered]@{path=$f.FullName;version=$f.VersionInfo.ProductVersion} } }
Test-Case 'Required environment' { foreach ($n in 'BYTES_STUDIO_HOME','BYTES_STUDIO_SHARED','BLENDER_PATH','HYPERFRAMES_FFMPEG_PATH','HYPERFRAMES_FFPROBE_PATH') { $v=[Environment]::GetEnvironmentVariable($n);Assert-True ([bool]$v) "$n missing";[ordered]@{name=$n;value=$v} } }
exit (Save-Report 'doctor')
