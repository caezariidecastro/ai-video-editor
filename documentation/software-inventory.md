# BytesStudio software inventory

Observed on 2026-12-29. Version output verifies that a CLI starts. Package metadata verifies install presence. The compatibility matrix records what still needs a production test.

| Component | Detected version | Status and evidence | Package or distribution |
| --- | --- | --- | --- |
| Git | 2.56.1.windows.2 | Installed and verified with `git --version` | `Git.Git` |
| Windows PowerShell | 5.1.26100.10248 | Installed and verified as the audit shell | Windows component |
| PowerShell 7 | 7.7.1 | Installed and verified in the native session | `Microsoft.PowerShell` or existing Store package |
| Visual Studio Code | 1.151.1 x64 | Installed and verified with `code --version` | `Microsoft.VisualStudioCode` |
| WinGet | 1.30.320 | Installed and verified in the native session | Microsoft Desktop App Installer |
| Node.js and npm | 26.15.1 LTS Lithium, npm 11.21.3 | Installed and verified with version commands and HyperFrames doctor | npm ships with `OpenJS.NodeJS.LTS` |
| Python | CPython 3.11.9 and uv-managed CPython 3.13.18 | Both interpreters ran in isolated mode. No project venvs were found in the workspace venv directory. | `Python.Python.3.11` and existing uv distribution |
| uv | 0.14.0 | Installed and verified with `uv --version` and `uv python list --only-installed --offline` | `astral-sh.uv` |
| Codex | 0.180.0 | Installed and verified with `codex --version`. The active Codex session was used for this work. | Existing OpenAI installation |
| HyperFrames | 0.10.81 | Installed and verified at CLI and doctor level. Browser rendering is untested. | Exact project npm pin |
| GSAP, Three.js | 3.15.1, 0.188.0 | Installed but untested in a fresh render. Lockfile records both versions. | Existing npm lockfile |
| Chrome, Edge | 159.0.8154.113, 159.0.4402.78 | Both detected from executable metadata. HyperFrames doctor accepted Chrome. | Existing browsers |
| FFmpeg, FFprobe | 8.0.1-full_build | Installed and verified via direct encode, probe and decode. Both are project-local. | Existing binaries. WinGet candidate `Gyan.FFmpeg`. |
| Blender | No installation found | Blocked by missing executable. Phase 2 target is 4.5.18 LTS. | `BlenderFoundation.Blender` if the LTS patch is available, or official portable ZIP |
| Kdenlive | 26.12.0 | Installed but untested. Found the executable and bundled KDE application metadata. | `KDE.Kdenlive` |
| Audacity | 4.0.2, build 263060742 | Installed but untested. Windows uninstall metadata. | `Audacity.Audacity` |
| Inkscape | 1.4.4 | Installed but untested. Windows uninstall metadata. | `Inkscape.Inkscape` |
| Krita | 5.3.5 x64 | Installed but untested. Windows uninstall metadata. | `KDE.Krita` |
| VLC | 3.0.24 | Installed but untested. Windows uninstall metadata. | `VideoLAN.VLC` |
| OBS Studio | 33.0.3 | Installed but untested. Windows uninstall metadata. | `OBSProject.OBSStudio` |
| Playwright CLI | No installation found | Blocked by missing `@playwright/cli` dependency and executable. | `@playwright/cli@0.1.27` project npm pin |
| Subtitle Edit, Rhubarb | No installation found | Blocked by missing binaries in the checked locations. | Publisher Windows releases |
| faster-whisper, CTranslate2, Kokoro, Torch, ONNX Runtime, rembg, PySceneDetect | No installation found | Absent from metadata for the two detected interpreters. Phase 2 and later use isolated environments. | Use the [compatibility matrix](compatibility-matrix.md) for candidate pins |

WinGet identifiers are catalog candidates for setup. Before applying a pin, check the exact ID, version, publisher and installer type with `winget show --id <ID> --exact --version <version> --source winget`. Installed versions and published versions are recorded separately. [Microsoft WinGet show reference](https://learn.microsoft.com/en-us/windows/package-manager/winget/show), [WinGet manifest repository](https://github.com/microsoft/winget-pkgs/tree/master/manifests).

The Python Launcher and uv report the same installed 3.11.9 interpreter. Use `py -3.11` or an explicitly selected uv interpreter in scripts. Python.org ended 3.11 Windows installers at 3.11.9 and now publishes security patches as source. Astral publishes managed 3.11 builds, including 3.11.18. Verify that version's Windows x64 artifact for the isolated project runtime and use the existing 3.13 runtime for tools that require it. Blender has its own embedded Python. [Python 3.11 release policy](https://www.python.org/downloads/release/python-31118/), [Astral distribution releases](https://github.com/astral-sh/python-build-standalone/releases).

## Existing workspace assets and configuration

- Root `package.json` pins HyperFrames. `package-lock.json` resolves GSAP and Three.js. The existing `animation-test/` project includes HTML, JavaScript, a prior MP4 and HyperFrames metadata. Its original sources belong to that project.
- `activate.ps1` adds the FFmpeg directory to the current PATH. HyperFrames 0.10.81 requires explicit binary paths when FFmpeg lives under the project.
- The existing [storage configuration](../config/storage.json) includes a shared archive path and its own preview and timeline defaults. [workstation.json](../config/workstation.json) preserves the audit's proposed presets. For new production defaults, follow [root AGENTS.md](../AGENTS.md): 960 x 540 preview, 1920 x 1080 final and 24 FPS where supported. A production must use its own fixed project frame rate; preserve existing approved timing and explicit project requirements without rewriting the historical configuration.
- The user skill catalog exposes `hyperframes`, `hyperframes-cli`, `hyperframes-registry`, `media-use`, `reverse-any-video` and `style-sampling`. Their metadata is present on disk. Discovery in the current session and local files establishes availability. Installer refresh and project scope verification belong to Phase 3.

## Phase 2 verified state

Updated 2026-12-29T14:09:50.3349504+08:00. This addendum supersedes missing/unverified Phase 1 inventory statuses above without changing the historical audit.

| Component | Version | Location | Verification |
| --- | --- | --- | --- |
| Blender | 4.5.18 LTS | `C:\BytesStudio\tools\blender\blender-4.5.18-windows-x64\blender.exe` | pass |
| @playwright/cli | 0.1.27 | `C:\BytesStudio/node_modules/@playwright/cli/playwright-cli.js` | verified |
| playwright | 1.67.0-alpha-2026-12-17 | `C:\BytesStudio/node_modules/playwright` | installed dependency; CLI version passed; standalone browser automation untested |
| playwright-core | 1.67.0-alpha-2026-12-17 | `C:\BytesStudio/node_modules/playwright-core` | installed dependency; CLI version passed; standalone browser automation untested |
| hyperframes | 0.10.81 | `C:\BytesStudio/node_modules/hyperframes/bin/hyperframes.mjs` | verified |
| gsap | 3.15.1 | `C:\BytesStudio/node_modules/gsap` | verified |
| three | 0.188.0 | `C:\BytesStudio/node_modules/three` | installed; fresh Three.js workload deferred to Phase 3 |
| FFmpeg | 8.0.1-full_build-www.gyan.dev | `C:\BytesStudio\tools\ffmpeg\ffmpeg-8.0.1-full_build\bin\ffmpeg.exe` | verified encode/probe/decode |
| FFprobe | 8.0.1-full_build-www.gyan.dev | `C:\BytesStudio\tools\ffmpeg\ffmpeg-8.0.1-full_build\bin\ffprobe.exe` | verified encode/probe/decode |
| PowerShell | 7.7.1 | `C:\Program Files\WindowsApps\Microsoft.PowerShell_7.7.1.0_x64__8wekyb3d8bbwe\pwsh.exe` | version/launch verified |
| VSCode | 1.151.1 | `C:\Users\Admin\AppData\Local/Programs/Microsoft VS Code/Code.exe` | version/launch verified |
| Git | 2.56.1.windows.2 | `C:/Program Files/Git/cmd/git.exe` | version/launch verified |
| Node | 26.15.1 | `C:/Program Files/nodejs/node.exe` | version/launch verified |
| uv | 0.14.0 | `C:\Users\Admin\AppData\Local\Microsoft\WinGet\Packages\astral-sh.uv_Microsoft.Winget.Source_8wekyb3d8bbwe\uv.exe` | version/launch verified |
| Codex | 0.180.0 | `C:\Users\Admin\AppData\Local/Programs/OpenAI/Codex/bin/codex.exe` | version/launch verified |
| npm | 11.21.3 | `C:/Program Files/nodejs/node_modules/npm/bin/npm-cli.js` | version/launch verified |
| Python | 3.11.9 | `C:/Users/Admin/AppData/Local/Programs/Python/Python311/python.exe` | version/launch verified |
| Kdenlive | 26.12.0 | `C:\Users\Admin\AppData\Local/Programs/Kdenlive/bin/kdenlive.exe` | bundled MLT render passed; editor roundtrip pending |
| Audacity | 4.0.2 | `C:/Program Files/Audacity 4/bin/Audacity4.exe` | pending manual workflow |
| Inkscape | 1.4.4 | `C:/Program Files/Inkscape/bin/inkscape.exe` | SVG-to-PNG export passed |
| Krita | 5.3.5 (git 1706bc8) | `C:/Program Files/Krita (x64)/bin/krita.exe` | pending manual workflow |
| OBS | 33.0.3 | `C:/Program Files/obs-studio/bin/64bit/obs64.exe` | pending manual workflow |
| VLC | 3,0,24,0 | `C:/Program Files/VideoLAN/VLC/vlc.exe` | synthetic WAV decode/export passed; interactive video playback untested |
| HyperFrames browser (existing Chrome) | 159.0.8154.113 | `C:\Program Files\Google\Chrome\Application\chrome.exe` | browser check and 3 s render passed |

Vendor integrity and executable hashes: config/dependencies.lock.json. Desktop discovery alone is not a completed production workflow. Full evidence and manual instructions: [phase-2-report.md](phase-2-report.md).

## Reviewed production skill expansion

2026-12-29T15:24:53.1357141+08:00 — 54 new project-local guides installed and verified, with all 25 prior skill entries preserved. See [production-skills.md](production-skills.md) for the full catalog, sources, compatibility adaptations and optional runtime prerequisites. This does not complete pending desktop checks, speech runtimes or the remaining production implementation phases.

