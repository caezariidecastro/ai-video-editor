#requires -Version 7.0
$ErrorActionPreference = 'Stop'
$script:Root = Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent
$script:Config = Get-Content "$script:Root/config/workstation.json" -Raw | ConvertFrom-Json
. "$script:Root/activate.ps1" -NoLocation -Quiet
$script:Node = 'C:/Program Files/nodejs/node.exe'
$script:NpmCli = 'C:/Program Files/nodejs/node_modules/npm/bin/npm-cli.js'
$script:HfCli = "$script:Root/node_modules/hyperframes/bin/hyperframes.mjs"
$script:PwCli = "$script:Root/node_modules/@playwright/cli/playwright-cli.js"
$script:ReportRoot = "$script:Root/reports/phase-2"
$script:Results = [Collections.Generic.List[object]]::new()
$script:Processes = [Collections.Generic.List[object]]::new()
$script:Stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$script:LogDir = "$script:Root/logs/setup/$script:Stamp-$([guid]::NewGuid().ToString('N').Substring(0,6))"
New-Item -ItemType Directory -Force $script:LogDir,$script:ReportRoot | Out-Null
if (-not ('StudioMemory' -as [type])) {
    Add-Type @'
using System;
using System.Runtime.InteropServices;
public class StudioMemory {
 [StructLayout(LayoutKind.Sequential)] public class Status { public uint length=(uint)Marshal.SizeOf<Status>(); public uint load; public ulong total,available,pageTotal,pageAvailable,virtualTotal,virtualAvailable,extended; }
 [DllImport("kernel32.dll")] public static extern bool GlobalMemoryStatusEx([In,Out] Status s);
 public static ulong Used() { var s=new Status(); return GlobalMemoryStatusEx(s) ? s.total-s.available : 0; }
}
'@
}
function Add-Result([string]$Name,[string]$Status,$Details) {
    $script:Results.Add([ordered]@{name=$Name;status=$Status;details=$Details})
    $summary=if ($Details -is [string]) { ($Details -split '\r?\n')[0] } else { '' }
    if ($summary.Length -gt 180) { $summary=$summary.Substring(0,180)+'...' }
    Write-Host "[$($Status.ToUpper())] $Name $summary"
}
function Test-Case([string]$Name,[scriptblock]$Action) {
    try { $d=& $Action; Add-Result $Name 'pass' $d } catch { Add-Result $Name 'fail' $_.Exception.Message }
}
function Invoke-Tool {
    param([string]$Name,[string]$Exe,[string[]]$Arguments=@(),[string]$WorkingDirectory=$script:Root,[int]$TimeoutSeconds=120,[switch]$AllowFailure)
    if (-not (Test-Path -LiteralPath $Exe -PathType Leaf)) { throw "Executable missing: $Exe" }
    $psi=[Diagnostics.ProcessStartInfo]::new()
    $psi.FileName=$Exe; $psi.WorkingDirectory=$WorkingDirectory
    $psi.UseShellExecute=$false; $psi.CreateNoWindow=$true
    $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true
    foreach ($a in $Arguments) { $psi.ArgumentList.Add($a) }
    $psi.Environment['HYPERFRAMES_FFMPEG_PATH']=$env:HYPERFRAMES_FFMPEG_PATH
    $psi.Environment['HYPERFRAMES_FFPROBE_PATH']=$env:HYPERFRAMES_FFPROBE_PATH
    $psi.Environment['HYPERFRAMES_BROWSER_PATH']=$script:Config.tools.hyperframes.browserPath
    $psi.Environment['HYPERFRAMES_NO_TELEMETRY']='1'
    $psi.Environment['HYPERFRAMES_NO_UPDATE_CHECK']='1'
    $psi.Environment['HYPERFRAMES_NO_AUTO_INSTALL']='1'
    $psi.Environment['PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD']='1'
    $psi.Environment['HYPERFRAMES_EXTRACT_CACHE_DIR']="$script:Root/cache/hyperframes"
    $p=[Diagnostics.Process]::new();$p.StartInfo=$psi
    $watch=[Diagnostics.Stopwatch]::StartNew(); [void]$p.Start()
    $stdout=$p.StandardOutput.ReadToEndAsync();$stderr=$p.StandardError.ReadToEndAsync()
    $peakRam=$null;$peakGpu=$null;$nextGpu=0.0;$samples=0;$gpuSamples=0;$timedOut=$false
    while (-not $p.HasExited) {
        $used=[StudioMemory]::Used()
        if ($used -gt 0) { $peakRam=[Math]::Max([double]$peakRam,$used);$samples++ }
        if ($watch.Elapsed.TotalSeconds -ge $nextGpu) {
            try {
                $smi=[Diagnostics.ProcessStartInfo]::new('C:/Windows/System32/nvidia-smi.exe')
                $smi.UseShellExecute=$false;$smi.CreateNoWindow=$true;$smi.RedirectStandardOutput=$true;$smi.RedirectStandardError=$true
                foreach ($v in '--query-gpu=memory.used','--format=csv,noheader,nounits') {$smi.ArgumentList.Add($v)}
                $g=[Diagnostics.Process]::Start($smi);$gt=$g.StandardOutput.ReadToEndAsync()
                if ($g.WaitForExit(1500) -and $g.ExitCode -eq 0) { $gv=[double]($gt.GetAwaiter().GetResult().Trim());$peakGpu=[Math]::Max([double]$peakGpu,$gv);$gpuSamples++ }
                elseif (-not $g.HasExited) { $g.Kill($true) }
                $g.Dispose()
            } catch { }
            $nextGpu=$watch.Elapsed.TotalSeconds+2
        }
        if ($watch.Elapsed.TotalSeconds -gt $TimeoutSeconds) { $p.Kill($true);$timedOut=$true;break }
        Start-Sleep -Milliseconds 200
    }
    $p.WaitForExit();$watch.Stop()
    $safe=$Name -replace '[^a-zA-Z0-9_-]','-'
    $log="$script:LogDir/$($script:Processes.Count)-$safe.log"
    $output=$stdout.GetAwaiter().GetResult();$errorText=$stderr.GetAwaiter().GetResult()
    "Executable: $Exe`nArguments: $($Arguments | ConvertTo-Json -Compress)`nExit: $($p.ExitCode)`nSeconds: $($watch.Elapsed.TotalSeconds)`nSTDOUT:`n$output`nSTDERR:`n$errorText" | Set-Content -LiteralPath $log
    $r=[pscustomobject]@{name=$Name;executable=$Exe;arguments=$Arguments;exitCode=$p.ExitCode;timedOut=$timedOut;seconds=[Math]::Round($watch.Elapsed.TotalSeconds,3);stdout=$output;stderr=$errorText;log=$log;peakSystemRamBytes=$peakRam;peakGpuMemoryMiB=$peakGpu;ramSamples=$samples;gpuSamples=$gpuSamples}
    $script:Processes.Add($r);$p.Dispose()
    if (($r.exitCode -ne 0 -or $timedOut) -and -not $AllowFailure) { throw "$Name failed (exit $($r.exitCode), timeout=$timedOut). See $log. $($errorText.Substring(0,[Math]::Min(800,$errorText.Length)))" }
    return $r
}
function Save-Report([string]$Name,$Extra=@{}) {
    $failed=@($script:Results | Where-Object status -eq 'fail').Count
    $pending=@($script:Results | Where-Object status -in @('pending','blocked')).Count
    $report=[ordered]@{schemaVersion=1;timestamp=Get-Date -Format o;root=$script:Root;failed=$failed;pending=$pending;results=@($script:Results.ToArray());processes=@($script:Processes.ToArray());extra=$Extra}
    $json=$report | ConvertTo-Json -Depth 40
    $json | Set-Content "$script:ReportRoot/$Name-$script:Stamp.json"
    $json | Set-Content "$script:ReportRoot/$Name-latest.json"
    $json | Set-Content "$script:LogDir/results.json"
    Write-Host "$Name complete: $failed failed, $pending pending. Report: $script:ReportRoot/$Name-latest.json"
    if ($failed -gt 0) { return 1 }; if ($pending -gt 0) { return 2 }; return 0
}
function Assert-True($Condition,[string]$Message) { if (-not $Condition) { throw $Message } }
function Get-DesktopApps {
    $paths=[ordered]@{
        Kdenlive="$env:LOCALAPPDATA/Programs/Kdenlive/bin/kdenlive.exe"
        Audacity='C:/Program Files/Audacity 4/bin/Audacity4.exe'
        Inkscape='C:/Program Files/Inkscape/bin/inkscape.exe'
        Krita='C:/Program Files/Krita (x64)/bin/krita.exe'
        OBS='C:/Program Files/obs-studio/bin/64bit/obs64.exe'
        VLC='C:/Program Files/VideoLAN/VLC/vlc.exe'
        VSCode="$env:LOCALAPPDATA/Programs/Microsoft VS Code/Code.exe"
    }
    foreach ($k in $paths.Keys) {
        $f=Get-Item -LiteralPath $paths[$k] -ErrorAction SilentlyContinue
        $version=if($f){$f.VersionInfo.ProductVersion}else{$null}
        $evidence='executable ProductVersion'
        if (-not $version -and $k -eq 'Kdenlive') {
            $version=(Get-ItemProperty 'HKCU:/Software/Microsoft/Windows/CurrentVersion/Uninstall/*' -ErrorAction SilentlyContinue | Where-Object DisplayName -eq 'Kdenlive' | Select-Object -First 1).DisplayVersion
            $evidence='installed application registry metadata'
        }
        [pscustomobject]@{name=$k;path=$paths[$k];exists=[bool]$f;version=$version;versionEvidence=$evidence}
    }
}
function Test-Png([string]$Path,[int]$Width=640,[int]$Height=360) {
    $r=Invoke-Tool 'image-inspection' $script:Node @("$script:Root/scripts/setup/lib/inspect-image.cjs",$Path,"$Width","$Height")
    return $r.stdout | ConvertFrom-Json
}
