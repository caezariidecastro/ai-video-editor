# Local rendering manager

The manager runs a fixed set of reviewed local render operations. It does not grant Windows permissions, replace Codex approvals, or provide a security sandbox for executable project content.

Use PowerShell 7 and the existing `activate.ps1`. Activation sets the verified FFmpeg/FFprobe and Blender paths from workstation configuration, the studio and shared roots, and the existing Chrome path. It changes only the current process environment. The pinned FFmpeg binaries and historical presets remain unchanged.

## Review and execution

1. Put a job manifest inside its existing project under configured `storage.working`.
2. Review the manifest and every browser source/asset or Blender Python/scene input. Register the exact manifest path, project directory, manifest SHA-256 and individual input SHA-256 values in `config/render-authorizations.json`, with the reviewer and the actual user authorization source. A manifest cannot authorize itself. Registration is a review record; it is not an OS permission or an approval exemption. Do not register an unreviewed job or refresh fingerprints just to suppress an error.
3. Show the plan, then execute through an approval-capable session or through separately authorized local PowerShell. Normal command policy still applies to the whole script and its executable inputs.

```powershell
pwsh -NoProfile -File .\scripts\render\render-project.ps1 `
  -ManifestPath C:\BytesStudio\working\render-execution-diagnostics-20261229\hyperframes-job.json `
  -AuthorizationId diagnostic-hyperframes-20261229
# Add -Execute only for the reviewed, authorized operation.
```

`render-project.ps1` dispatches to `render-hyperframes.ps1`, `render-blender.ps1` or `render-ffmpeg.ps1`. `validate-output.ps1` probes and decodes exported media. The wrappers revalidate the registered job. Manifests never contain shell commands, executable paths, arbitrary argument arrays, PowerShell expressions, filter graphs or provider calls.

## Manifest contract

Required fields: `schemaVersion` (1), `projectId`, `projectDirectory`, `engine`, `operation`, `sourcePath`, `outputDirectory`, `outputFile`, `width`, `height`, `frameRate`, `duration`, `preset`, `status`, `requireAudio`.

Paths are local absolute paths. The project ID must match the directory name. Sources and inputs stay in that project; outputs stay in its `renders/` or `exports/` directories. Validation rejects traversal outside those roots, UNC execution paths, alternate data streams and existing junctions/symlinks. NAS synchronization is a separate scoped operation. Missing assets or changed input hashes require review. A source tree's generated `.hyperframes` cache and output/log/report directories are excluded from authored-input enumeration; these remain executable renderer state covered by the execution boundary, not a trusted code isolation mechanism.

Dimensions are even integers from 64 through 3840. Frame rates are 24, 25, 30, 48, 50 or 60; duration is finite, positive and at most two hours. Presets: `diagnostic`, `preview`, `final`. New-production defaults remain 960×540 preview, 1920×1080 final and 24 FPS; older workstation presets are preserved. Status in the reviewed manifest records its submitted state; live state is persisted separately so execution does not invalidate its fingerprint.

| Engine | Operation | Optional fields / behavior |
| --- | --- | --- |
| HyperFrames | `render` | Source directory with `index.html`; optional simple `entryPath` HTML filename; matching authored dimensions/duration required. One worker, software browser graphics, draft/delivery quality. `encoder` is `h264_nvenc` (default, `--gpu`) or `libx264`. Optional fixed `captureMode` is `streaming` or `disk`; disk sets the installed vendor's `PRODUCER_ENABLE_STREAMING_ENCODE=false` for that child process only. No arbitrary environment map or unsupported width/height CLI flags. |
| Blender | `frame`, `animation` | Reviewed `.py` scene builder or `.blend`, `startFrame`, `endFrame`. Factory startup, autoexec disabled, EEVEE, two threads. Frame jobs produce PNG. Animation jobs retain individual checksummed PNG frames, then encode MP4; this general animation path remains unqualified until tested on a specific production. |
| FFmpeg | `transcode`, `assemble` | Video input, optional reviewed local `audioPath`, or bounded `segments` array of local MP4s for assembly. Fixed H.264/yuv420p and AAC arguments; no caller-defined filters. Encoder allowlist matches above. |

Blender Python can execute arbitrary code despite `--disable-autoexec`, because explicitly supplied Python is intentionally executed. Browser JavaScript and loaded `.blend` content also require appropriate review and execution boundaries. Run only sources covered by the user's authorization. This manager does not make untrusted sources safe or restrict everything a reviewed source can do with the caller's access.

## Progress, recovery and QA

One workstation lock prevents concurrent manager jobs. Explicit `-WaitForLock` waits up to 30 minutes for a sharing/lock violation, with progress messages; it does not delete locks, stop another owner, change permissions or count a renderer attempt before the slot is acquired. Other I/O failures stop immediately. Native command records contain exact executable and argument arrays, working directory, process-start evidence, PID/start time, heartbeat, duration, exit code and separate stdout/stderr logs. Logs allow live reads. Live job state is in `logs/render-manager/<authorization-id>.status.json`. A launch failure leaves `processStarted=false` and a null native exit code. If the enclosing Codex tool rejects the script before it starts, the script cannot record that rejection; the operator must record the tool result as an external event. Never invent a native exit code for a rejected command.

On resume the manager checks process identity and validates unchanged verified output hashes before reusing them. Existing unverified files are preserved. After inspecting a completed output left behind by an interrupted validation, use the same reviewed invocation with `-Execute -ValidateExisting` to probe/decode it without rendering. Existing incomplete outputs need a new versioned destination; nothing deletes or overwrites them automatically. Three recorded attempts stop further automatic work on an unchanged job. Retry only after diagnosing a transient cause or preparing a meaningful correction. Encoder fallback is a new explicitly reviewed/versioned job with `encoder=libx264`; a failing native operation never switches execution channels or permission settings.

Probing checks actual dimensions, duration, FPS, frame count, codec, pixel format and required AAC presence/start offset, then performs a full decode. Visual motion, subtitles, actual words and speech synchronization require separate QA; metadata cannot establish them. Preserve per-scene results and a contact sheet. Missing required audio makes an export a subtitled animatic, not a completed production.

## Human approval launch

`render-auto.ps1 -Mode A` now starts interactive Codex with inherited settings and terminal streams attached. Run it directly in a PowerShell 7 terminal. `-PrepareOnly` writes a launch record without starting Codex. Redirected/noninteractive input is rejected with an actionable message. The script no longer pipes a prompt through `codex exec`, requests automatic review, or parses a model's completion claim as media validation.

No config.toml, managed rules, sandbox, reviewer, security control, driver, dependency pin or machine PATH is changed. The old launcher is preserved under `reports/render-execution/backups/`. A live interactive production launch is deliberately not part of diagnostics because it could initiate another production; preparation and argument syntax are checked separately.

Resume receipts now retain a separate fingerprint of the reviewed input paths/hashes as well as the manifest and output hashes. A changed reviewed input invalidates automatic reuse even if the manifest filename/settings stayed the same. Receipts from the initial manager revision without that input fingerprint require explicit operator review/adoption through `-ValidateExisting`; the file is preserved. FFmpeg reviews every explicitly named source, segment and audio input without treating unrelated archived media in the same folder as executable source. Browser/Blender source-tree review remains recursive.
