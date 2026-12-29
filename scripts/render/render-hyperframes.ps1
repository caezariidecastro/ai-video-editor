#requires -Version 7.0
[CmdletBinding()]param([Parameter(Mandatory)]$Job,[Parameter(Mandatory)][string]$LogBase)
if (-not (Get-Command Invoke-RenderNative -ErrorAction SilentlyContinue)) { throw 'Use render-project.ps1 with a reviewed manifest' }
$Job=Get-RenderJob $Job.manifestPath $Job.authorization.id
$m=$Job.manifest
$arguments=@($Job.hyperframesPath,'render',$Job.source,'--output',$Job.output,'--workers','1','--fps',[string]$m.frameRate,'--no-browser-gpu','--quality')
$arguments+=if ($m.preset -eq 'final') {'delivery'} else {'draft'}
if ('entryPath' -in $m.PSObject.Properties.Name) { $arguments+=@('--composition',$m.entryPath) }
$encoder=if ('encoder' -in $m.PSObject.Properties.Name) {$m.encoder} else {'h264_nvenc'}
if ($encoder -eq 'h264_nvenc') { $arguments+='--gpu' }
$disk=('captureMode' -in $m.PSObject.Properties.Name -and $m.captureMode -eq 'disk')
Invoke-RenderNative -Executable $Job.nodePath -Arguments $arguments -Directory $Job.project -LogBase $LogBase -TimeoutSeconds 14400 -DiskCapture:$disk
