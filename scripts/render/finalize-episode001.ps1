#requires -Version 7.0
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
$project=Join-Path $script:StudioRoot 'working/20261229-135734-A-it-man-ph-ep001-the-internet-is-down'
$recovery=Join-Path $project 'recovery'
$review=Get-Content "$recovery/visual-review.json" -Raw | ConvertFrom-Json
if (@($review.scenes | Where-Object inspected -eq $true).Count -ne 19) { throw 'Every scene needs recorded visual inspection' }
$preservation=Get-Content "$recovery/preservation.json" -Raw | ConvertFrom-Json
foreach ($file in $preservation) { if ((Get-FileHash -LiteralPath $file.path).Hash -ne $file.sha256) { throw "Original changed: $($file.path)" } }
$timeline=Get-Content "$project/timeline.json" -Raw | ConvertFrom-Json
$commandFiles=@(Get-ChildItem "$project/logs/render-manager" -Filter 'ep001-s*.command.json'|Where-Object{$_.Name -match '^ep001-s\d\d-(preview|final)(-disk)?-\d+-\d+-\d+\.command\.json$'}|Group-Object {($_.Name -replace '-disk-','-') -replace '-\d{8}-\d{6}-\d{3}\.command\.json$',''}|ForEach-Object{$_.Group|Sort-Object LastWriteTime|Select-Object -Last 1})
$renderCommands=@($commandFiles|ForEach-Object{Get-Content $_.FullName -Raw|ConvertFrom-Json}|Where-Object{$_.status -eq 'succeeded'})
if ($renderCommands.Count -ne 38) { throw "Expected 38 successful scene renders, found $($renderCommands.Count)" }
$previewCommands=@($renderCommands|Where-Object { $_.arguments -contains 'draft' })
$finalCommands=@($renderCommands|Where-Object { $_.arguments -contains 'delivery' })
$renderSeconds=($renderCommands|Measure-Object elapsedSeconds -Sum).Sum
$finalSeconds=($finalCommands|Measure-Object elapsedSeconds -Sum).Sum
$previewSeconds=($previewCommands|Measure-Object elapsedSeconds -Sum).Sum
$engineRenderSeconds=0.0
foreach ($commandFile in $commandFiles) {
    $stdoutPath=$commandFile.FullName.Replace('.command.json','.stdout.log')
    $stdout=Get-Content -LiteralPath $stdoutPath -Raw
    $timing=[regex]::Match($stdout,'rendered in (?:(?<minutes>[\d.]+)m )?(?<seconds>[\d.]+)s')
    if (-not $timing.Success) { throw "Missing renderer timing: $stdoutPath" }
    $engineRenderSeconds+=[double]$timing.Groups['seconds'].Value
    if ($timing.Groups['minutes'].Success) { $engineRenderSeconds+=60*[double]$timing.Groups['minutes'].Value }
}
$assembly=Get-Content "$project/logs/render-manager/ep001-assemble-final-v2.status.json" -Raw|ConvertFrom-Json
$preview=Get-Content "$project/logs/render-manager/ep001-assemble-preview-v2.status.json" -Raw|ConvertFrom-Json
foreach ($state in @($assembly,$preview)) {
    if ($state.status -ne 'verified' -or (Get-FileHash $state.output).Hash -ne $state.outputSha256) { throw 'Final assembly is not verified' }
}
$probe=Get-Content $assembly.validation.probe -Raw|ConvertFrom-Json
$video=@($probe.streams|Where-Object codec_type -eq 'video')[0]
$audio=@($probe.streams|Where-Object codec_type -eq 'audio')
$motion=Get-Content "$recovery/motion-results.json" -Raw|ConvertFrom-Json
$subtitles=Get-Content "$recovery/subtitle-boundaries-v2/results.json" -Raw|ConvertFrom-Json
$measured=[ordered]@{title='IT Man PH — Episode 001: The Internet Is Down';status='incomplete_animatic';duration=[double]$probe.format.duration;width=$video.width;height=$video.height;frameRate=$video.avg_frame_rate;frames=[int]$video.nb_read_frames;codec=$video.codec_name;pixelFormat=$video.pix_fmt;audioStreams=$audio.Count;engine='HyperFrames 0.10.81 / Chrome / SVG / GSAP';encoder='h264_nvenc; final FFmpeg command and log';renderSeconds=$renderSeconds;engineReportedRenderSeconds=$engineRenderSeconds;renderSecondsMeaning='Summed native CLI elapsed time, including account render-lock wait and source inspection; engineReportedRenderSeconds is the sum of HyperFrames render timers';previewRenderSeconds=$previewSeconds;finalSceneRenderSeconds=$finalSeconds;assemblySeconds=$assembly.render.elapsedSeconds;finalVideo=$assembly.output;preview=$preview.output;editableProject=$project;thumbnail="$project/exports/IT-Man-PH-EP001-Thumbnail-v2.png";contactSheet="$project/exports/IT-Man-PH-EP001-Contact-Sheet-v2.png";subtitlePath="$project/exports/IT-Man-PH-EP001.srt";originalFilesPreserved=$preservation.Count;renderedScenes=19;subtitleCues=18;subtitleBoundaryFindings=@($subtitles.findings).Count;nas='see recovery/nas-sync.json; planned transfer is separate';remaining=@('Required Jun/IT Man voice WAVs unavailable locally','Speech pronunciation, listening, alignment, final audio mix and measured lip sync incomplete');timestamp=(Get-Date -Format o)}
foreach ($path in @($measured.thumbnail,$measured.contactSheet,$measured.subtitlePath)) { if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing delivery artifact: $path" } }
Write-RenderJson "$recovery/measured-delivery.json" $measured
$status=Get-Content "$project/production-status.json" -Raw|ConvertFrom-Json
$status.status='incomplete_animatic';$status.currentStage='visual_delivery_verified_audio_blocked';$status.activeProcess=$null
$status.lastVerifiedStage='visual_timeline_qa';$status.updatedAt=Get-Date -Format o
$status.progress.shotsRendered=19;$status.progress.finalFramesVerified=2160
$status.blockers=@(@{stage='voice_recovery';message='Existing remote voice tracks are not saved locally; no supported downloader is exposed. Local paths requested from the user. Do not regenerate them.'})
foreach ($scene in $status.scenes) { $scene.state='visual_verified_audio_missing' }
$status | Add-Member -NotePropertyName recoveryDelivery -NotePropertyValue $measured -Force
Write-RenderJson "$project/production-status.json" $status
$manifest=Get-Content "$project/render-manifest.json" -Raw|ConvertFrom-Json
foreach ($scene in $manifest.scenes) {
    foreach ($preset in @('preview','final')) {
        $suffix=if($scene.id -eq 's19'){'-disk'}else{''}
        $state=Get-Content "$project/logs/render-manager/ep001-$($scene.id)-$preset$suffix.status.json" -Raw|ConvertFrom-Json
        $scene|Add-Member -NotePropertyName "recovery_$preset" -NotePropertyValue @{output=$state.output;outputSha256=$state.outputSha256;state='stream_and_visual_verified_audio_missing';manifestSha256=$state.manifestSha256;validation=$state.validation;jobManifest="$recovery/jobs/$($scene.id)-$preset$suffix.json"} -Force
    }
}
$manifest | Add-Member -NotePropertyName recoveredDelivery -NotePropertyValue $measured -Force
Write-RenderJson "$project/render-manifest.json" $manifest
$lines=@('# IT Man PH — Episode 001: The Internet Is Down','', '**Visual production rendered and verified; required audio remains incomplete. This is a subtitled animatic.**','', '| Property | Measured result |','| --- | --- |',"| Runtime | $($measured.duration) seconds / $($measured.frames) frames |", "| Final | $($measured.width) × $($measured.height), $($measured.frameRate) FPS, $($measured.codec), $($measured.pixelFormat) |",'| Preview | 960 × 540, 24 FPS, 90 seconds |',"| Engine | $($measured.engine) |",'| Final encoding | h264_nvenc assembly; corrected shot 19 uses verified libx264 after a streaming stall |',"| Scene execution time | $([Math]::Round($renderSeconds,3)) seconds total; previews $([Math]::Round($previewSeconds,3)) s, final shots $([Math]::Round($finalSeconds,3)) s |", "| Assembly time | $($measured.assemblySeconds) seconds for the 1080p MP4 |", '| Audio | 0 streams; required dialogue/mix/lip sync incomplete |','',"Final animatic: $($measured.finalVideo)",'',"Preview: $($measured.preview)",'',"Editable project: $project",'',"Thumbnail: $($measured.thumbnail)",'',"Contact sheet: $($measured.contactSheet)",'',"Subtitles: $($measured.subtitlePath)",'','All 19 existing shots were rendered sequentially, preview then final, with one worker. Every scene and assembled MP4 passed stream/frame-count checks and full decoding. See quality-assurance.md and recovery/measured-delivery.json. The first verified preview was reused on resume. All 14 inventoried original editorial/source/receipt files retained identical SHA-256 hashes. No new screenplay, replacement production or replacement voice generation was performed.','', 'The original execution rejection was traced to noninteractive Codex requiring human approval. Current approved execution succeeded. Derived browser versions preserve fixes for root composition structure, preview scaling and a small text contrast finding. Original animation modules remain intact.','', 'Both existing voice tracks were found remotely through Sound. This session has no supported downloader/nonterminal transfer helper. Their local WAVs were requested from the user; no listening, pronunciation, actual speech timing, dialogue mix or energy-based lip synchronization is claimed. Rendered mouths remain script driven.','', 'Rendering measurements are the summed native CLI elapsed times for the 38 successful scene processes and exclude review pauses. They include renderer startup/capture/encoding and are not GPU-only timing or a general throughput benchmark.','', 'NAS synchronization: consult recovery/nas-sync.json for the actual transfer receipt and checksum inventory; a missing receipt means synchronization remains pending. Configured destinations use a new recovery-20261229-v1 subdirectory under the existing project and export roots.','', 'PRODUCTION_STATUS: PARTIAL')
$lines+=@('',"HyperFrames' own render timers sum to $([Math]::Round($engineRenderSeconds,3)) seconds. Native CLI time above also includes waiting for another project's account-wide render lock and source-file inspection; that external job was preserved. No worker concurrency or lock override was used.", '', 'Existing local Jun/IT Man recordings in a different Episode 001 variant were also checked: they are full 90-second tracks and only 3 of 18 line texts match this original script. They were not substituted. Derived captions use a single-line speaker label and 38px text to fit the safe area; the original subtitle and editorial files are unchanged.')
$lines | Set-Content "$project/reports/production-report.md" -Encoding utf8NoBOM
$qa=@('# Quality assurance — recovered Episode 001','', 'Outcome: visual animatic verified; complete audio production remains blocked.','', 'All 38 scene MP4s and both 90-second assemblies passed dimensions/FPS/duration/frame-count/H.264/yuv420p validation and complete FFmpeg decoding. Final AAC is intentionally absent because required voice files are unavailable, not silently treated as complete.','', 'Representative start/middle/end frames from every scene were inspected in the contact sheet and relevant individual images. The recorded observations are in recovery/visual-review.json. Original rig/office/timeline content is preserved; derived preview scaling, root structure and small monitor-label contrast were corrected before production rendering.','', '| Scene | Inspected | Notes |','| --- | --- | --- |')
foreach ($scene in $review.scenes) { $qa+="| $($scene.id) | start / middle / end | $($scene.notes) |" }
$qa+=@('', 'Decoded pixel hashes establish changing frames in every scene; see recovery/motion-results.json. This is motion evidence, not a substitute for pose/prop inspection.','', "Subtitle QA: 18 original cues; $(@($subtitles.findings).Count) dark-pixel boundary findings in the automated heuristic. Boundary samples and expected 24-FPS frame windows are recorded in recovery/subtitle-boundaries-v2/. This checks caption presence, not OCR or speech alignment. Manual findings and limitations are recorded in visual-review.json.", '', 'Residual issues: remote voice WAVs not saved locally, no speech listening/pronunciation review, no actual-audio alignment/final mix/AAC, and no measured lip synchronization. The result must be called a subtitled animatic. NAS evidence is separate in recovery/nas-sync.json.','', "Measured native scene time: $([Math]::Round($renderSeconds,3)) s. Final assembly $($assembly.render.elapsedSeconds) s. Original-preservation verification: $($preservation.Count)/$($preservation.Count) files matched.")
$qa+=@('',"Engine-reported render time: $([Math]::Round($engineRenderSeconds,3)) seconds. Native CLI time includes account render-lock waiting and source inspection. Required audio absence remains explicitly unresolved.")
$qa+=@('', 'Continuity correction: closing shot 19 now retains ONLINE and the connected cable. Only that shot was changed; v1 scene clips and full exports remain preserved. Two streaming attempts (GPU and software encoder) failed with capture_streaming stalled for 300000ms; the reviewed disk capture fallback preserves those failed counters and logs.', '', 'The two line17 dark-pixel heuristic flags are manually resolved false positives: the close-up drawing enters the sampled region. Boundary images show no subtitle immediately before/after the cue. This is not a pronunciation or speech synchronization check.')
$qa | Set-Content "$project/reports/quality-assurance.md" -Encoding utf8NoBOM
Add-Content "$project/production.log" "$((Get-Date).ToString('o')) Recovered all 19 shots and verified 90-second 1080p24 subtitled animatic; required voice/audio/lip-sync work remains blocked. See recovery/measured-delivery.json and reports/quality-assurance.md."
$measured | ConvertTo-Json -Depth 10
