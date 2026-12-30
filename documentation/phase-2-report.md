# BytesStudio Phase 2 core installation report

Updated 2026-12-29T14:09:50.3349504+08:00 (Asia/Manila). **Status: automated core verified; manual desktop verification pending.**

Automated core checks passed: True. Current functional failures: 0. Pending manual workflows: 5. Phase 2 is not marked fully complete while desktop acceptance remains pending. This task did not start later-phase work; concurrent policy edits were preserved.

## Installed and preserved dependencies

Installed project-local exact development dependency **@playwright/cli 0.1.27**, with playwright and playwright-core 1.67.0-alpha-2026-12-17. Official Microsoft repository package and registry metadata agree; Node >=20 requirement is satisfied. Registry SRI is recorded in config/dependencies.lock.json. npm added three packages; npm-lock-delta.json shows only the root devDependency change and these additions. The Windows optional fsevents package was not added. No global installation, browser download or skills installation occurred. npm warned about the existing esbuild postinstall approval; no script approval settings were changed.

Reused existing Blender 4.5.18 LTS after fresh official-manifest verification, ZIP SHA256 verification, executable comparison against the ZIP and version verification. Reused Node 26.15.1, npm 11.21.3, Python 3.11.9, uv 0.14.0, Git 2.56.1.windows.2, PowerShell 7.7.1, VS Code 1.151.1, Codex 0.180.0, FFmpeg/FFprobe 8.0.1-full_build, HyperFrames 0.10.81, GSAP 3.15.1, Three.js 0.188.0, Chrome and existing desktop applications.

## Blender evidence

Official package: https://download.blender.org/release/Blender4.5/blender-4.5.18-windows-x64.zip

Official checksum manifest: https://download.blender.org/release/Blender4.5/blender-4.5.18.sha256

Expected SHA256: `a30713554b8fe83e92114d7792a75cbc5204333b6edd886852c82195572a6c34`

Actual SHA256: `a30713554b8fe83e92114d7792a75cbc5204333b6edd886852c82195572a6c34`

Background embedded Python 3.11.15, bpy import, exact version assertion, one mesh/camera/area light and EEVEE all passed. Factory startup, disabled autoexec, two render threads and Python error exit code 17 were used. Original blue cube image: [blender-test.png](../reports/phase-2/blender-test.png). 640x360; pixel variation validated and visually inspected. In-render measurement: 1.56845860020258 s. Whole process: 2.474 s. No rendering errors. Console log: C:\BytesStudio/logs/setup/20261229-135314-229-f05d1f/1-blender-eevee.log.

Two physical CPU cores remain below the published four-core minimum. This small EEVEE pass does not qualify Cycles CPU/CUDA, production rigs or heavy scenes. Those remain Phase 4.

## HyperFrames evidence

[test.mp4](../reports/phase-2/hyperframes/test.mp4): three seconds, 640x360, 24 FPS, 72 frames, 72 distinct decoded frame hashes. One worker and software browser graphics. Original solid background, BytesStudio test title and deterministic animated SVG, using a local copy of the existing GSAP pin. Whole process: 10.021 s. FFprobe and error-failing decode passed. [Representative frame](../reports/phase-2/hyperframes/test.png) visually inspected. Lint and browser check passed; no runtime errors. Explicit Phase 1 FFmpeg/FFprobe executable paths were passed by the process runner. Existing Chrome was reused; no browser replacement.

The browser checker warns that the rotating shape center moves. This is intentional horizontal translation combined with rotation; the frame stays in bounds. The first render reported a nonblocking favicon 404; an inline empty favicon was added before final verification.

## Functional verification

| Test | Status |
| --- | --- |
| Blender background embedded Python and bpy | pass |
| Blender EEVEE image | pass |
| Playwright CLI 0.1.27 | pass |
| HyperFrames doctor | pass |
| FFmpeg h264_nvenc encode/probe/decode | pass |
| FFmpeg hevc_nvenc encode/probe/decode | pass |
| FFmpeg libx264 encode/probe/decode | pass |
| Audio generation and decoding | pass |
| HyperFrames first workload | pass |
| Inkscape SVG export | pass |
| VLC audio decode and export | pass |
| Kdenlive compatible MLT backend render | pass |
| VS Code CLI workflow | pass |
| Audacity import/export | pending |
| Krita image load/save | pending |
| OBS encoder discovery | pending |
| Kdenlive editor roundtrip | pending |
| VS Code editing | pending |

H.264 NVENC, HEVC NVENC Main 8-bit and libx264 each encoded two seconds at 640x360/24 FPS, produced 48 yuv420p frames, passed FFprobe inspection and decoded without errors. Synthetic 440 Hz PCM test audio generated and decoded at 48 kHz; this is a diagnostic tone, not music.

Inkscape exported a synthetic SVG and the PNG decoded with meaningful variation. VLC decoded and exported synthetic PCM audio, whose stream was probed. Kdenlive bundled melt.exe rendered a short video through MLT and its output was probed. VS Code launcher resolved the actual versioned CLI location and its version command passed. These tests do not certify full GUI production workflows.

## Pending manual verification

- **Audacity import/export:** Open generated test-tone.wav; export PCM 16-bit WAV into reports/phase-2/manual/. Reimport and confirm 1 s, 48 kHz mono. Scripting pipe is not enabled or changed.
- **Krita image load/save:** Open reports/phase-2/blender-test.png; Save As reports/phase-2/manual/krita-test.kra; export a copy as PNG; reopen and confirm 640x360. Do not overwrite source.
- **OBS encoder discovery:** In OBS review Settings > Output in Advanced mode > Recording encoder list; record H.264/HEVC NVENC availability and cancel without applying. Do not record or stream.
- **Kdenlive editor roundtrip:** Import generated clips into a new unsaved test project; preview and export a 1 s selection under reports/phase-2/manual/. MLT backend test does not verify GUI editing.
- **VS Code editing:** Open a new untitled document, type a line and close without saving; existing profiles and settings remain unchanged.

Use the timestamped generated tone/video paths in verify-latest.json under reports/phase-2/ffmpeg/. Save manual evidence under reports/phase-2/manual/. No desktop, microphone or camera was recorded; no streaming started. No user profiles were intentionally modified, and the Audacity scripting pipe was not enabled. GUI automation was not available through the active tool set.

## Acceptance status

| Requirement | State |
| --- | --- |
| Existing verified tools operational | Passed |
| Exact Blender 4.5.18 LTS and official archive checksum | Passed |
| Background Python, bpy and EEVEE evidence | Passed |
| Local exact Playwright CLI 0.1.27 | Passed |
| HyperFrames 0.10.81 pin and explicit FFmpeg paths | Passed |
| Five setup scripts implemented and executed | Passed |
| Installer repeatability and activation idempotency | Passed |
| Desktop application locations, versions and workflow instructions | Documented; five GUI checks pending |
| Automated functional verification and first HyperFrames render | Passed |
| Dependency manifest, documentation and actual checklist | Updated |
| Full Phase 2 acceptance and readiness to advance | Pending manual desktop verification |

## Setup scripts and idempotency

All five required scripts were implemented and executed under existing PowerShell 7. They resolve the workspace from their own file paths, use explicit executables and argument lists, check process exit codes, retain timestamped logs and produce individual JSON results. Installer supports -CheckOnly (alias -DryRun); update defaults to check-only and supports only a scoped repair of the approved Playwright pin. HyperFrames, Blender and FFmpeg stay protected.

Second installer run: exit 0; no installation actions: True. package.json, package-lock.json, storage config and original animation/smoke assets unchanged: True. Repeated PATH activation stable: True. See idempotency.json. No original source assets or unrelated applications were replaced.

The activation script sets BYTES_STUDIO_HOME, BYTES_STUDIO_SHARED, BLENDER_PATH and both HyperFrames binary paths for the current process. It only normalizes its own FFmpeg PATH entry. It preserves other Windows/user entries, supports -NoLocation, and remains usable when NAS is disconnected. NAS was available during the native host checks; remote data was not written, deleted or replaced. config/storage.json remains byte-for-byte unchanged.

## Lightweight baseline

See [benchmark-latest.md](../reports/phase-2/benchmark-latest.md) and benchmark-latest.json. Workloads ran sequentially. System RAM is sampled approximately every 200 ms, GPU memory approximately every two seconds; values include unrelated system applications. Short peaks can be missed. Null means unavailable, while a sampled zero is valid. Process times include startup and sampling overhead; Blender also records its internal render interval. Phase 10 production benchmarking remains pending.

## Recovered failures and limitations

The restricted shell could not launch the installed Store PowerShell alias; native PowerShell 7 execution used the normal platform approval flow. Initial doctor used an incorrect Audacity filename and initial verification assumed an unversioned VS Code CLI location. Both were corrected and their affected checks passed. Failed-attempt logs and timestamped reports were retained. Final automated failure count is zero if the evidence table above shows no failure.

Final record generation initially used a timestamp containing Windows-invalid filename characters; this was corrected. The aggregate runner initially captured console lines with its status objects; output handling was corrected and execution-summary.json records the individual script outcomes. A preservation check also detected a concurrent edit to hardware-audit.md production-default guidance. The historical measurement/completion sections are unchanged; that unrelated edit and the newly appeared root AGENTS.md/production policy were preserved. This task did not write hardware-audit.md.

No package or hardware blocker remains for the automated core. Manual desktop sign-off is outstanding. No CUDA toolkit, driver, TensorRT, Torch, ComfyUI, large models, production rigs, full Blender pipeline, Phase 3 skills or later production work was installed or implemented.

## Files and evidence

Created the five setup scripts, shared common/workload/desktop helpers, image inspection helper, isolated Blender test, dependency manifest, discovery/install/finalization runners, installation/troubleshooting/report documents, JSON reports, benchmark Markdown, logs and render artifacts. Modified activate.ps1, package.json/package-lock.json, config/workstation.json, the inventory, matrix and actual implementation checklist. Preserved hardware-audit.md, Phase 1 evidence, storage.json, existing project sources and prior staged/uncommitted work. Backups are under reports/phase-2/backups/20261229-133609 and the finalization backup directory.

## Rerun commands

Run in PowerShell 7 from any working directory:

```powershell
pwsh -NoProfile -File C:\BytesStudio\scripts\setup\install.ps1 -CheckOnly
pwsh -NoProfile -File C:\BytesStudio\scripts\setup\doctor.ps1
pwsh -NoProfile -File C:\BytesStudio\scripts\setup\verify.ps1
pwsh -NoProfile -File C:\BytesStudio\scripts\setup\update.ps1
pwsh -NoProfile -File C:\BytesStudio\scripts\setup\benchmark.ps1
```

Exit 0 = passed, 1 = failed, 2 = pending manual/blocked tests. Each writes reports/phase-2/<name>-latest.json plus timestamped reports and logs/setup/. Do not run rendering scripts concurrently. Full Phase 2 acceptance and readiness to advance require the documented manual desktop verification; Phase 3 was not started.
