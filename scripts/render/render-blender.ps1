#requires -Version 7.0
[CmdletBinding()]param([Parameter(Mandatory)]$Job,[Parameter(Mandatory)][string]$LogBase)
if (-not (Get-Command Invoke-RenderNative -ErrorAction SilentlyContinue)) { throw 'Use render-project.ps1 with a reviewed manifest' }
$Job=Get-RenderJob $Job.manifestPath $Job.authorization.id
$arguments=@('--background','--factory-startup','--disable-autoexec','--threads','2','--python-exit-code','17')
if ([IO.Path]::GetExtension($Job.source) -eq '.blend') { $arguments+=$Job.source }
$arguments+=@('--python',"$PSScriptRoot/blender-driver.py",'--',$Job.manifestPath)
$result=Invoke-RenderNative -Executable $env:BLENDER_PATH -Arguments $arguments -Directory $Job.project -LogBase $LogBase -TimeoutSeconds 14400
if ($Job.manifest.operation -eq 'animation') {
    $m=$Job.manifest; $frames=[IO.Path]::ChangeExtension($Job.output,'.frames')
    $encoder=if ('encoder' -in $m.PSObject.Properties.Name) {$m.encoder} else {'h264_nvenc'}
    $encoded=Invoke-RenderNative $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-n','-framerate',[string]$m.frameRate,'-start_number',[string]$m.startFrame,'-i',"$frames/frame-%06d.png",'-frames:v',[string]($m.endFrame-$m.startFrame+1),'-c:v',$encoder,'-pix_fmt','yuv420p',$Job.output) $Job.project "$LogBase-encode" -TimeoutSeconds 14400
    [pscustomobject]@{render=$result;encoding=$encoded}
} else { $result }
