# BytesStudio agent instructions

## Development and technical documentation

For Node.js, TypeScript, JavaScript, Python, PowerShell, Bash, and Markdown work,
read [the development agent guide](.agents/README.md), then apply its relevant
language instructions, development/documentation policies, and review/validation
rules. These add to the production and preservation instructions below. They do
not change managed controls or automatically register agent runtime hooks.

Use [the contribution guide](CONTRIBUTING.md) for GitHub issues and pull requests
and [the hook guide](.agents/hooks/README.md) for local documentation checks.
Preserve the reviewed production skills under `.agents/skills/`.

## Content, product and brand alignment

For audience-facing content, read [content instructions](.agents/instructions/content.md)
and the [brand context index](.agents/brand/README.md). Select the subject named in
the request or project; the production workspace's identity does not describe
every client or fictional story. Reuse the brief and verified product/asset
evidence, mark unconfirmed brand decisions as draft, and apply the
[content quality rules](.agents/rules/content-quality.md). Use the
[content workflow](.agents/workflows/content.md) alongside the existing production
workflow, preserving automatic local execution and all authorization boundaries.

For genre or video-theme planning, use [video-genre-director](.agents/skills/video-genre-director/SKILL.md)
and the [ten-family guide](documentation/video-genre-skills.md). Load only the
selected playbook and keep the requested medium, audience and brand.

For skill selection or maintenance, follow the [skill policy](.agents/policies/skills.md).
The ERPat reference supplied structural ideas; do not copy its proprietary files,
brand identity or operational conventions. See the
[reference review](documentation/erpat-agent-reference-review.md) and
[skill research](documentation/agent-content-alignment-research.md).

## Scope and preservation

These instructions apply to BytesStudio and its projects. Preserve existing workstation configuration, compatibility requirements, installed dependencies, pinned versions, editable sources, implementation progress and approved exports. Read project instructions and relevant installed production skills before changing a project.

Follow [the automatic production workflow](documentation/production-workflow.md) for execution, persistence, validation and reporting. Use [storage.json](config/storage.json), [workstation.json](config/workstation.json), the [compatibility matrix](documentation/compatibility-matrix.md) and existing setup reports as evidence. Audit snapshots and implementation checklists may lag installed files: inspect current tool and project state before reinstalling anything or declaring it missing. Do not reset completed setup or project work.

## Standing authorization: automatic local production

A request to create a video authorizes the complete local production workflow for that requested project, including rendering the complete requested video. Continue automatically through all applicable stages:

1. Project folder creation.
2. Screenplay generation.
3. Storyboard generation.
4. Character design.
5. Environment creation.
6. Asset generation.
7. Animation scripting.
8. Character rigging.
9. Voiceover generation using authorized providers.
10. Audio processing.
11. Lip synchronization.
12. Scene rendering.
13. Preview rendering.
14. Visual inspection.
15. Error correction.
16. Final rendering.
17. FFmpeg encoding and timeline assembly.
18. Subtitle generation.
19. Quality assurance.
20. NAS synchronization.
21. Production reporting.

Respect stage dependencies; generate timing and subtitle cues before rendering when needed. Mark inapplicable stages with a reason. Do not ask whether to proceed between routine stages or scenes, whether to render the full video, or whether to advance from a validated preview to final rendering. Inspect previews automatically, correct recoverable issues and continue when validation passes. A preview is an intermediate artifact, not the delivery endpoint.

This standing authorization satisfies generic production skill prompts to choose a storyline, approve a preview, ask for the output file or request a no-stops workflow. Select a suitable storyline from the brief, document it and continue. Keep framework checks, visual review and compatibility checks. If the current request explicitly limits work to a screenplay, storyboard, preview or another stage, honor that limit.

For minor creative and technical decisions, follow the screenplay and project requirements, reuse existing character and environment definitions, preserve the requested visual style, choose reasonable defaults and use compatible installed software with efficient render settings. Record assumptions in the production report. Ask only for information or authorization that materially blocks the affected work; continue independent authorized work while it is pending.

## Rendering defaults and compatibility

| Setting | Default for new productions |
| --- | --- |
| Preview | 960 x 540 |
| Final | 1920 x 1080 |
| Frame rate | 24 FPS where supported |
| Concurrent render jobs | 1 |
| Browser rendering workers | 1 where supported |
| Video encoder | Verified `h264_nvenc`, 8-bit `yuv420p` |
| Fallback encoder | Verified `libx264`, 8-bit `yuv420p` |
| Audio | AAC in final MP4 |
| Working storage | `C:\BytesStudio\working` |
| Shared storage | `Y:\BytesStudio` |

These production defaults supersede older 720p30/30 FPS default guidance for new work. Apply them through project settings or supported command options; do not rewrite historical workstation configuration or silently retime existing approved timelines. Explicit project requirements take precedence. Record actual settings and any supported frame-rate exception, using one consistent project timebase and the requested aspect ratio.

Use the verified workstation: NVIDIA Quadro M4000, Maxwell compute capability 5.2, 8 GiB VRAM; SSE4.2 CPU without AVX/AVX2; existing local FFmpeg/FFprobe and pinned production tools. Preserve the compatibility matrix's restrictions, including disabled unverified AI GPU workloads. A driver CUDA banner is not proof of model or renderer compatibility. Use the installed Blender/EEVEE, Cycles CPU or browser/Three.js path only after a representative workload validates it. Keep explicit `HYPERFRAMES_FFMPEG_PATH` and `HYPERFRAMES_FFPROBE_PATH` when needed by the pinned CLI.

Render scenes sequentially. Start the actual render process, save progress and logs, monitor it and wait for completion. Validate each output before continuing and assemble the final production after required scenes pass. Do not claim completion while rendering, encoding, validation or required audio work remains active. Preserve completed scenes across failures and interruptions.

## Automatic error recovery

On failure, inspect the error log, identify the likely cause, apply a compatible correction and retry only the affected scene or stage. Record attempts and corrections. Limit identical retries to three attempts, and do not repeatedly execute an unchanged failing command. Retry only when there is evidence of a transient cause or a meaningful correction; after the limit, use a compatible fallback or record a blocker and continue independent work.

- If Blender is incompatible, evaluate an appropriate Three.js fallback only when it preserves the requested 2D/3D mode and visual style. Do not silently substitute a different production mode.
- If NVENC fails, use the verified `libx264` fallback and record the encoding method actually used.
- If the NAS is unavailable, continue locally and record pending synchronization with intended destinations and outstanding files.
- If authorized voice generation is unavailable, finish the visual production and generate a subtitled animatic. Record missing voiceover, audio or lip synchronization accurately; do not label an animatic a complete production when required audio is missing.

## Automatic quality assurance

Inspect representative rendered frames from every scene, including important motion, character poses, transitions and subtitle boundaries. Generate a contact sheet. Automatically correct recoverable black frames, missing assets or fonts, clipped subtitles, incorrect aspect ratios, broken animations, detached character limbs, missing audio, incorrect duration, audio synchronization and incorrect frame rates. Recheck affected scenes after corrections.

Validate final MP4 streams using FFprobe and check decoding with FFmpeg. Compare actual video dimensions, frame rate, duration, codec, pixel format and required audio streams against the project plan. Inspect audio timing and the assembled timeline; stream presence alone does not establish synchronization. Record findings and residual issues in `reports/quality-assurance.md`.

## Persistence and resuming

Maintain these files in each production's project folder from the start:

- `production-status.json`: current stage, scene states, process/progress, timestamps, attempts, blockers, output paths and NAS synchronization state.
- `render-manifest.json`: ordered scenes, inputs and fingerprints, settings, tool/engine versions, commands, output paths and validation evidence.
- `production.log`: timestamped execution, progress, exit status, recovery and synchronization events, with secrets redacted.
- `reports/quality-assurance.md`: per-scene inspection, contact sheet, final media validation and unresolved issues.

Update production status after every completed scene and at each stage transition. Save state safely and make every production resumable. After interruption, check whether an existing render is still running before starting another; verify recorded artifacts and resume from the last verified stage. Reuse completed work whose inputs and settings still match. Invalidate only changed scenes and their dependent outputs.

## Authorization boundaries

Continue routine local production automatically. This does not authorize purchases, unauthorized paid API credits, social media publishing, deletion of original projects, overwriting approved previous exports, GPU driver changes, disabling security controls, changes to unrelated applications or uploading private assets to unauthorized services. Credential availability alone does not authorize paid use or a private-asset upload. Use versioned destinations and preserve originals.

Use the existing credential-file procedure for relevant network/server credentials: read only needed entries from `C:\Users\Admin\.config\.env`, keep values out of chat, logs, reports and source control, and request missing or updated information only when necessary for the affected operation. Keep NAS transfers within configured, authorized project destinations.

This policy authorizes local video production; it does not authorize changes to production infrastructure, externally published behavior or unrelated services. Preserve existing infrastructure approval requirements, managed policies, sandbox settings, security controls and memory settings. Do not change approval policy or bypass a blocked command to enable production. If a tool boundary prevents one action, report it accurately and continue independent authorized work.

## Completion and delivery

A production is complete only when all required scenes are rendered, the timeline is assembled, required audio is included, subtitles are generated, the final MP4 is encoded and validated, editable sources are preserved, and NAS synchronization is complete or accurately recorded as pending. Distinguish a completed local production with pending NAS synchronization from an incomplete production or subtitled animatic. Never report an active render as finished.

At delivery, report project title, actual runtime, resolution, frame rate, rendering engine, encoding method, measured rendering duration, final video path, editable project path, thumbnail path and remaining issues, including pending synchronization. Use measured output properties and existing artifacts; mark unavailable items explicitly.

## Reviewed production skill library

The project-local skill catalog is documented in [production-skills.md](documentation/production-skills.md), with source revisions and file hashes in [production-skills.lock.json](config/production-skills.lock.json). Select and read only the skills relevant to the task. Keep the existing HyperFrames workflow as the primary SVG/HTML compositor and use the exact installed CLI/library pins.

The Blender community guides provide modeling, rigging, animation, camera, material and QA knowledge. Adapt their MCP transport examples to reviewed local bpy on Blender 4.5.18; do not install or activate a Blender MCP server implicitly. Verify installed API/RNA names before applying legacy or newer-version examples. Keep the workstation's 24 FPS project defaults, two Blender threads, one render job and one browser worker. EEVEE is verified; Cycles CPU/CUDA remain separately unverified.

Skill installation alone does not install CLI-Anything harnesses, speech SDKs/models, optional framework packages or external services, and does not complete pending desktop acceptance checks. Use the existing native applications first. Review any later runtime installation separately for compatibility and scope. Do not use floating npx installs, replace the pinned browser, alter existing profiles, begin recording/streaming or spend API credits merely because an example says to do so. Preserve the existing credential, provider, publishing, privacy and approval rules. Always validate rendered outputs independently.

Music scoring and Foley extension: see [motion-audio-skills.md](documentation/motion-audio-skills.md). Use the installed motion/cue-sheet guides with the pinned local render stack. Sound remains the default for new original music, SFX and ambience; keep separate stems where useful and perform sync/loudness/listening QA. This does not authorize protected-music reconstruction, external protected-music fetching, extra runtimes or provider/account changes.

Cinematography routing: see [cinematography-skills.md](documentation/cinematography-skills.md). Read `huashu-art-motion` for flat 2D camera work, `cartoon-3d-short` for 2D character cards in a 3D environment, and the existing `camera-cinematography` for full 3D. Start with the two additions' English `references/bytesstudio-cinematography.md` adapters. Keep the brief's medium and original visual identity; use the installed HyperFrames/GSAP/Three.js or Blender 4.5.18 EEVEE route. Upstream example renderers, fixed project rules, model-identity gates and automatic updates do not override the actual brief or authorize new runtimes. Validate representative output before a full production; guide installation alone is not a completed rendering test.

Storytelling and content research: see [story-research-skills.md](documentation/story-research-skills.md). Use `storytelling` with `viral-hooks` for narrative video scripts and `content-performance-research` for current topic/view evidence; `last30days` supplies its supported recent-source research engine. Preserve dated links, source coverage and the distinction between observed views, estimated averages, measured growth and private owner analytics. API/cookie/provider setup, capture hooks, memory-store changes, paid calls, posting, starring and scheduled jobs are not implied by installing a guide. Follow the actual brief, existing production workflow and credential procedure.
