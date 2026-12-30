# Rendering execution investigation — 2026-12-29

Scope: existing BytesStudio workstation and IT Man PH Episode 001. Original productions, editorial documents, installed dependencies, pinned FFmpeg, Blender, HyperFrames, workstation presets, security controls and approved exports are preserved. Recovery compiles existing animation modules; it does not generate another screenplay or substitute production.

## Proven historical failure

All three production logs begin with the same decisive warning:

> This thread is configured to ask a human for approval. `codex exec` runs non-interactively and immediately rejects approval requests it receives.

Source: `logs/production/20261229-135505-mode-A.log:2`, also the Mode B and C logs. These are local runtime diagnostics, not an inferred renderer error. The later app-server message is `client approval request failed`; the tool router then returns `CreateProcess { message: "Rejected(\"approval request failed\")" }`.

The exact HyperFrames payloads recorded in Mode A are:

```powershell
node 'C:\Users\Admin\.agents\skills\hyperframes\scripts\plugin-cli.mjs' --cli-version latest --version
node 'C:\Users\Admin\.agents\skills\hyperframes\scripts\plugin-cli.mjs' --cli-version 0.10.81 --version
```

They were submitted through `C:\Users\Admin\AppData\Local\Microsoft\WindowsApps\Microsoft.PowerShell_8wekyb3d8bbwe\pwsh.exe -Command ...`. Raw evidence: Mode A lines 8111–8113 and 8403–8406. The latter was the explicit escalation attempt. Neither started a renderer or returned a native HyperFrames exit code. The transcript's enclosing `exited 1` is not a HyperFrames exit code.

Mode B records the same failure for this direct Blender payload, both normal and escalated:

```powershell
& 'C:\BytesStudio\tools\blender\blender-4.5.18-windows-x64\blender.exe' --background --factory-startup --disable-autoexec --python 'C:\BytesStudio\scripts\setup\blender-phase2.py' -- 'C:\BytesStudio\working\20261229-140100-B-the-last-delivery-ep001\renders\representative\compatibility.png'
```

Raw evidence: `logs/production/20261229-135710-mode-B.log:7987` and `:7992`, with adjacent rejection messages. This target is the historical attempted path; it is not the Episode 001 recovery output. Source generation or a shell transcript marker does not prove Blender ran.

The inspected old `render-auto.ps1` piped stdin into `codex exec`, piped output through `Tee-Object`, and selected `--approve-for-me`. The historical runtime explicitly reports a human reviewer; why that flag did not change those threads is not established by these files. It must not be described as an AI reviewer denying the scene. The confirmed incompatible combination is a noninteractive run encountering a required human approval.

Current official context: [Codex noninteractive mode](https://learn.chatgpt.com/docs/non-interactive-mode), [agent approvals and security](https://learn.chatgpt.com/docs/agent-approvals-security?surface=cli). Installed `codex --help` was also inspected. No bypass or reviewer migration was applied.

## Error classification

| Category | Observed evidence / conclusion |
| --- | --- |
| Codex approval rejection | Confirmed historical tool-level rejection before process creation, including explicit escalation. No renderer exit code. |
| Reviewer/client failure | `client approval request failed` is confirmed. The initial human/noninteractive warning explains that route's rejection. No separate automatic-review verdict or AI reviewer outage is established. |
| Windows sandbox initialization | No explicit sandbox-initialization failure was found or reproduced. Do not relabel a generic CreateProcess rejection as sandbox initialization. |
| Windows executable-access failure | Current sandbox launch of WindowsApps `pwsh.exe` failed with `The file cannot be accessed by the system`, `NativeCommandFailed`. A separately approved invocation succeeded. The alias is an installed zero-length Windows App Execution Alias, not evidence of a missing PowerShell installation. |
| Filesystem/management permission | Current sandbox CIM process inspection returned `Access denied`, HRESULT `0x80041003`. Credential-file metadata inspection also returned access denied; its subsequent false Test-Path value is not evidence the file is absent. Approved NAS planning later confirmed the credential file exists; no values were needed or loaded. Local render folders were writable. The manager initially opened active stdout/stderr logs exclusively, causing file-in-use read errors; read sharing is corrected for subsequent jobs. These are distinct from an approval denial or renderer error. |
| Missing environment | Not reproduced after existing activation. The five required values exist and resolve correctly. Windows PowerShell 5.1 is the default tool shell; activation requires PowerShell 7. Tests explicitly used 7.7.1. |
| Incorrect executable paths | Not reproduced. FFmpeg/FFprobe, Node, HyperFrames, Blender and configured Chrome exist; version/doctor/render checks passed. |
| Browser launch/dependencies | Local HyperFrames check ran Chrome and returned browserSkipped=false; smoke render passed. No reinstall/download is justified by these results. Optional Docker not running is not a local-browser blocker. |
| PowerShell syntax | No parser errors in the render scripts. An initial manager scope error (`$script:HyperFramesPath` unset in a child script) was fixed by passing validated tool paths with the job. That attempt launched no native renderer. One read-only diagnostic used a direct foreach-to-pipeline form and returned ParserError/EmptyPipeElement; it was corrected by assigning the foreach results before piping. A separate rg wildcard-path error was also a diagnostic command error, not a renderer error. |
| HyperFrames rendering | Current smoke render succeeded. First post-check incorrectly fingerprinted mutable `.hyperframes/video-state.json`; the existing MP4 was retained and validated after correcting the review list. Episode checks separately found multiple root HTML entries, preview scaling problems and a 3.98:1 monitor-label contrast error. Derived versioned sources correct these; originals are unchanged. |
| Blender rendering | Version, embedded bpy/Python and one EEVEE frame passed with exit 0; PNG decoded and was visually inspected. This qualifies the small workload only, not Cycles/CUDA or heavy scenes. |
| Network drive | Default sandbox process had no Y: drive. Approved user process found `Y:/BytesStudio`. Drive visibility depends on the process context. No NAS outage, missing credentials or remapping requirement is inferred. Synchronization requires its own scoped execution and checksum evidence. |

## Verified environment and commands

`activate.ps1 -NoLocation -Quiet` initializes process scope:

| Variable | Verified value |
| --- | --- |
| HYPERFRAMES_FFMPEG_PATH | `C:\BytesStudio\tools\ffmpeg\ffmpeg-8.0.1-full_build\bin\ffmpeg.exe` |
| HYPERFRAMES_FFPROBE_PATH | `C:\BytesStudio\tools\ffmpeg\ffmpeg-8.0.1-full_build\bin\ffprobe.exe` |
| BLENDER_PATH | `C:\BytesStudio\tools\blender\blender-4.5.18-windows-x64\blender.exe` |
| BYTES_STUDIO_HOME | `C:\BytesStudio` |
| BYTES_STUDIO_SHARED | `Y:/BytesStudio` |

Configured browser: `C:/Program Files/Google/Chrome/Application/chrome.exe`. Node: `C:\Program Files\nodejs\node.exe`. HyperFrames entrypoint: `C:\BytesStudio\node_modules\hyperframes\bin\hyperframes.mjs`, version 0.10.81. The user's request to test the installed executable and build these named local scripts is the reason these diagnostics use the inspected pinned local entrypoint rather than the skill launcher's npm bootstrap. No floating npx resolution, dependency upgrade, provider substitution or telemetry submission was used.

Full executable/argument arrays, process starts, native exit codes, timings and stdout/stderr are persisted under `working/render-execution-diagnostics-20261229/logs/`, with render commands under `logs/render-manager/`. Invoke the reviewed `scripts/render/diagnose.ps1 -Operation <name>` for an isolated test. Required operations and observed results:

| Operation | Native command / result |
| --- | --- |
| FfmpegVersion | Configured FFmpeg `-version`; 8.0.1; exit 0 |
| FfprobeVersion | Configured FFprobe `-version`; 8.0.1; exit 0 |
| HyperFramesDoctor | Node + installed entrypoint `doctor --json`; exit 0 and renderReady=true |
| HyperFramesValidate | Node + entrypoint `check <diagnostic browser directory> --json`; exit 0, ok=true, browserSkipped=false |
| HyperFramesRender | Node + entrypoint `render <fixture> --output <versioned MP4> --workers 1 --fps 24 --no-browser-gpu --quality draft --gpu`; native exit 0, 3 seconds, 640×360, 72 frames, H.264/yuv420p; separate probe/decode passed |
| BlenderVersion | Configured Blender `--version`; 4.5.18 LTS; exit 0 |
| BlenderPython | `--background --factory-startup --disable-autoexec --threads 2 --python-exit-code 17 --python <reviewed python-check.py>`; exit 0, BPY_OK, Python 3.11.15 |
| BlenderFrame | Same safe startup flags + reviewed blender-driver.py and manifest; exit 0, BLENDER_EEVEE_NEXT, 640×360 PNG; probe/decode and image inspection passed |

`--width`/`--height` are not supported by installed HyperFrames render. The manager was corrected before its native render test to rely on reviewed matching authored viewports. `--gpu` selects the qualified GPU encoder; `--no-browser-gpu` independently controls browser capture. FFprobe identifies `h264_nvenc` in actual scene metadata. The 12 path/schema/authorization tests in `scripts/render/test-manager.ps1` passed without launching a renderer. The new interactive launcher passed `-PrepareOnly`; an actual interactive production session was not started during diagnostics.

## Implementation and recovery boundaries

The five requested entrypoints and shared reviewed helpers are described in [rendering-manager.md](rendering-manager.md). No manifest accepts arbitrary shell commands. Source fingerprints record reviewed content and do not turn Blender Python or browser JavaScript into inert data. Every native execution remains subject to the caller's security boundary and normal approvals. Rejected commands are never relabeled executed or retried through a different interpreter/service.

The old launcher backup is `reports/render-execution/backups/render-auto.before-20261229.ps1`. The new launcher keeps stdin/stdout attached to interactive Codex and inherits existing policies. Activation now reads Blender's existing configured path and initializes the configured browser path, keeping the same verified executables. This task issued no config.toml or managed-policy writes, machine/user PATH mutation, driver/dependency change or sandbox weakening. The initial post-change checkpoint matched both control-file hashes. At final verification config.toml had changed from SHA-256 `0B47BC94478F8569CD5EB5688841EF820721342C2A5075FA0CB8F9BA4F7B9EF7` to `18DA1CE5C20CD29077CE7E21DEE5BB4E0AB441B7E7CCF5CF87B617981A9EEC6A`; the cause was not established during this concurrent workstation activity. A final read confirmed the same control values: approval_policy="on-request", approvals_reviewer="user", sandbox_mode="workspace-write". infrastructure-engineering.rules still matched SHA-256 `F1553461F060CF77B35B10248A8DE182AC191D4AB2ACDAF9848B423D81C34800`. No automatic reset or repair of that configuration was made.

A slow Episode 001 shot-15 invocation completed normally. Its stderr explicitly reported waiting for another project's render PID 13056 at HyperFrames' account-wide `render.lock`, and later reported source-file inspection. The separate project was neither created nor stopped by this recovery. The lock was honored. Native CLI elapsed time therefore includes queue/source-inspection overhead; recovery measurements also retain the renderer's own reported timing. A long heartbeat interval was not assumed to be an engine failure.

Later QA found a closing-shot continuity defect in the authored animation: the PC and cable reset after reconnection. Only the derived closing shot was corrected, with original modules and v1 outputs preserved. Its two streaming retries produced a real native HyperFrames error: `capture_streaming stalled: no progress for 300000ms (stuck at 96)`, exit 1, with no browser console/page/navigation errors. One used GPU encoding and one libx264; the shared failure does not establish an NVENC driver defect. The installed package documents `PRODUCER_ENABLE_STREAMING_ENCODE=false` as its disk-capture path; distinct reviewed disk-capture jobs preserve the failed records/counters. Their actual outcome belongs in the episode report. A separate software retry invocation stopped at the workstation coordination lock before any native process started. The owner was verified as another registered production, and normal bounded lock waiting was used without deleting its lock or stopping it.

Episode 001's 14 original editorial/source/receipt files have a preservation inventory at `working/20261229-135734-A-it-man-ph-ep001-the-internet-is-down/recovery/preservation.json`. Existing 90-second/24-FPS timeline, 19 shots and 18 script-timed subtitle cues are retained. New versioned render HTML uses the existing artwork and animation functions. Remote Sound tracks were found through their existing receipts; no replacement was generated. This host lacks a supported downloader/nonterminal transfer helper, so no local voice WAV, listening, speech alignment or final audio mix is claimed. The export must remain a subtitled animatic until required audio and lip synchronization are completed.

Final measured recovery outcome and any remaining issues are recorded in the project's `reports/production-report.md` and `reports/quality-assurance.md`. Active rendering or a prepared source file is never reported as a completed export.

Verified delivery: v2 subtitled animatic, 90 seconds / 2160 frames, 1920×1080 / 24 FPS, H.264 NVENC/yuv420p; 960×540 preview also validated. Closing-shot disk capture succeeded after both streaming failures. All 19 shots and subtitle boundaries were visually reviewed; the two dark-pixel flags were false positives from the close-up drawing. Engine timers total 820.6 seconds; the selected successful native CLI calls total 2040.198 seconds including internal queue/source-inspection overhead. No project renderer remains active. NAS receipt confirms 339 payload files plus final status/receipt metadata copied and checksum-verified. Required matching voice WAVs, audio mixing/AAC and measured lip synchronization remain incomplete; this is not a completed audio production.
