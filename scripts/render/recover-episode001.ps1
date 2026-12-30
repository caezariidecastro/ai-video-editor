#requires -Version 7.0
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('Build','Check','PreviewFirst','RenderScenes','RepairClosing','Assemble','Validate','ContactSheet')][string]$Stage)
. "$PSScriptRoot/common.ps1"
$project=Join-Path $script:StudioRoot 'working/20261229-135734-A-it-man-ph-ep001-the-internet-is-down'
$recovery=Join-Path $project 'recovery'
$logDirectory=Join-Path $project 'logs/recovery'
New-Item -ItemType Directory -Force $recovery,$logDirectory | Out-Null
$log=Join-Path $logDirectory "$Stage-$((Get-Date).ToString('yyyyMMdd-HHmmss-fff'))"
switch ($Stage) {
    Build { Invoke-RenderNative $script:NodePath @("$project/sources/build-render-source.mjs") $project $log }
    Check {
        $result=Invoke-RenderNative $script:NodePath @($script:HyperFramesPath,'check',"$recovery/browser-v3/s01-preview",'--json') $project $log -TimeoutSeconds 240
        $check=Get-Content "$log.stdout.log" -Raw | ConvertFrom-Json
        if (-not $check.ok -or $check.browserSkipped) { throw "Composition check failed: $log" }; $result
    }
    PreviewFirst { & "$PSScriptRoot/render-project.ps1" -ManifestPath "$recovery/jobs/s01-preview.json" -AuthorizationId 'ep001-s01-preview' -Execute }
    RepairClosing {
        foreach ($preset in @('preview','final')) {
            $suffix=if(Test-Path "$recovery/jobs/s19-$preset-disk.json"){'-disk'}else{''}
            & "$PSScriptRoot/render-project.ps1" -ManifestPath "$recovery/jobs/s19-$preset$suffix.json" -AuthorizationId "ep001-s19-$preset$suffix" -Execute -WaitForLock
        }
    }
    RenderScenes {
        foreach ($scene in (Get-Content "$project/timeline.json" -Raw | ConvertFrom-Json).shots) {
            foreach ($preset in @('preview','final')) {
                & "$PSScriptRoot/render-project.ps1" -ManifestPath "$recovery/jobs/$($scene.id)-$preset.json" -AuthorizationId "ep001-$($scene.id)-$preset" -Execute
                $event=[ordered]@{time=(Get-Date -Format o);scene=$scene.id;preset=$preset;state='stream_verified';audio='missing';visualQA='pending'}
                $event | ConvertTo-Json -Compress | Add-Content "$recovery/scene-events.jsonl"
                $status=Get-Content "$project/production-status.json" -Raw | ConvertFrom-Json
                $status.currentStage='scene_rendering_recovery'
                $status.status='incomplete_animatic'
                $target=@($status.scenes | Where-Object id -eq $scene.id)[0]
                $target | Add-Member -NotePropertyName $preset -NotePropertyValue 'stream_verified' -Force
                $status | Add-Member -NotePropertyName updatedAt -NotePropertyValue (Get-Date -Format o) -Force
                Write-RenderJson "$project/production-status.json" $status
                $manifest=Get-Content "$project/render-manifest.json" -Raw | ConvertFrom-Json
                $record=@($manifest.scenes | Where-Object id -eq $scene.id)[0]
                $record | Add-Member -NotePropertyName "recovery_$preset" -NotePropertyValue @{output="$project/renders/recovery-v1/$preset/$($scene.id).mp4";state='stream_verified';time=(Get-Date -Format o);jobManifest="$recovery/jobs/$($scene.id)-$preset.json"} -Force
                Write-RenderJson "$project/render-manifest.json" $manifest
            }
        }
    }
    Assemble {
        foreach ($preset in @('preview','final')) {
            $suffix=if(Test-Path "$recovery/jobs/assemble-$preset-v2.json"){'-v2'}else{''}
            & "$PSScriptRoot/render-project.ps1" -ManifestPath "$recovery/jobs/assemble-$preset$suffix.json" -AuthorizationId "ep001-assemble-$preset$suffix" -Execute -WaitForLock
        }
    }
    Validate {
        foreach ($preset in @('preview','final')) {
            & "$PSScriptRoot/validate-output.ps1" -ManifestPath "$recovery/jobs/assemble-$preset.json" -AuthorizationId "ep001-assemble-$preset"
        }
    }
    ContactSheet {
        $inputVideo="$project/exports/IT-Man-PH-EP001-Animatic-1080p-v2.mp4"
        $stills=Join-Path $recovery 'stills-v2'
        New-Item -ItemType Directory -Force $stills | Out-Null
        foreach ($scene in (Get-Content "$project/timeline.json" -Raw | ConvertFrom-Json).shots) {
            foreach ($point in @(@{label='start';time=0.15},@{label='middle';time=$scene.duration/2},@{label='end';time=$scene.duration-0.15})) {
                $time=([double]$scene.start+$point.time).ToString([Globalization.CultureInfo]::InvariantCulture)
                $null=Invoke-RenderNative $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-v','error','-n','-ss',$time,'-i',$inputVideo,'-vf','scale=480:270','-frames:v','1',"$stills/$($scene.id)-$($point.label).png") $project "$log-$($scene.id)-$($point.label)"
            }
        }
        $list=Join-Path $stills 'contact-sheet.ffconcat'
        $rows=@('ffconcat version 1.0')
        foreach ($scene in (Get-Content "$project/timeline.json" -Raw | ConvertFrom-Json).shots) {
            foreach ($point in @('start','middle','end')) { $rows+="file '$($scene.id)-$point.png'" }
        }
        $rows | Set-Content -LiteralPath $list -Encoding utf8NoBOM
        $null=Invoke-RenderNative $env:HYPERFRAMES_FFMPEG_PATH @('-hide_banner','-nostdin','-v','error','-n','-f','concat','-safe','0','-i',$list,'-vf','tile=3x19','-frames:v','1',"$project/exports/IT-Man-PH-EP001-Contact-Sheet-v2.png") $project "$log-sheet"
    }
}
