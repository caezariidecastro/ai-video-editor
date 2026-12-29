#requires -Version 7.0
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('Environment','FfmpegVersion','FfprobeVersion','HyperFramesHelp','HyperFramesDoctor','HyperFramesValidate','HyperFramesRender','HyperFramesVerifyExisting','BlenderVersion','BlenderPython','BlenderFrame','RenderProcesses')][string]$Operation)
. "$PSScriptRoot/common.ps1"
$case=Join-Path $script:StudioRoot 'working/render-execution-diagnostics-20261229'
$logs=Join-Path $case 'logs'
New-Item -ItemType Directory -Force $logs | Out-Null
$log=Join-Path $logs "$Operation-$((Get-Date).ToString('yyyyMMdd-HHmmss-fff'))"
$result=$null
try {
    switch ($Operation) {
        RenderProcesses {
            $project=Join-Path $script:StudioRoot 'working/20261229-135734-A-it-man-ph-ep001-the-internet-is-down'
            $active=@(Get-ChildItem "$project/logs/render-manager" -Filter 'ep001*.command.json'|ForEach-Object{Get-Content $_.FullName -Raw|ConvertFrom-Json}|Where-Object status -eq 'running')
            $rows=@()
            foreach ($record in $active) {
                $parents=@([int]$record.pid)
                for ($depth=0;$depth -lt 8 -and $parents.Count;$depth++) {
                    $children=@()
                    foreach ($parentId in $parents) {
                        foreach ($child in Get-CimInstance Win32_Process -Filter "ParentProcessId = $parentId") {
                            $rows+=@{pid=$child.ProcessId;parent=$child.ParentProcessId;name=$child.Name;created=$child.CreationDate;commandLine=if($child.Name -eq 'ffmpeg.exe'){$child.CommandLine}else{'not collected'}}
                            $children+=[int]$child.ProcessId
                        }
                    }
                    $parents=$children
                }
            }
            $result=@{activeCommands=$active;descendants=$rows;time=(Get-Date -Format o)}
            Write-RenderJson "$log.processes.json" $result
        }
        Environment {
            $paths=[ordered]@{}
            foreach ($name in @('HYPERFRAMES_FFMPEG_PATH','HYPERFRAMES_FFPROBE_PATH','BLENDER_PATH','BYTES_STUDIO_HOME','BYTES_STUDIO_SHARED')) {
                $value=[Environment]::GetEnvironmentVariable($name,'Process')
                $paths[$name]=@{value=$value;exists=(Test-Path -LiteralPath $value)}
            }
            $result=[ordered]@{powershell=$PSVersionTable.PSVersion.ToString();paths=$paths;hyperframes=$script:HyperFramesPath;hyperframesExists=(Test-Path $script:HyperFramesPath);node=$script:NodePath;browser=$script:Workstation.tools.hyperframes.browserPath;browserExists=(Test-Path $script:Workstation.tools.hyperframes.browserPath);driveFreeBytes=([IO.DriveInfo]::new('C:\')).AvailableFreeSpace}
            Write-RenderJson "$log.environment.json" $result
        }
        FfmpegVersion { $result=Invoke-RenderNative $env:HYPERFRAMES_FFMPEG_PATH @('-version') $case $log }
        FfprobeVersion { $result=Invoke-RenderNative $env:HYPERFRAMES_FFPROBE_PATH @('-version') $case $log }
        HyperFramesHelp { $result=Invoke-RenderNative $script:NodePath @($script:HyperFramesPath,'render','--help') $case $log }
        HyperFramesDoctor {
            $result=Invoke-RenderNative $script:NodePath @($script:HyperFramesPath,'doctor','--json') $case $log
            $doctor=Get-Content "$log.stdout.log" -Raw | ConvertFrom-Json
            if (-not $doctor.renderReady) { throw 'Doctor process exited zero but renderReady was false' }
        }
        HyperFramesValidate {
            $result=Invoke-RenderNative $script:NodePath @($script:HyperFramesPath,'check',"$case/browser",'--json') $case $log -TimeoutSeconds 240
            $check=Get-Content "$log.stdout.log" -Raw | ConvertFrom-Json
            if (-not $check.ok -or $check.browserSkipped) { throw 'Check did not validate the browser project' }
        }
        HyperFramesRender { & "$PSScriptRoot/render-project.ps1" -ManifestPath "$case/hyperframes-job.json" -AuthorizationId 'diagnostic-hyperframes-20261229' -Execute }
        HyperFramesVerifyExisting { & "$PSScriptRoot/render-project.ps1" -ManifestPath "$case/hyperframes-job.json" -AuthorizationId 'diagnostic-hyperframes-20261229' -Execute -ValidateExisting }
        BlenderVersion { $result=Invoke-RenderNative $env:BLENDER_PATH @('--version') $case $log }
        BlenderPython { $result=Invoke-RenderNative $env:BLENDER_PATH @('--background','--factory-startup','--disable-autoexec','--threads','2','--python-exit-code','17','--python',"$case/blender/python-check.py") $case $log }
        BlenderFrame { & "$PSScriptRoot/render-project.ps1" -ManifestPath "$case/blender-job.json" -AuthorizationId 'diagnostic-blender-20261229' -Execute }
    }
    [pscustomobject]@{operation=$Operation;status='succeeded';result=$result;logBase=$log} | ConvertTo-Json -Depth 12
} catch {
    Write-RenderJson "$log.failure.json" @{operation=$Operation;error=$_.Exception.Message;timestamp=(Get-Date -Format o)}
    throw
}
