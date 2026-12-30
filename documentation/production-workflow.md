# BytesStudio automatic production workflow

Adopted 2026-12-29, Asia/Manila. The standing authorization in [root AGENTS.md](../AGENTS.md) applies to a requested video's complete local workflow. Execute all applicable stages without routine stage, scene or preview approval prompts. This document describes the operating procedure; it does not claim that unfinished CLI, rigging, speech or rendering components in [remaining-work.md](remaining-work.md) are implemented.

## Establish and resume the project

1. Read the request, root and project instructions, relevant installed skills, existing screenplay, character/environment definitions and recorded project state. For audience-facing work, resolve the selected [brand context](../.agents/brand/README.md) and applicable [content brief](../.agents/templates/content-brief.md) fields; preserve the subject, genre and existing approved identity. Preserve approved sources and exports. Use a unique project ID and versioned output names.
2. Work under `C:\BytesStudio\working\<project-id>`. Existing projects may retain their source location; record that path rather than moving or replacing the project. Load only authorized local or connected assets. Resolve shared library references locally when available; if the NAS is absent, use available local assets and record unavailable dependencies.
3. Inspect `config/storage.json`, `config/workstation.json`, the compatibility matrix, existing setup reports and actual executable paths. Some audit records predate installation progress. Check the current installation before considering a missing component or reinstall. Reuse pinned dependencies; do not update drivers, security settings or unrelated applications.
4. Set project defaults to 960 x 540 preview, 1920 x 1080 final, 24 FPS where supported, one render job, one browser worker where supported, H.264 NVENC with libx264 fallback, AAC and 8-bit `yuv420p`. Honor explicit requirements, existing approved timing and aspect ratio. Write resolved settings into the manifest; do not modify historical workstation presets.
5. Check free working space against the existing 20 GiB operating reserve and estimated artifact requirements. Reduce optional intermediate generation only when it preserves originals and required settings; otherwise mark the affected render blocked and continue independent work. Do not delete original projects or prior approved exports to recover space.
6. Initialize or load the four required persistence files below. On resume, check recorded processes and current outputs first. A stale `running` status alone is not a reason to launch a duplicate job. Identify a live process using its executable, project and start time as well as its PID.

Use project-local folders for `sources/`, `assets/`, `scenes/`, `audio/`, `subtitles/`, `renders/preview/`, `renders/final/`, `exports/`, `logs/` and `reports/` as needed. Keep existing project layouts compatible. Preserve scripts, rigs, native scene files, timelines and local dependencies needed to edit and reproduce the video.

## Develop and produce

1. Generate or refine the screenplay and storyboard from the brief. Resolve minor choices autonomously and record assumptions. Reuse established characters and environments, then create missing designs, environments and assets in the requested style.
2. Script animation, build or reuse rigs, and validate poses, limb attachment, prop contact and scene timing. Keep 2D and 3D modes faithful to the request. Use compatible installed Blender or deterministic browser/Three.js tools after a representative local test rather than assuming CLI startup proves rendering works.
3. Generate voiceover only with an authorized provider and authorized usage. Prefer compatible local speech or supplied recordings when available. Process audio, derive timings, generate subtitles and apply lip synchronization using actual audio. If voice generation is unavailable, keep producing visuals and a subtitled animatic, and mark required voice/lip-sync work incomplete. Identify script-derived subtitle timings as such.
4. Render each scene's preview sequentially. Inspect the preview and representative frames, correct recoverable defects and proceed to the scene's final render when it passes. A full preview timeline may also be assembled where useful. Do not stop for preview approval or ask whether to render the full video.
5. Render and verify final scenes sequentially. Preserve every verified scene and update state immediately after each scene completes. Assemble the ordered timeline and mix required audio. Generate subtitle sidecars and the requested subtitle presentation without clipping or changing the intended aspect ratio.
6. Encode a new, versioned final MP4 using the verified FFmpeg build, first `h264_nvenc`, then `libx264` if necessary. Use AAC for included audio and a compatible H.264 `yuv420p` output. Keep final and preview paths distinct; do not overwrite approved exports. Validate the assembled delivery, generate a thumbnail and contact sheet, and synchronize deliverables and editable sources to configured NAS destinations when accessible.
7. Write the production report from actual output measurements, logs and QA evidence. Never mark an unavailable artifact as generated or an ongoing render as complete.

For HyperFrames, retain composition checks, registered seekable timelines, local asset/font paths and the loaded skill's launcher rules. Pass explicit local FFmpeg and FFprobe paths when needed. Run checks and inspect snapshots after composition edits. Offer a background local preview for editing without waiting for a response. The standing production request satisfies generic skill conditions to pick a storyline, approve a preview or ask for the file/no stops. Automated review still has to pass. `share`, cloud render, publishing and paid media generation are separate from authorized local rendering and must stay within the authorization boundaries.

## Run and monitor renders

Use the [reviewed local rendering manager](rendering-manager.md) for registered jobs when applicable. It preserves normal command approvals and provides fixed engine operations, input fingerprints, local output boundaries, command logs and verified-output reuse. See [execution diagnostics](rendering-execution-diagnostics.md) for the historical noninteractive human-approval failure. Run interactive Codex from an attached terminal when human command approval is required; do not switch reviewers, policies or execution channels to evade a rejection.

- Read scripts and installed command help before execution. Use supported flags for the pinned tool; never invent worker, encoder or frame-rate options. Enforce one heavy render job and one browser render worker where supported.
- Start the real process and capture stdout/stderr in per-scene attempt logs. Record executable, sanitized arguments, start time, process identity and expected artifacts in the manifest/status. Avoid secret-bearing arguments.
- Monitor frame progress, elapsed time, output growth, resource availability and exit status. Wait for completion and keep the user informed during long jobs. If the session ends, retain enough process identity, logs and state to verify whether that job is still active.
- After successful exit, check that outputs exist, are nonempty, decode and match expected duration/settings. Review frames and audio where applicable. Exit code zero alone is insufficient. Only then mark the scene verified and advance.
- After failure/interruption, retain verified frames and outputs. Resume frame sequences where supported, or rerender only the affected scene. Do not regenerate completed assets, audio or scenes whose fingerprints and checks still match.

## Recover from failures

Inspect the log and record the diagnosis before retrying. Apply a correction supported by the installed version; retain the failed attempt's log, settings and outcome. Never repeatedly run an unchanged deterministic failure. Track identical retries with a ceiling of three attempts; a transient retry needs evidence, and changed attempts need a recorded correction. Do not reset counters after interruption. At the ceiling, select a compatible fallback or record the blocker instead of looping.

| Failure | Recovery and reporting |
| --- | --- |
| Blender incompatibility | Verify the current tool path and failure. Evaluate compatible engine/device options already allowed by workstation evidence, then an appropriate Three.js implementation if it preserves the requested mode and style. Validate a representative frame before the remaining render. Record unresolved mode requirements. |
| NVENC failure | Use verified `libx264` and record the actual encoder. Keep verified scenes; re-encode only where needed for a consistent assembly. |
| Missing asset/font, animation or subtitle defect | Correct references, compatible local assets/fonts, rig/timeline or safe-area layout; invalidate and rerender affected outputs only. |
| Missing or mistimed required audio | Restore an authorized source or correct mix/timing and revalidate. If voice generation is unavailable, deliver a clearly labeled subtitled animatic and identify missing audio/lip synchronization. |
| NAS unavailable | Continue locally. Record pending synchronization, exact local sources, intended destinations, outstanding files and last failure. Retry when accessible; a NAS outage does not invalidate local render completion. |
| Missing paid-service or upload authorization | Keep the affected operation pending and continue independent local work. Credentials or an installed plugin alone do not authorize spending or private-asset transfer. |
| Unrecoverable renderer or QA failure | Retain successful work and logs, mark the affected scope blocked/incomplete, continue independent stages and report remaining issues accurately. |

## Persist state and validation evidence

Create these files in each project's root, not in the BytesStudio root as a fictitious production. Use timestamps with timezone offsets. Write JSON through a temporary sibling file and replace the state file only after successful serialization/validation; retain a last-known-good copy. Preserve existing schema fields when extending a resumed project. Logs and state must never contain credentials.

| File | Required content |
| --- | --- |
| `production-status.json` | Schema version, project ID/title, project/source paths, request summary, status, current stage, resolved settings, created/updated timestamps, scene IDs/states, last verified stage, active process identity, log path, progress, persisted attempt counters, blockers, final artifact paths, timing totals and NAS synchronization state/pending files. |
| `render-manifest.json` | Ordered scenes, dependencies, asset/source and settings fingerprints, expected duration/frame count, preview/final paths, actual engine/tool versions, sanitized commands, attempts/corrections, output checksums, measured properties and QA evidence paths. Include timeline assembly, audio, subtitles, encoder, thumbnail and synchronization records. |
| `production.log` | Append-only timestamped stage transitions, process starts/progress/exit results, validation outcomes, corrections, fallbacks, attempts, interruptions/resumes, synchronization results and remaining issues. Reference detailed attempt logs rather than copying sensitive raw data. |
| `reports/quality-assurance.md` | Expected versus actual scene/final properties, inspected frame timestamps, contact sheet path, visual/audio findings, FFprobe/decode evidence, corrections/rechecks, subtitle checks, completion verdict and remaining issues. |

Use stage/scene states such as `pending`, `running`, `verified`, `blocked`, `failed` and `not_applicable` with reasons. Overall outcomes distinguish `complete`, `complete_sync_pending`, `incomplete_animatic`, `blocked` and `failed`. Required missing audio prevents `complete`; pending NAS transfer alone permits `complete_sync_pending` after local completion criteria pass. Do not mark a skipped required stage `not_applicable`.

At each stage transition and after every completed preview/final scene, persist the outcome and validation evidence before scheduling more work. On resume, validate JSON and referenced artifacts, process liveness, input/settings fingerprints and recorded checksums. Reuse verified outputs only while they match; invalidate changed scenes and downstream assembly/encoding/subtitle outputs as necessary without touching unrelated completed work. Persist failed attempts too, so restarting cannot trigger an endless retry loop.

## Perform automatic QA

Apply the [content quality rules](../.agents/rules/content-quality.md) for factual
support, promise/payoff, brand continuity, rights and audience understanding.
Record editorial evidence alongside the required technical QA; neither replaces
the other. This review adds no routine preview approval pause.

Inspect frames from every scene at its beginning, middle and end, plus important poses, transitions, asset appearances and subtitle boundaries. Adjust samples for very short scenes so timestamps remain inside the scene. Generate a labeled contact sheet containing samples from every scene and inspect it along with full-size frames. Review representative preview and final output; do not infer final quality solely from a successful preview.

Check and automatically correct recoverable black frames, missing assets/fonts, clipped subtitles, aspect ratio, broken animation, detached limbs, missing audio, duration, audio synchronization and frame rate. Distinguish intended fades/holds from accidental black/frozen frames using the screenplay. Check subtitle text, timing, readability and safe areas. Recheck affected scenes and the timeline after a repair.

Use configured local FFprobe to capture machine-readable format/stream properties (`-v error -show_format -show_streams -of json`) for the final MP4. Compare actual dimensions, codec, pixel format and rational frame rate against the manifest. Check audio codec/channels/sample rate, stream start times/durations, scene order and timeline length. Define a project-appropriate duration/synchronization tolerance, recording codec padding or intentional offsets. Do not treat a missing required audio stream as acceptable silence.

Run an FFmpeg decode validation of the final video and required audio streams and save the exit result/log. Check for unexpected black/frozen segments and listen at representative audio/dialogue boundaries for synchronization; a stream probe cannot establish correct lip synchronization. Save raw FFprobe JSON, validation logs and the contact sheet under `reports/`. Record failures, corrections and remaining limitations in `reports/quality-assurance.md`.

## Synchronize and deliver

Copy completed artifacts and editable sources into configured `Y:\BytesStudio` project/export locations using versioned destinations. Validate the target belongs to the intended project; avoid mirroring with deletion and never overwrite approved versions. Verify transferred files by size and checksum before marking synchronization complete. Do not delete local originals. If the NAS is unavailable or files fail, record the exact remaining transfer set and retain all local sources.

Completion requires all required scenes, assembled timeline, required audio, generated subtitles, encoded and validated final MP4, preserved editable sources, and completed or explicitly pending NAS synchronization. An animatic without required voiceover is an incomplete deliverable and must be labeled accordingly. Stop only an operation needing additional authorization and continue independent authorized production work.

Write a production report (for example `reports/production-report.md`) and concise delivery message containing:

- Project title and completion state.
- Actual runtime, resolution and frame rate from validated output.
- Actual rendering engine(s) and encoding method, including fallbacks.
- Measured rendering duration from job start/end times; include retries. State total elapsed production time separately if useful and identify unavailable timing.
- Final video path, editable project path and thumbnail path.
- QA evidence/contact sheet and subtitle paths.
- Assumptions, remaining issues, incomplete elements and NAS synchronization status/pending destinations.

No purchase, unauthorized paid API use, social publishing, original deletion, approved-export overwrite, GPU driver change, security-control change, unrelated-application modification or unauthorized private upload is covered by automatic production. Preserve existing sandbox and approval settings. Launcher options are not a reason to bypass blocked tools or broaden authorization.
