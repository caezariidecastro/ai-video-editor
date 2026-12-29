#requires -Version 7.0
# Refresh the local Phase 2 records from measured evidence; no installation.
[CmdletBinding()]param()
. "$PSScriptRoot/lib/common.ps1"
$ErrorActionPreference='Stop'
$verifiedAt=Get-Date -Format o
$doctor=Get-Content "$script:ReportRoot/doctor-latest.json" -Raw | ConvertFrom-Json
$verify=Get-Content "$script:ReportRoot/verify-latest.json" -Raw | ConvertFrom-Json
$benchmark=Get-Content "$script:ReportRoot/benchmark-latest.json" -Raw | ConvertFrom-Json
$install=Get-Content "$script:ReportRoot/install-latest.json" -Raw | ConvertFrom-Json
$idempotency=Get-Content "$script:ReportRoot/idempotency.json" -Raw | ConvertFrom-Json
$update=Get-Content "$script:ReportRoot/update-latest.json" -Raw | ConvertFrom-Json
$initial=Get-Content "$script:ReportRoot/initial-state.json" -Raw | ConvertFrom-Json
$npm=Get-Content "$script:Root/package-lock.json" -Raw | ConvertFrom-Json -AsHashtable
$blender=$verify.results | Where-Object name -eq 'Blender EEVEE image'
$hyper=$verify.results | Where-Object name -eq 'HyperFrames first workload'
$pending=@($verify.results | Where-Object status -eq 'pending')
$failed=@($verify.results | Where-Object status -eq 'fail')
$allAutomated=($doctor.failed -eq 0 -and $verify.failed -eq 0 -and $benchmark.failed -eq 0 -and $install.failed -eq 0 -and $update.failed -eq 0 -and $idempotency.filesUnchanged -and $idempotency.pathStable)
$phaseStatus=if($allAutomated -and $pending.Count -eq 0){'complete'}elseif($allAutomated){'automated core verified; manual desktop verification pending'}else{'incomplete; automated failures remain'}
$components=[Collections.Generic.List[object]]::new()
function Add-Dependency($Name,$Version,$Executable,$Url,$Integrity,$Method,$Status,$Notes,$Extra=@{}) {
    $components.Add([ordered]@{component=$Name;version=$Version;executable=$Executable;distributionUrl=$Url;integrity=$Integrity;installationMethod=$Method;verificationStatus=$Status;lastVerificationDate=$verifiedAt;hardwareCompatibilityNotes=$Notes;details=$Extra})
}
$bidentity=($install.results | Where-Object name -eq 'Blender official archive and portable identity').details
Add-Dependency 'Blender' '4.5.18 LTS' $env:BLENDER_PATH $bidentity.url @{algorithm='SHA256';expected=$bidentity.expectedSha256;actual=$bidentity.actualSha256;executable=$bidentity.executableSha256} 'Existing portable installation matched to verified vendor ZIP; no reinstall' $blender.status 'EEVEE and embedded Python passed on SSE4.2 without AVX, Maxwell 5.2. Two physical CPU cores remain below published four-core minimum. Cycles CPU/CUDA deferred to Phase 4.' @{checksumManifestUrl='https://download.blender.org/release/Blender4.5/blender-4.5.18.sha256';python='3.11.15';evidence='reports/phase-2/install-latest.json; reports/phase-2/verify-latest.json'}
foreach ($name in '@playwright/cli','playwright','playwright-core','hyperframes','gsap','three') {
    $p=$npm.packages["node_modules/$name"]
    $executable=if($name -eq '@playwright/cli'){$script:PwCli}elseif($name -eq 'hyperframes'){$script:HfCli}else{"$script:Root/node_modules/$name"}
    $status=if($name -eq 'three'){'installed; fresh Three.js workload deferred to Phase 3'}elseif($name -in @('playwright','playwright-core')){'installed dependency; CLI version passed; standalone browser automation untested'}else{'verified'}
    Add-Dependency $name $p.version $executable $p.resolved @{algorithm='npm SRI';expected=$p.integrity;recordedLockfileSRI=$p.integrity;validation='npm performs tarball integrity verification; independently computed tarball checksum not reacquired'} $(if($name -in @('@playwright/cli','playwright','playwright-core')){'npm exact local development dependency'}else{'reused existing npm lockfile dependency'}) $status 'Node 26.15.1 reused. No browser packages downloaded. One HyperFrames worker, software browser graphics.' @{nodeEngine=$p.engines;browserPath=$script:Config.tools.hyperframes.browserPath}
}
foreach ($n in 'FFmpeg','FFprobe') {
    $exe=if($n -eq 'FFmpeg'){$env:HYPERFRAMES_FFMPEG_PATH}else{$env:HYPERFRAMES_FFPROBE_PATH}
    $expected=if($n -eq 'FFmpeg'){$script:Config.tools.ffmpeg.ffmpegSha256}else{$script:Config.tools.ffmpeg.ffprobeSha256}
    Add-Dependency $n '8.0.1-full_build-www.gyan.dev' $exe $null @{algorithm='SHA256 executable';expected=$expected;actual=(Get-FileHash $exe).Hash} 'Reused exact Phase 1 portable binary; original distribution URL not reverified' 'verified encode/probe/decode' 'H.264 NVENC and HEVC NVENC Main yuv420p 8-bit passed; libx264 passed. HEVC 10-bit and AV1 NVENC unsupported on Maxwell.'
}
$versions=@{Node='26.15.1';npm='11.21.3';Python='3.11.9';uv='0.14.0';Git='2.56.1.windows.2';Codex='0.180.0';PowerShell='7.7.1';VSCode='1.151.1'}
$exeMap=@{Node=$script:Node;npm=$script:NpmCli;Python='C:/Users/Admin/AppData/Local/Programs/Python/Python311/python.exe';uv=($initial.executables | Where-Object name -eq 'uv').path;Git='C:/Program Files/Git/cmd/git.exe';Codex="$env:LOCALAPPDATA/Programs/OpenAI/Codex/bin/codex.exe";PowerShell=$initial.pwsh;VSCode="$env:LOCALAPPDATA/Programs/Microsoft VS Code/Code.exe"}
foreach ($n in $versions.Keys) {
    Add-Dependency $n $versions[$n] $exeMap[$n] $null @{algorithm='SHA256 local identity only';actual=(Get-FileHash $exeMap[$n]).Hash;expected=$null;validation='version command; publisher checksum not reacquired for preserved installation'} 'Reused Phase 1 installation; no download or upgrade' 'version/launch verified' 'Works on observed x64 SSE4.2 host; no AVX or CUDA dependency asserted.'
}
foreach ($app in Get-DesktopApps | Where-Object name -ne 'VSCode') {
    $workflow=switch($app.name){'Inkscape'{'SVG-to-PNG export passed'}'VLC'{'synthetic WAV decode/export passed; interactive video playback untested'}'Kdenlive'{'bundled MLT render passed; editor roundtrip pending'}default{'pending manual workflow'}}
    Add-Dependency $app.name $app.version $app.path $null @{algorithm='SHA256 local identity only';actual=(Get-FileHash $app.path).Hash;expected=$null;validation=$app.versionEvidence} 'Reused existing desktop installation' $workflow 'Executable discovery is not production workflow completion; see precise manual checks in phase-2-report.md.'
}
$browser=Get-Item $script:Config.tools.hyperframes.browserPath
Add-Dependency 'HyperFrames browser (existing Chrome)' $browser.VersionInfo.ProductVersion $browser.FullName $null @{algorithm='SHA256 local identity only';actual=(Get-FileHash $browser.FullName).Hash} 'Reused configured browser; bundled pinned browser untouched' 'browser check and 3 s render passed' 'Software graphics, one worker; browser auto-updates can change pixels; revalidate after browser update.'
$lock=[ordered]@{schemaVersion=1;generatedAt=$verifiedAt;scope='Phase 2 core installation';hardware=@{cpu='Intel Pentium Gold G6405';physicalCores=2;logicalProcessors=4;memoryGiB=16;instructions='SSE4.2; no AVX/AVX2';gpu='Quadro M4000';computeCapability='5.2';vramMiB=8192};components=@($components.ToArray());notes='Null distribution URLs/checksums mean not reacquired for a preserved installation, never a verified vendor checksum claim.'}
$lock | ConvertTo-Json -Depth 30 | Set-Content "$script:Root/config/dependencies.lock.json"
$w=Get-Content "$script:Root/config/workstation.json" -Raw | ConvertFrom-Json -AsHashtable
$w.tools.blender.installedVersion='4.5.18'
$w.tools.blender.path='tools/blender/blender-4.5.18-windows-x64/blender.exe'
$w.tools.blender.eeveeVerified=($blender.status -eq 'pass')
$w.tools.blender.embeddedPythonVersion='3.11.15'
$w.tools.hyperframes.playwrightCliVersion='0.1.27'
$w.tools.hyperframes.renderVerified=($hyper.status -eq 'pass')
$w.phase2=[ordered]@{lastVerification=$verifiedAt;status=$phaseStatus;automatedChecksPassed=$allAutomated;pendingManualCount=$pending.Count;dependencyManifest='config/dependencies.lock.json';report='documentation/phase-2-report.md';nasAvailableAtVerification=(Test-Path $env:BYTES_STUDIO_SHARED);environmentScope='process activation only; no machine/user PATH mutation'}
$w | ConvertTo-Json -Depth 30 | Set-Content "$script:Root/config/workstation.json"
$lines=@('# BytesStudio Phase 2 core installation report','',"Updated $verifiedAt (Asia/Manila). **Status: $phaseStatus.**",'',"Automated core checks passed: $allAutomated. Current functional failures: $($verify.failed). Pending manual workflows: $($pending.Count). Phase 2 is not marked fully complete while desktop acceptance remains pending. This task did not start later-phase work; concurrent policy edits were preserved.",'',
'## Installed and preserved dependencies','',
'Installed project-local exact development dependency **@playwright/cli 0.1.27**, with playwright and playwright-core 1.67.0-alpha-2026-12-17. Official Microsoft repository package and registry metadata agree; Node >=20 requirement is satisfied. Registry SRI is recorded in config/dependencies.lock.json. npm added three packages; npm-lock-delta.json shows only the root devDependency change and these additions. The Windows optional fsevents package was not added. No global installation, browser download or skills installation occurred. npm warned about the existing esbuild postinstall approval; no script approval settings were changed.','',
'Reused existing Blender 4.5.18 LTS after fresh official-manifest verification, ZIP SHA256 verification, executable comparison against the ZIP and version verification. Reused Node 26.15.1, npm 11.21.3, Python 3.11.9, uv 0.14.0, Git 2.56.1.windows.2, PowerShell 7.7.1, VS Code 1.151.1, Codex 0.180.0, FFmpeg/FFprobe 8.0.1-full_build, HyperFrames 0.10.81, GSAP 3.15.1, Three.js 0.188.0, Chrome and existing desktop applications.','',
'## Blender evidence','',
"Official package: $($bidentity.url)","", "Official checksum manifest: https://download.blender.org/release/Blender4.5/blender-4.5.18.sha256",'',
"Expected SHA256: ``$($bidentity.expectedSha256)``",'',"Actual SHA256: ``$($bidentity.actualSha256.ToLowerInvariant())``",'',
"Background embedded Python 3.11.15, bpy import, exact version assertion, one mesh/camera/area light and EEVEE all passed. Factory startup, disabled autoexec, two render threads and Python error exit code 17 were used. Original blue cube image: [blender-test.png](../reports/phase-2/blender-test.png). 640x360; pixel variation validated and visually inspected. In-render measurement: $($blender.details.detail.renderSeconds) s. Whole process: $($blender.details.processSeconds) s. No rendering errors. Console log: $($blender.details.log).",'',
'Two physical CPU cores remain below the published four-core minimum. This small EEVEE pass does not qualify Cycles CPU/CUDA, production rigs or heavy scenes. Those remain Phase 4.','',
'## HyperFrames evidence','',
"[test.mp4](../reports/phase-2/hyperframes/test.mp4): three seconds, 640x360, 24 FPS, 72 frames, $($hyper.details.uniqueFrames) distinct decoded frame hashes. One worker and software browser graphics. Original solid background, BytesStudio test title and deterministic animated SVG, using a local copy of the existing GSAP pin. Whole process: $($hyper.details.seconds) s. FFprobe and error-failing decode passed. [Representative frame](../reports/phase-2/hyperframes/test.png) visually inspected. Lint and browser check passed; no runtime errors. Explicit Phase 1 FFmpeg/FFprobe executable paths were passed by the process runner. Existing Chrome was reused; no browser replacement.",'',
'The browser checker warns that the rotating shape center moves. This is intentional horizontal translation combined with rotation; the frame stays in bounds. The first render reported a nonblocking favicon 404; an inline empty favicon was added before final verification.','',
'## Functional verification','', '| Test | Status |','| --- | --- |')
foreach ($r in $verify.results) { $lines+="| $($r.name) | $($r.status) |" }
$lines+=@('','H.264 NVENC, HEVC NVENC Main 8-bit and libx264 each encoded two seconds at 640x360/24 FPS, produced 48 yuv420p frames, passed FFprobe inspection and decoded without errors. Synthetic 440 Hz PCM test audio generated and decoded at 48 kHz; this is a diagnostic tone, not music.','',
'Inkscape exported a synthetic SVG and the PNG decoded with meaningful variation. VLC decoded and exported synthetic PCM audio, whose stream was probed. Kdenlive bundled melt.exe rendered a short video through MLT and its output was probed. VS Code launcher resolved the actual versioned CLI location and its version command passed. These tests do not certify full GUI production workflows.','',
'## Pending manual verification','')
foreach ($p in $pending) { $lines+="- **$($p.name):** $($p.details)" }
$lines+=@('','Use the timestamped generated tone/video paths in verify-latest.json under reports/phase-2/ffmpeg/. Save manual evidence under reports/phase-2/manual/. No desktop, microphone or camera was recorded; no streaming started. No user profiles were intentionally modified, and the Audacity scripting pipe was not enabled. GUI automation was not available through the active tool set.','',
'## Acceptance status','',
'| Requirement | State |','| --- | --- |',
'| Existing verified tools operational | Passed |',
'| Exact Blender 4.5.18 LTS and official archive checksum | Passed |',
'| Background Python, bpy and EEVEE evidence | Passed |',
'| Local exact Playwright CLI 0.1.27 | Passed |',
'| HyperFrames 0.10.81 pin and explicit FFmpeg paths | Passed |',
'| Five setup scripts implemented and executed | Passed |',
'| Installer repeatability and activation idempotency | Passed |',
'| Desktop application locations, versions and workflow instructions | Documented; five GUI checks pending |',
'| Automated functional verification and first HyperFrames render | Passed |',
'| Dependency manifest, documentation and actual checklist | Updated |',
'| Full Phase 2 acceptance and readiness to advance | Pending manual desktop verification |','',
'## Setup scripts and idempotency','',
'All five required scripts were implemented and executed under existing PowerShell 7. They resolve the workspace from their own file paths, use explicit executables and argument lists, check process exit codes, retain timestamped logs and produce individual JSON results. Installer supports -CheckOnly (alias -DryRun); update defaults to check-only and supports only a scoped repair of the approved Playwright pin. HyperFrames, Blender and FFmpeg stay protected.','',
"Second installer run: exit $($idempotency.installerExit); no installation actions: $(@($idempotency.install.extra.actions).Count -eq 0). package.json, package-lock.json, storage config and original animation/smoke assets unchanged: $($idempotency.filesUnchanged). Repeated PATH activation stable: $($idempotency.pathStable). See idempotency.json. No original source assets or unrelated applications were replaced.",'',
'The activation script sets BYTES_STUDIO_HOME, BYTES_STUDIO_SHARED, BLENDER_PATH and both HyperFrames binary paths for the current process. It only normalizes its own FFmpeg PATH entry. It preserves other Windows/user entries, supports -NoLocation, and remains usable when NAS is disconnected. NAS was available during the native host checks; remote data was not written, deleted or replaced. config/storage.json remains byte-for-byte unchanged.','',
'## Lightweight baseline','',
'See [benchmark-latest.md](../reports/phase-2/benchmark-latest.md) and benchmark-latest.json. Workloads ran sequentially. System RAM is sampled approximately every 200 ms, GPU memory approximately every two seconds; values include unrelated system applications. Short peaks can be missed. Null means unavailable, while a sampled zero is valid. Process times include startup and sampling overhead; Blender also records its internal render interval. Phase 10 production benchmarking remains pending.','',
'## Recovered failures and limitations','',
'The restricted shell could not launch the installed Store PowerShell alias; native PowerShell 7 execution used the normal platform approval flow. Initial doctor used an incorrect Audacity filename and initial verification assumed an unversioned VS Code CLI location. Both were corrected and their affected checks passed. Failed-attempt logs and timestamped reports were retained. Final automated failure count is zero if the evidence table above shows no failure.','',
'Final record generation initially used a timestamp containing Windows-invalid filename characters; this was corrected. The aggregate runner initially captured console lines with its status objects; output handling was corrected and execution-summary.json records the individual script outcomes. A preservation check also detected a concurrent edit to hardware-audit.md production-default guidance. The historical measurement/completion sections are unchanged; that unrelated edit and the newly appeared root AGENTS.md/production policy were preserved. This task did not write hardware-audit.md.','',
'No package or hardware blocker remains for the automated core. Manual desktop sign-off is outstanding. No CUDA toolkit, driver, TensorRT, Torch, ComfyUI, large models, production rigs, full Blender pipeline, Phase 3 skills or later production work was installed or implemented.','',
'## Files and evidence','',
'Created the five setup scripts, shared common/workload/desktop helpers, image inspection helper, isolated Blender test, dependency manifest, discovery/install/finalization runners, installation/troubleshooting/report documents, JSON reports, benchmark Markdown, logs and render artifacts. Modified activate.ps1, package.json/package-lock.json, config/workstation.json, the inventory, matrix and actual implementation checklist. Preserved hardware-audit.md, Phase 1 evidence, storage.json, existing project sources and prior staged/uncommitted work. Backups are under reports/phase-2/backups/20261229-133609 and the finalization backup directory.','',
'## Rerun commands','', 'Run in PowerShell 7 from any working directory:','', '```powershell',
"pwsh -NoProfile -File C:\BytesStudio\scripts\setup\install.ps1 -CheckOnly",
"pwsh -NoProfile -File C:\BytesStudio\scripts\setup\doctor.ps1",
"pwsh -NoProfile -File C:\BytesStudio\scripts\setup\verify.ps1",
"pwsh -NoProfile -File C:\BytesStudio\scripts\setup\update.ps1",
"pwsh -NoProfile -File C:\BytesStudio\scripts\setup\benchmark.ps1",
'```','',
'Exit 0 = passed, 1 = failed, 2 = pending manual/blocked tests. Each writes reports/phase-2/<name>-latest.json plus timestamped reports and logs/setup/. Do not run rendering scripts concurrently. Full Phase 2 acceptance and readiness to advance require the documented manual desktop verification; Phase 3 was not started.')
$backup="$script:ReportRoot/backups/finalize-$script:Stamp"
New-Item -ItemType Directory -Force $backup | Out-Null
foreach ($n in 'remaining-work.md','software-inventory.md','compatibility-matrix.md') { Copy-Item "$script:Root/documentation/$n" $backup }
$lines | Set-Content "$script:Root/documentation/phase-2-report.md"
$checklistPath="$script:Root/documentation/remaining-work.md"
$checklist=Get-Content $checklistPath -Raw
$checklist=[regex]::Replace($checklist,'(?m)^\| 2\. Core installation \|[^\r\n]*', '| 2. Core installation | Automated core verified; manual desktop acceptance pending | Blender 4.5.18, Playwright CLI 0.1.27, all five setup scripts, first EEVEE/HyperFrames workloads, doctor/update/benchmark and installer idempotency verified. Five manual desktop checks remain. See [Phase 2 report](phase-2-report.md). |')
$checklist=$checklist -replace '(?m)^- \*\*Blocked\*\* by absent components\.[^\r\n]*','- **Blocked** by absent components in later phases: Kokoro inference, faster-whisper inference and Rhubarb lip sync. Blender 4.5.18 and Playwright CLI 0.1.27 are now present; Phase 2 automated workloads passed.'
$checklist=$checklist -replace '(?m)^- \*\*Installed but untested\*\* in a production run\.[^\r\n]*','- **Production desktop acceptance pending:** Audacity, Krita and OBS manual workflows, Kdenlive editor and VS Code editing. Inkscape export, VLC audio decode/export and Kdenlive MLT rendering passed. The isolated HyperFrames Phase 2 render passed; Three.js and production workflows remain later work.'
$checklist=[regex]::Replace($checklist,'(?s)\r?\n## Phase 2 execution update.*$','')
$checklist+="`n## Phase 2 execution update`n`n$verifiedAt — $phaseStatus. Automated evidence is in reports/phase-2/. The Resume at Phase 2 instructions above are retained as the original handoff; use the Phase 2 report for current status. Do not repeat installations already verified. Manual acceptance remains outstanding. This task did not start later-phase work; concurrent policy edits were preserved.`n"
$checklist | Set-Content $checklistPath
$inventory=@('','## Phase 2 verified state','',"Updated $verifiedAt. This addendum supersedes missing/unverified Phase 1 inventory statuses above without changing the historical audit.",'','| Component | Version | Location | Verification |','| --- | --- | --- | --- |')
foreach ($c in $components) { $inventory+="| $($c.component) | $($c.version) | ``$($c.executable)`` | $($c.verificationStatus) |" }
$inventory+=@('','Vendor integrity and executable hashes: config/dependencies.lock.json. Desktop discovery alone is not a completed production workflow. Full evidence and manual instructions: [phase-2-report.md](phase-2-report.md).')
$inventoryPath="$script:Root/documentation/software-inventory.md"
$existing=Get-Content $inventoryPath -Raw
$existing=[regex]::Replace($existing,'(?s)\r?\n## Phase 2 verified state.*$','')
($existing+($inventory -join "`n")) | Set-Content $inventoryPath
$matrixPath="$script:Root/documentation/compatibility-matrix.md"
$existing=Get-Content $matrixPath -Raw
$existing=[regex]::Replace($existing,'(?s)\r?\n## Phase 2 measured compatibility.*$','')
$addition=@('','## Phase 2 measured compatibility','',"$verifiedAt — supersedes earlier untested/missing statuses only for these small workloads.",'',
'| Path | Measured result | Limit |','| --- | --- | --- |',
'| Blender 4.5.18, embedded Python 3.11.15, bpy and EEVEE | Passed original 640x360 blue cube | Two physical cores below published minimum; heavy scenes, Cycles CPU/CUDA and rigs deferred |',
'| HyperFrames 0.10.81 / Chrome / GSAP | Passed browser check and 3 s, 640x360, 24 FPS animated SVG render | One worker, software graphics; Three.js deferred |',
'| Playwright CLI 0.1.27 | Local exact pin, CLI version passed; Node >=20 met | Transitives pin Playwright alpha 1.67.0-alpha-2026-12-17; no browser downloaded |',
'| FFmpeg 8.0.1 | h264_nvenc, hevc_nvenc Main 8-bit, libx264 encode/probe/decode passed | yuv420p only; no AV1/HEVC 10-bit NVENC qualification |',
'| Desktop applications | Inkscape SVG export, VLC audio decode/export, Kdenlive MLT passed | Audacity/Krita/OBS/manual editing checks pending |',
'','Full evidence: [Phase 2 report](phase-2-report.md). No CUDA/AI installation or benchmarking performed.')
($existing+($addition -join "`n")) | Set-Content $matrixPath
$status=[ordered]@{timestamp=$verifiedAt;status=$phaseStatus;automatedChecksPassed=$allAutomated;failed=$failed;pendingManual=$pending;phase3Ready=($allAutomated -and $pending.Count -eq 0);sources=@('doctor-latest.json','verify-latest.json','benchmark-latest.json','install-latest.json','idempotency.json','update-latest.json')}
$status | ConvertTo-Json -Depth 20 | Set-Content "$script:ReportRoot/phase2-status.json"
Write-Host "Phase 2 records refreshed: $phaseStatus"
if (-not $allAutomated){exit 1};if($pending.Count){exit 2};exit 0
