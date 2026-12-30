# Cinematography skills for three production modes

Reviewed on 29 December 2026. GitHub stars below are repository counts observed through the public API; they are not ratings of an individual skill. Selection favors the highest-star direct match within the reviewed candidates and preserves the installed production stack. This is a targeted comparison, not an exhaustive claim about all GitHub repositories.

| Production mode | Project skill | Source and observed stars | Installation |
| --- | --- | --- | --- |
| Flat 2D / SVG / Canvas | `huashu-art-motion` | [alchaincyf/huashu-art-motion](https://github.com/alchaincyf/huashu-art-motion), 9,257 stars | Added at `c55891be984aed48fa687809f2e3859382e2cf8d` |
| 2D characters in a 3D environment | `cartoon-3d-short` | [mromidev/claude-animated-shorts](https://github.com/mromidev/claude-animated-shorts), 7,991 stars | Added at `e3b817b6afc6cd413466d43f11ba31209e034bbf` |
| Full 3D | `camera-cinematography` | [arjun988/blender-skills](https://github.com/arjun988/blender-skills), 10,171 stars | Existing verified guide retained at `7738b6a02d974a4c6c40ae071ac9e5976b104f26` |

All three sources use MIT licensing. Original license files remain with the installed sources. The two additions include their upstream references and templates plus an English `references/bytesstudio-cinematography.md` adapter. Existing skills, package pins and workstation configuration are preserved. The project catalog grows from 85 to 87 skills after successful installation.

## How to select a guide

For flat 2D, read `huashu-art-motion` and its local adapter first. It covers shot tables, composition, focal points, motivated pans and pushes, readable holds, transitions, screen direction and a deterministic SVG/Canvas camera. Its upstream camera-language and shot-table references are in Chinese; the local adapter explains the route in English. Keep the requested visual style and use the installed HyperFrames/GSAP stack.

For 2D characters in 3D, read `cartoon-3d-short` and its local adapter first. It covers foot-anchored character cards, upright billboarding, world scale, perspective cameras, parallax, occlusion, contact shadows, shot continuity and limits on viewing a flat character from different angles. The upstream example uses Three.js with Remotion; use its camera/staging knowledge through our existing HyperFrames/Three.js integration. Its Remotion composition is not a tested drop-in project here.

For full 3D, retain `camera-cinematography` alongside the installed lighting, animation and rendering guides. It covers lens/FOV choice, shot size, framing, camera/target rigs, dolly/orbit/crane moves and focus. Use reviewed local bpy on Blender 4.5.18 and the verified EEVEE route; the guide's MCP transport and Cycles/CUDA examples remain conditional.

All modes use the actual brief and root production workflow. Default to 24 FPS, a 960x540 preview, the project's selected final aspect ratio, one worker and one rendering job. Fixed upstream 30 FPS/2K/vertical settings, model-identity gates, reference-project rules, obligatory delegation and approval stops do not replace the user's instructions. Intentional holds are valid; constant camera creep is not a general requirement.

## Compared alternatives

| Repository | Observed stars | Decision |
| --- | ---: | --- |
| [openfilm/openfilm](https://github.com/openfilm/openfilm) | 11,640 | Broader video-agent/editor platform; not a direct cinematography specialist and not selected to replace the pinned stack |
| [iart-ai/motion-skills](https://github.com/iart-ai/motion-skills) | 3,873 | Lower-star motion collection overlapping installed motion-direction guides |
| [cth9191/animate](https://github.com/cth9191/animate) | 3,185 | Lower-star 2D alternative |
| [Moh4696/cinematic-skill](https://github.com/Moh4696/cinematic-skill) | 2,407 | Lower-star continuous-camera documentary alternative with a separate Skia/Python framework |
| [michaelheina/threejs-cinematic-skill-for-agents](https://github.com/michaelheina/threejs-cinematic-skill-for-agents) | 466 | Lower-star browser 3D alternative; the existing higher-star Blender camera guide already covers full 3D |
| [buildwithhanif/claude-animation-skill](https://github.com/buildwithhanif/claude-animation-skill) | 242 | Lower-star hand-drawn 2D alternative with a separate native Canvas runtime |

## Evidence and verification

The installation uses the official installed skill-installer helper with exact commit references and stages source files for comparison before copying them into `.agents/skills`. The two archives contain 620 source files and no audio/video media files. Upstream scripts were statically inspected for process/network/configuration/cleanup behavior and their Python files were parsed without execution. They remain reference helpers, not activated workstation services.

- Source comparison and selection: `reports/skills-install/20261229-cinematography/research.json`.
- Source behavior inventory: `reports/skills-install/20261229-cinematography/source-audit.json`.
- Pre-install file snapshot: `reports/skills-install/20261229-cinematography/before.json`.
- Pinned commits, archive checksums and per-file installed hashes: `config/cinematography-skills.lock.json`.
- Installation/preservation results: `reports/skills-install/20261229-cinematography/validation.json`.
- Repeat-run results: `reports/skills-install/20261229-cinematography/install-latest.json`.

Verification passed: discovery frontmatter, source and installed file hashes, and adapter links are valid; all 2,149 preexisting skill files and nine protected software/configuration records match their snapshots. The catalog contains 87 skills. The first run installed two guides; the second, executed from `C:\`, installed zero guides and reused the existing 3D camera skill. The actual outcomes are recorded in the JSON reports.

This installation does not render a film or establish production readiness for an untested renderer. No Remotion, alternate browser, Skia, speech model, Blender MCP server or new software runtime is installed. No sample video or soundtrack is changed. Visual-study images remain local references; create original stories, characters and shots. Sound remains the default for original music and effects, and protected music must not be reconstructed or fetched.

From any working directory, using PowerShell 7:

```powershell
& 'C:\BytesStudio\scripts\setup\install-cinematography-skills.ps1' -CheckOnly
& 'C:\BytesStudio\scripts\setup\install-cinematography-skills.ps1' # repeatable install; existing verified guides are reused
```

The new guides become discoverable on the next user turn.
