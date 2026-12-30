#requires -Version 7.0
[CmdletBinding()]param([Parameter(Mandatory)]$Job,[Parameter(Mandatory)][string]$LogBase)
if (-not (Get-Command Invoke-RenderNative -ErrorAction SilentlyContinue)) { throw 'Use render-project.ps1 with a reviewed manifest' }
$Job=Get-RenderJob $Job.manifestPath $Job.authorization.id
$m=$Job.manifest
$arguments=@('-hide_banner','-nostdin','-n','-protocol_whitelist','file,pipe')
if ($m.operation -eq 'assemble') {
    $list="$LogBase.concat.txt"
    @('ffconcat version 1.0')+@($m.segments | ForEach-Object { "file '$($_.Replace('\','/'))'" }) | Set-Content -LiteralPath $list -Encoding utf8NoBOM
    $arguments+=@('-f','concat','-safe','0','-i',$list)
} else { $arguments+=@('-i',$Job.source) }
if ('audioPath' -in $m.PSObject.Properties.Name -and $m.audioPath) { $arguments+=@('-i',$m.audioPath,'-map','0:v:0','-map','1:a:0') }
else { $arguments+=@('-map','0:v:0','-map','0:a?') }
$encoder=if ('encoder' -in $m.PSObject.Properties.Name) {$m.encoder} else {'h264_nvenc'}
$arguments+=@('-vf',"scale=$($m.width):$($m.height):flags=lanczos",'-r',[string]$m.frameRate,'-t',([double]$m.duration).ToString([Globalization.CultureInfo]::InvariantCulture),'-c:v',$encoder,'-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart',$Job.output)
# A failing encoder is recorded and stops. Re-authorize a corrected/versioned libx264 job explicitly.
Invoke-RenderNative -Executable $env:HYPERFRAMES_FFMPEG_PATH -Arguments $arguments -Directory $Job.project -LogBase $LogBase -TimeoutSeconds 14400
