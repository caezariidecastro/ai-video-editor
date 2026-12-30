# BytesStudio installation

## Workstation installer

From the repository folder, run:

```powershell
.\install.ps1
```

This opens a visible PowerShell window, installs missing recorded tools and keeps the window open for reviewing the result. It can be started from Windows PowerShell 5.1; missing PowerShell 7 is installed first through WinGet. Microsoft App Installer / WinGet must already be available. Installers can display their normal Windows elevation prompts. The launcher does not change execution policy, security settings, drivers or PowerShell profiles.

Use a shell whose existing execution policy permits local scripts. On the current workstation, PowerShell 7 successfully runs this entry point; Windows PowerShell 5.1 currently blocks scripts. The installer preserves both policies.

To inspect the workstation without installing, downloading or writing reports:

```powershell
.\install.ps1 -CheckOnly -NoNewWindow
```

Use `-NoNewWindow` without `-CheckOnly` to install in the current console, including for automation. The script resolves the repository from its own location, so it also works when called by absolute path from another directory. Exit codes are 0 for complete installation checks, 1 for failures, and 2 for missing tools during check-only. A missing PowerShell 7 prerequisite stops check-only before the remaining checks.

The package list is in [install-tools.json](../config/install-tools.json). Exact desktop and command-line versions come from [dependencies.lock.json](../config/dependencies.lock.json): PowerShell, Git, Node/npm, Python 3.11, uv, Codex, VS Code, Kdenlive, Audacity, Inkscape, Krita, OBS, VLC and the configured Chrome browser. Recorded uv-managed Python versions are restored separately. FFmpeg/FFprobe and Blender use pinned portable archives and executable SHA256 checks. Project npm dependencies, including HyperFrames, Playwright, GSAP and Three.js, use `package-lock.json` with lifecycle scripts and browser downloads disabled. Project skills are already included under `.agents/skills`; the installer does not fetch or update guides.

Existing desktop tools are reused and their file versions are reported alongside the requested versions. A file's presence establishes installation only; it does not establish workload compatibility. Missing WinGet versions cause a failure instead of selecting a newer release. Changed portable binaries, partial portable installations, different installed npm versions and populated but incomplete `node_modules` are preserved for a scoped repair. `npm ci` is used only when `node_modules` is absent or empty. Successful steps remain installed after a later failure; rerunning reuses them.

Installation results are saved after each step under `reports/install/`, with a timestamped progress log under `logs/setup/`. Both remain local. The installer does not change `workstation.json`, `storage.json`, the lockfiles, existing project sources or NAS data. It does not install optional AI runtimes, speech packages, models, GPU drivers or additional integrations. A completed install is separate from representative rendering and manual desktop acceptance tests; use the existing verification workflow below for those.

For rollback, review the per-step report and remove only a newly installed package through Windows Installed Apps or its supported uninstaller. Preserve projects and shared dependencies. Portable archives and staging files stay under the ignored cache folder; a portable installation must be removed or restored only after reviewing any later changes. No broad automatic uninstall or configuration reset is performed.

The command options follow the [Microsoft WinGet install reference](https://learn.microsoft.com/en-us/windows/package-manager/winget/install) and [PowerShell Start-Process reference](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/start-process). The FFmpeg archive identity comes from the [publisher's 8.0.1 release assets](https://github.com/GyanD/codexffmpeg/releases/expanded_assets/8.0.1); executable identities remain those recorded for this workstation.

## Existing Phase 2 core installer

Use the existing PowerShell 7.7.1. In PowerShell 7:

```powershell
pwsh -NoProfile -File C:\BytesStudio\scripts\setup\install.ps1 -CheckOnly
pwsh -NoProfile -File C:\BytesStudio\scripts\setup\install.ps1
. C:\BytesStudio\activate.ps1
```

The installer verifies the existing Phase 1 FFmpeg/FFprobe hashes, Blender vendor ZIP hash and installed executable identity, and exact Playwright/HyperFrames pins. It reuses valid installations. Only missing approved Blender 4.5.18 and Playwright CLI 0.1.27 may be installed. It refuses a partial Blender destination or changed identities rather than overwriting them. Check-only writes diagnostic logs, but does not install or download dependencies. Missing prerequisites are reported for review; verified Phase 1 tools are never automatically replaced.

Blender is portable under tools/blender/blender-4.5.18-windows-x64. The official checksum manifest and downloaded archive are kept under cache/downloads. The current official manifest and archive identity evidence are also under reports/phase-2. No CUDA or ML packages are part of this installation.

Playwright CLI is an exact local devDependency. npm registry metadata and the Microsoft repository v0.1.27 package were checked before installation. package.json, package-lock.json, activation, workstation config and existing Blender smoke script were backed up under reports/phase-2/backups/20261229-133609. The npm lock delta is in reports/phase-2/npm-lock-delta.json. Existing HyperFrames 0.10.81 and its configured Chrome are preserved. No global package or skill installs are performed.

activate.ps1 configures the current process only. It resolves local paths from its own directory, preserves storage.json, removes duplicate copies of its own FFmpeg PATH entry and leaves all other entries intact. Use -NoLocation to preserve the caller's working directory and -Quiet for scripts. NAS connectivity is optional; all verification artifacts stay local.

doctor.ps1 is read-only except for local logs/reports. verify.ps1 renders small original synthetic workloads and documents manual desktop checks. update.ps1 defaults to version queries only; -Apply -Component PlaywrightCli supports a repair to the existing approved 0.1.27 pin, with no unrestricted updates. benchmark.ps1 is a sequential lightweight baseline. Do not run rendering scripts concurrently.

Each setup script writes timestamped logs under logs/setup/ and JSON under reports/phase-2/. Exit codes: 0 passed, 1 failed, 2 incomplete/manual pending. See [phase-2-report.md](phase-2-report.md) and config/dependencies.lock.json for current evidence.

Rollback is local and selective: restore only the affected configuration/package files from the recorded backup after reviewing intervening user edits. A package rollback also requires restoring the corresponding package-lock and reconciling node_modules with the approved original lockfile; do not run an unrestricted update or delete unrelated applications. The original Blender installation was reused and was not replaced. No rollback or removal was needed during this phase.
