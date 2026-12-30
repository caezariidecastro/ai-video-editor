# BytesStudio implementation checklist

Updated 2026-12-29. Follow the phases in order where one depends on another. The workstation audit, compatibility research and smoke probes are complete. The source projects and remaining production setup are pending in the phases below.

| Phase | Status | Work and acceptance evidence |
| --- | --- | --- |
| 1. Hardware audit and compatibility research | Complete | [Hardware audit](hardware-audit.md), [compatibility matrix](compatibility-matrix.md), [software inventory](software-inventory.md) and [workstation configuration](../config/workstation.json). Passed NVENC and libx264 smoke tests and a HyperFrames doctor check. |
| 2. Core installation | Automated core verified; manual desktop acceptance pending | Blender 4.5.18, Playwright CLI 0.1.27, all five setup scripts, first EEVEE/HyperFrames workloads, doctor/update/benchmark and installer idempotency verified. Five manual desktop checks remain. See [Phase 2 report](phase-2-report.md). |
| 3. Codex and HyperFrames | In progress; local execution verified | Diagnosed noninteractive human-approval rejection, corrected the local launcher without changing policies, verified activation/doctor/browser check/3-second render and inspected frames. Episode 001 recovery is tracked in its project reports. Timeline editing, Three.js and remaining integration tests still need acceptance. See [render diagnostics](rendering-execution-diagnostics.md). |
| 4. Blender automation | Small EEVEE workload verified; broader automation pending | Installed 4.5.18, embedded Python 3.11.15/bpy and one EEVEE PNG passed independent tests. Reviewed manifest frame/animation helpers exist; generalized animation, reusable rigs, Cycles CPU/CUDA and heavy workloads remain unqualified. |
| 5. Stickman systems, motions and environments | Pending | Build SVG and Blender rigs and configurable variants. Validate idle, walk, wave, talk and pickup first, with ground and prop contact. Then expand the motion and environment libraries from studio and classroom. |
| 6. Voice and lip sync | Pending | Test Kokoro CPU and faster-whisper CPU INT8 on SSE4.2. Add Rhubarb, subtitles, timing, voice profiles and a recorded voice workflow. Review English, Filipino and Taglish samples separately. |
| 7. FFmpeg production pipeline | In progress | Fixed transcode/assembly operations and probe/decode validation are implemented in the local render manager using preserved 8-bit encoder paths. Episode QA records actual qualification. Speech alignment, broader audio/subtitle/proxy workflows and other formats remain pending. |
| 8. Codex skills and unified production CLI | In progress; limited rendering manager implemented | Reviewed manifest jobs, schema/path/operation allowlists, source hashes, single-job lock, persistent command/status logs and verified-output reuse exist; 12 manager checks passed. This does not complete all 20 project skills or every requested studio command. See [manager guide](rendering-manager.md). |
| 9. Demonstration projects | Partial | The isolated 10-second 2D visual sample [Little Steps, Big Ideas](../working/20261229-bytesstudio-sample-2d-v001/README.md) is complete: 1080p24, H.264 NVENC, stream/decode/motion checks and visual QA passed; sources and output synchronized to the NAS with SHA256 verification. The prescribed broader 2D/3D/combined production demonstrations and reusable rigs remain pending. |
| 10. Benchmarks and documentation | Pending | Measure representative workloads and peak RAM/VRAM. Derive duration estimates from measured values and complete the guide, inventory, licenses and maintenance documents. |

## Compatibility gates

- **Installed and verified** for the tested configuration. Node/npm, uv, Python, Git, PowerShell, VS Code, Codex CLI, FFmpeg/FFprobe, and the HyperFrames CLI/doctor. FFmpeg H.264 NVENC, HEVC NVENC and libx264 passed 8-bit 720p30 probes.
- **Production desktop acceptance pending:** Audacity, Krita and OBS manual workflows, Kdenlive editor and VS Code editing. Inkscape export, VLC audio decode/export and Kdenlive MLT rendering passed. The isolated HyperFrames Phase 2 render passed; Three.js and production workflows remain later work.
- **Blocked** by absent components in later phases: Kokoro inference, faster-whisper inference and Rhubarb lip sync. Blender 4.5.18 and Playwright CLI 0.1.27 are now present; Phase 2 automated workloads passed.
- **Incompatible** on the measured GPU. CUDA 13-only AI workloads, current TensorRT and AV1 or HEVC 10-bit NVENC.
- **Optional** after foundation testing. Legacy CUDA AI, local diffusion, ONNX image matting, advanced timeline interchange, a NAS archive and cloud integrations.
- **Authorization boundaries** remain for purchases, unauthorized paid API use, publishing, original deletion, approved-export overwrite, driver/security changes, unrelated application changes, unauthorized private uploads and production infrastructure changes. A video request already authorizes its complete routine local production, including full rendering and configured NAS synchronization; do not request stage, scene or preview approval.

## Automatic production policy

Follow [root AGENTS.md](../AGENTS.md) and the [production workflow](production-workflow.md). New production defaults are 960 x 540 previews, 1920 x 1080 finals, 24 FPS where supported, one render job, one browser worker where supported, verified H.264 NVENC with libx264 fallback and AAC. Existing configuration, source projects, pins, approved timing, exports and completed implementation work are preserved.

This checklist retains the earlier setup status except for the instruction work completed above. Installation artifacts and reports under `reports/phase-2/` may be newer than these audit entries. Inspect current paths and evidence before declaring tools absent or repeating installation. The automatic workflow is an instruction policy, not evidence that the unified CLI, rigs, speech backends or end-to-end production tests are complete. Resume verified work rather than restarting phases unnecessarily.

## Resume at Phase 2

1. Read [workstation.json](../config/workstation.json) and the [software inventory](software-inventory.md). Recheck free space and tool identities from the Windows PowerShell 7 environment.
2. Confirm the Blender 4.5.18 LTS package URL and vendor hash. Prefer a side-by-side portable copy if the exact WinGet patch is unavailable or installation would replace an existing Blender.
3. Pin `@playwright/cli@0.1.27` project-locally and inspect the lockfile delta. Keep the current HyperFrames pin during initial validation.
4. Implement the setup scripts and verify them on the already provisioned workstation. Pass explicit `HYPERFRAMES_FFMPEG_PATH` and `HYPERFRAMES_FFPROBE_PATH` in the local runner. Capture the first Blender and HyperFrames workload evidence before expanding scope.
5. Use the observed **Quadro M4000, compute capability 5.2**, and **SSE4.2 CPU without AVX** as the compatibility targets for every later install and benchmark.

## Phase 2 execution update

2026-12-29T14:09:50.3349504+08:00 — automated core verified; manual desktop verification pending. Automated evidence is in reports/phase-2/. The Resume at Phase 2 instructions above are retained as the original handoff; use the Phase 2 report for current status. Do not repeat installations already verified. Manual acceptance remains outstanding. This task did not start later-phase work; concurrent policy edits were preserved.


## Reviewed production skill expansion

2026-12-29T15:24:53.1357141+08:00 — 54 new project-local guides installed and verified, with all 25 prior skill entries preserved. See [production-skills.md](production-skills.md) for the full catalog, sources, compatibility adaptations and optional runtime prerequisites. This does not complete pending desktop checks, speech runtimes or the remaining production implementation phases.

