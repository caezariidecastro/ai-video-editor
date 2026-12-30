# BytesStudio production skill library

The [character acting and voiceover extension](character-animation-and-voiceover-research.md#installed-skills) adds voice direction, dialogue acting, rig and contact checks, and facial acting with lip sync.

Installed and checked 2026-12-29T15:24:53.1357141+08:00.

**54 new project-local skills installed; 79 discoverable skill entries total.** All 25 pre-existing skills and their supporting files were preserved. The separate pre-existing HyperFrames documentation resources were also retained.

The user authorized research and installation of relevant production skills. The install used the official Codex skill-installer helper with exact source commits, staged source identity checks and documented local compatibility adaptations. No application upgrade, npm change, Python package installation, model download, API call, MCP activation, desktop capture, recording, streaming or profile change was performed.

## Added capabilities

| Area | Added | Coverage |
| --- | --- | --- |
| Blender | 24 | Modeling, characters/props/environments, materials/UV/textures, lighting/look development, rendering, animation, rigging, cameras, compositing, geometry nodes, scene assembly, asset optimization/export and QA |
| Official GSAP | 4 | Plugins, ScrollTrigger, React and other framework integration |
| Three.js | 10 | Asset pipelines, audio playback, exporters, interaction, labels, loaders, performance, postprocessing, shaders and textures |
| FFmpeg | 1 | Native command recipes and flag/filter reference for the existing verified binary |
| Browser and desktop QA | 2 | Microsoft Playwright CLI guide and OpenAI screenshot guide |
| Transcription | 1 | Optional OpenAI transcription/diarization guide and offline dry-run helper |
| Desktop applications | 5 | CLI-Anything guides for Audacity, Inkscape, Kdenlive, Krita and OBS |
| Video post-production | 7 | Audio mixing, captions, platform exports, QA, thumbnails, vertical shorts and screen-demo workflows |

## Source research

Publisher ownership, source license files, repository history and current GitHub adoption were checked. Official publishers were preferred where available. Blender/Three.js and desktop collections are community projects, not endorsements by the application vendors. Popularity is supporting evidence, not a security guarantee. Smaller native FFmpeg and post-production collections were inspected as complementary guides.

| Source | GitHub stars observed | Pinned commit |
| --- | --- | --- |
| [arjun988/blender-skills](https://github.com/arjun988/blender-skills) | 10158 | `7738b6a02d974a4c6c40ae071ac9e5976b104f26` |
| [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills) | 5821 | `9dd1234d3a3bbc23be6d0d46bce63c2962b940c6` |
| [greensock/gsap-skills](https://github.com/greensock/gsap-skills) | 20622 | `aed9cfd3277740755f6bfc1155c7aa645403b760` |
| [HKUDS/CLI-Anything](https://github.com/HKUDS/CLI-Anything) | 76339 | `34f519533bc175d2fe287ab8316b0dd99bb9cc43` |
| [iamaanahmad/agents-video-editing-skills](https://github.com/iamaanahmad/agents-video-editing-skills) | 62 | `263d96de152fb725e8e01b4c7d44ee4f02a0b8a7` |
| [microsoft/playwright-cli](https://github.com/microsoft/playwright-cli) | 16266 | `030f1f2d2e9462631507ec8a4957d79d5f9ae5c5` |
| [n0an/ffmpeg-skill](https://github.com/n0an/ffmpeg-skill) | 26 | `452914a187c31964b42130ce4a0ba409ef64bd45` |
| [openai/skills](https://github.com/openai/skills) | 30877 | `49f948faa9258a0c61caceaf225e179651397431` |

The existing HyperFrames, core GSAP/Three.js, ImageGen, Sound, Canva and Figma guidance was retained. No duplicate global skill installation was made. Additional Sharp/Puppeteer/VLC candidates were researched; no further standalone guide was selected over the already available native/browser/media workflows.

## Compatibility and runtime boundaries

- Blender guides are knowledge/playbook additions. Their upstream MCP examples are adapted to reviewed local bpy execution on Blender 4.5.18; no Blender MCP server or add-on was installed. EEVEE is verified; Cycles CPU/CUDA remain unverified. Legacy EEVEE names must be checked against installed RNA before use.
- The five CLI-Anything guides are installed, but their Python harness packages are not installed or tested. The installed desktop applications remain unchanged. These guides do not close the five pending manual desktop acceptance checks.
- Transcription has only been checked with --dry-run. Live use requires the OpenAI SDK, relevant credentials and authorization for any paid call/private upload. No credential value was read or saved for this installation.
- React/Vue/Svelte and optional gltf-transform examples are conditional. No framework, optimizer or physics runtime was installed. Three.js WebGL2 remains the workstation baseline; WebGPU snippets are not a compatibility claim.
- Native FFmpeg recipes use the existing 8.0.1 binaries, one job at a time, verified 8-bit encoders and independent probing/decode/frame QA. Platform limits must be rechecked before a real platform delivery.
- Screen-demo and screenshot guides are installed for future authorized tasks. No actual desktop, microphone or camera was captured.
- Root instructions, provider choices, credential handling, sandbox/approval controls and authorization boundaries take precedence over upstream examples.

## Documented local adaptations

Every new skill has _bytesstudio-source.json recording its source commit, upstream SKILL.md SHA256, installed SKILL.md SHA256 and changes. The installation added compatibility notes rather than rewriting existing skills. Specific fixes include:

- Screenshot Windows examples use PowerShell 7 without an execution-policy bypass. The helper no longer assigns the read-only HOME variable.
- Export and video-QA helpers resolve absolute verified FFmpeg/FFprobe paths. The exporter refuses existing output files instead of overwriting them.
- Obvious copied desktop-guide examples were corrected: Audacity PDF output became WAV, Kdenlive PDF/render became MLT XML export, and Inkscape project-info became document-info. Harness execution remains unverified.
- Blender shared publisher references were included; all references detected in the added skill entrypoints resolve.

## Validation

All six checks passed. Existing skill files preserved: 1874. Protected package.json, package-lock.json, activate.ps1, workstation.json and storage.json hashes remained unchanged. Second installer run installed zero skills and changed no installed skill file hashes.

The checks covered source provenance/frontmatter/reference files, Python syntax, PowerShell parsing, read-only video QA of the completed 1080p24 sample, export dry-run and transcription offline dry-run. The intentional absence of audio in the visual sample is reported as an expected QA warning, not a missing required soundtrack. No new render was run.

Evidence: reports/skills-install/20261229/validation.json, checks.json, install-latest.json, source metadata/archives and review records. The complete per-file manifest is config/production-skills.lock.json. Official-installer logs are under logs/setup/skills/.

## Complete list of additions

| Skill | Source | Runtime notes |
| --- | --- | --- |
| `gsap-plugins` | [greensock/gsap-skills](https://github.com/greensock/gsap-skills/tree/aed9cfd3277740755f6bfc1155c7aa645403b760/skills/gsap-plugins) | Guide available; use verified local tools |
| `gsap-scrolltrigger` | [greensock/gsap-skills](https://github.com/greensock/gsap-skills/tree/aed9cfd3277740755f6bfc1155c7aa645403b760/skills/gsap-scrolltrigger) | Guide available; use verified local tools |
| `gsap-react` | [greensock/gsap-skills](https://github.com/greensock/gsap-skills/tree/aed9cfd3277740755f6bfc1155c7aa645403b760/skills/gsap-react) | Framework-specific examples apply only to projects using that framework; no React/Vue/Svelte dependency installed |
| `gsap-frameworks` | [greensock/gsap-skills](https://github.com/greensock/gsap-skills/tree/aed9cfd3277740755f6bfc1155c7aa645403b760/skills/gsap-frameworks) | Framework-specific examples apply only to projects using that framework; no React/Vue/Svelte dependency installed |
| `threejs-asset-pipeline` | [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6/skills/threejs-asset-pipeline) | gltf-transform optional CLI not installed; use only after separate runtime review |
| `threejs-audio` | [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6/skills/threejs-audio) | Guide available; use verified local tools |
| `threejs-exporters` | [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6/skills/threejs-exporters) | Guide available; use verified local tools |
| `threejs-interaction` | [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6/skills/threejs-interaction) | Guide available; use verified local tools |
| `threejs-labels` | [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6/skills/threejs-labels) | Guide available; use verified local tools |
| `threejs-loaders` | [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6/skills/threejs-loaders) | Guide available; use verified local tools |
| `threejs-performance` | [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6/skills/threejs-performance) | Guide available; use verified local tools |
| `threejs-postprocessing` | [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6/skills/threejs-postprocessing) | Guide available; use verified local tools |
| `threejs-shaders` | [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6/skills/threejs-shaders) | Guide available; use verified local tools |
| `threejs-textures` | [cloudai-x/threejs-skills](https://github.com/cloudai-x/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6/skills/threejs-textures) | Guide available; use verified local tools |
| `blender-modeler` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/blender-modeler) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `hard-surface` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/hard-surface) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `prop-artist` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/prop-artist) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `environment-artist` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/environment-artist) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `character-artist` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/character-artist) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `sculpting` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/sculpting) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `retopology` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/retopology) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `uv-workflow` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/uv-workflow) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `materials` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/materials) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `texture-workflow` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/texture-workflow) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `lighting` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/lighting) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `rendering` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/rendering) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `lookdev` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/lookdev) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `asset-optimization` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/asset-optimization) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `export-pipeline` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/export-pipeline) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `qa-review` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/qa-review) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `realistic-style` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/realistic-style) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `stylized-style` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/stylized-style) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `animation` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/animation) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `rigging` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/rigging) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `camera-cinematography` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/camera-cinematography) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `compositing` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/compositing) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `geometry-nodes` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/geometry-nodes) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `scene-assembly` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills/tree/7738b6a02d974a4c6c40ae071ac9e5976b104f26/.claude/skills/scene-assembly) | MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed; Legacy EEVEE settings require API inspection before use |
| `playwright-cli` | [microsoft/playwright-cli](https://github.com/microsoft/playwright-cli/tree/030f1f2d2e9462631507ec8a4957d79d5f9ae5c5/skills/playwright-cli) | Guide available; use verified local tools |
| `screenshot` | [openai/skills](https://github.com/openai/skills/tree/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/screenshot) | Guide available; use verified local tools |
| `transcribe` | [openai/skills](https://github.com/openai/skills/tree/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/transcribe) | Optional OpenAI API workflow; SDK/key and authorization for paid use/private upload required before use; no API called |
| `cli-anything-audacity` | [HKUDS/CLI-Anything](https://github.com/HKUDS/CLI-Anything/tree/34f519533bc175d2fe287ab8316b0dd99bb9cc43/skills/cli-anything-audacity) | Additional cli-anything Python harness not installed or activated; native desktop applications unchanged |
| `cli-anything-inkscape` | [HKUDS/CLI-Anything](https://github.com/HKUDS/CLI-Anything/tree/34f519533bc175d2fe287ab8316b0dd99bb9cc43/skills/cli-anything-inkscape) | Additional cli-anything Python harness not installed or activated; native desktop applications unchanged |
| `cli-anything-kdenlive` | [HKUDS/CLI-Anything](https://github.com/HKUDS/CLI-Anything/tree/34f519533bc175d2fe287ab8316b0dd99bb9cc43/skills/cli-anything-kdenlive) | Additional cli-anything Python harness not installed or activated; native desktop applications unchanged |
| `cli-anything-krita` | [HKUDS/CLI-Anything](https://github.com/HKUDS/CLI-Anything/tree/34f519533bc175d2fe287ab8316b0dd99bb9cc43/skills/cli-anything-krita) | Additional cli-anything Python harness not installed or activated; native desktop applications unchanged |
| `cli-anything-obs-studio` | [HKUDS/CLI-Anything](https://github.com/HKUDS/CLI-Anything/tree/34f519533bc175d2fe287ab8316b0dd99bb9cc43/skills/cli-anything-obs-studio) | Additional cli-anything Python harness not installed or activated; native desktop applications unchanged |
| `audio-mixing` | [iamaanahmad/agents-video-editing-skills](https://github.com/iamaanahmad/agents-video-editing-skills/tree/263d96de152fb725e8e01b4c7d44ee4f02a0b8a7/skills/audio-mixing) | Guide available; use verified local tools |
| `captions-subtitles` | [iamaanahmad/agents-video-editing-skills](https://github.com/iamaanahmad/agents-video-editing-skills/tree/263d96de152fb725e8e01b4c7d44ee4f02a0b8a7/skills/captions-subtitles) | Guide available; use verified local tools |
| `platform-export` | [iamaanahmad/agents-video-editing-skills](https://github.com/iamaanahmad/agents-video-editing-skills/tree/263d96de152fb725e8e01b4c7d44ee4f02a0b8a7/skills/platform-export) | Guide available; use verified local tools |
| `video-qa` | [iamaanahmad/agents-video-editing-skills](https://github.com/iamaanahmad/agents-video-editing-skills/tree/263d96de152fb725e8e01b4c7d44ee4f02a0b8a7/skills/video-qa) | Guide available; use verified local tools |
| `thumbnails` | [iamaanahmad/agents-video-editing-skills](https://github.com/iamaanahmad/agents-video-editing-skills/tree/263d96de152fb725e8e01b4c7d44ee4f02a0b8a7/skills/thumbnails) | Guide available; use verified local tools |
| `vertical-shorts` | [iamaanahmad/agents-video-editing-skills](https://github.com/iamaanahmad/agents-video-editing-skills/tree/263d96de152fb725e8e01b4c7d44ee4f02a0b8a7/skills/vertical-shorts) | Guide available; use verified local tools |
| `screen-recording-demos` | [iamaanahmad/agents-video-editing-skills](https://github.com/iamaanahmad/agents-video-editing-skills/tree/263d96de152fb725e8e01b4c7d44ee4f02a0b8a7/skills/screen-recording-demos) | Guide available; use verified local tools |
| `ffmpeg` | [n0an/ffmpeg-skill](https://github.com/n0an/ffmpeg-skill/tree/452914a187c31964b42130ce4a0ba409ef64bd45/ffmpeg) | Guide available; use verified local tools |

## Recheck

```powershell
pwsh -NoProfile -File C:\BytesStudio\scripts\setup\install-production-skills.ps1 -CheckOnly
pwsh -NoProfile -File C:\BytesStudio\scripts\setup\check-production-skills.ps1
```

The guides will be available for discovery on the next user turn. Load only those relevant to the active task. Installing these guides does not mark unfinished workstation phases, desktop workflows or production pipelines complete.

## Motion and audio extension

Six further guides were added for motion direction/effects, kinetic typography, music scoring and Foley. The catalog now contains 85 skills. See [motion-audio-skills.md](motion-audio-skills.md) and config/motion-audio-skills.lock.json. The 54-skill installation above remains a preserved historical batch.

## Cinematography extension

Two further guides cover flat 2D cinematography (`huashu-art-motion`) and 2D characters in a 3D world (`cartoon-3d-short`). The existing `camera-cinematography` guide covers full 3D and is preserved. The catalog now contains 87 skills after this addition. See [cinematography-skills.md](cinematography-skills.md), config/cinematography-skills.lock.json and the installation/preservation reports referenced there. Earlier batch totals remain historical records.

## Storytelling and current-content research extension

Four additions cover narrative craft (`storytelling`), opening lines (`viral-hooks`), recent cross-source research (`last30days`) and dated view/trend comparison (`content-performance-research`, an original local guide). The catalog now contains 91 skills after this addition. See [story-research-skills.md](story-research-skills.md), config/story-research-skills.lock.json and its installation reports for source revisions, preservation checks and source-access limitations. Earlier batch totals remain historical records.

## Video genre and theme extension

The 2026-12-30 extension adds the licensed `genre-craft` fiction supplement and
the original `video-genre-director` with ten video-family playbooks. See the
[usage and installation record](video-genre-skills.md),
[dated platform research](video-genres-research.md) and
[extension lock](../config/video-genre-skills.lock.json). These are instruction
guides, not new rendering engines or a measured global genre ranking. Existing
skill batches, tool pins and approval controls are preserved.
