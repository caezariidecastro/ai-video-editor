#requires -Version 7.0
[CmdletBinding()]param()
$ErrorActionPreference='Stop'
$studio=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$record="$studio/reports/skills-install/20261229"
$python='C:/Users/Admin/AppData/Local/Programs/Python/Python311/python.exe'
& $python -B "$PSScriptRoot/validate-production-skills.py" > "$record/validation-console.json"
if($LASTEXITCODE -ne 0){throw 'Validation must pass before publishing the skill inventory'}
$validation=Get-Content "$record/validation.json" -Raw | ConvertFrom-Json
$checks=Get-Content "$record/checks.json" -Raw | ConvertFrom-Json
$install=Get-Content "$record/install-latest.json" -Raw | ConvertFrom-Json
$lock=Get-Content "$studio/config/production-skills.lock.json" -Raw | ConvertFrom-Json
$repos=Get-Content "$record/repositories.json" -Raw | ConvertFrom-Json
if($checks.failed -ne 0 -or $install.failed -ne 0 -or $install.installedThisRun -ne 0){throw 'Checks and second-installer evidence must pass'}
$verifiedAt=Get-Date -Format o
$backup="$record/document-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
New-Item -ItemType Directory -Force $backup | Out-Null
Copy-Item "$studio/AGENTS.md","$studio/documentation/software-inventory.md","$studio/documentation/remaining-work.md" $backup
$lines=@('# BytesStudio production skill library','',"Installed and checked $verifiedAt.",'',
"**54 new project-local skills installed; $($validation.totalDiscoveredSkills) discoverable skill entries total.** All $($validation.previousSkills) pre-existing skills and their supporting files were preserved. The separate pre-existing HyperFrames documentation resources were also retained.",'',
'The user authorized research and installation of relevant production skills. The install used the official Codex skill-installer helper with exact source commits, staged source identity checks and documented local compatibility adaptations. No application upgrade, npm change, Python package installation, model download, API call, MCP activation, desktop capture, recording, streaming or profile change was performed.','',
'## Added capabilities','',
'| Area | Added | Coverage |','| --- | --- | --- |',
'| Blender | 24 | Modeling, characters/props/environments, materials/UV/textures, lighting/look development, rendering, animation, rigging, cameras, compositing, geometry nodes, scene assembly, asset optimization/export and QA |',
'| Official GSAP | 4 | Plugins, ScrollTrigger, React and other framework integration |',
'| Three.js | 10 | Asset pipelines, audio playback, exporters, interaction, labels, loaders, performance, postprocessing, shaders and textures |',
'| FFmpeg | 1 | Native command recipes and flag/filter reference for the existing verified binary |',
'| Browser and desktop QA | 2 | Microsoft Playwright CLI guide and OpenAI screenshot guide |',
'| Transcription | 1 | Optional OpenAI transcription/diarization guide and offline dry-run helper |',
'| Desktop applications | 5 | CLI-Anything guides for Audacity, Inkscape, Kdenlive, Krita and OBS |',
'| Video post-production | 7 | Audio mixing, captions, platform exports, QA, thumbnails, vertical shorts and screen-demo workflows |','',
'## Source research','',
'Publisher ownership, source license files, repository history and current GitHub adoption were checked. Official publishers were preferred where available. Blender/Three.js and desktop collections are community projects, not endorsements by the application vendors. Popularity is supporting evidence, not a security guarantee. Smaller native FFmpeg and post-production collections were inspected as complementary guides.','',
'| Source | GitHub stars observed | Pinned commit |','| --- | --- | --- |')
foreach($group in $lock.skills | Group-Object repository){
    $repo=$repos | Where-Object repository -eq $group.Name
    $lines+="| [$($group.Name)](https://github.com/$($group.Name)) | $($repo.stars) | ``$($group.Group[0].commit)`` |"
}
$lines+=@('','The existing HyperFrames, core GSAP/Three.js, ImageGen, Sound, Canva and Figma guidance was retained. No duplicate global skill installation was made. Additional Sharp/Puppeteer/VLC candidates were researched; no further standalone guide was selected over the already available native/browser/media workflows.','',
'## Compatibility and runtime boundaries','',
'- Blender guides are knowledge/playbook additions. Their upstream MCP examples are adapted to reviewed local bpy execution on Blender 4.5.18; no Blender MCP server or add-on was installed. EEVEE is verified; Cycles CPU/CUDA remain unverified. Legacy EEVEE names must be checked against installed RNA before use.',
'- The five CLI-Anything guides are installed, but their Python harness packages are not installed or tested. The installed desktop applications remain unchanged. These guides do not close the five pending manual desktop acceptance checks.',
'- Transcription has only been checked with --dry-run. Live use requires the OpenAI SDK, relevant credentials and authorization for any paid call/private upload. No credential value was read or saved for this installation.',
'- React/Vue/Svelte and optional gltf-transform examples are conditional. No framework, optimizer or physics runtime was installed. Three.js WebGL2 remains the workstation baseline; WebGPU snippets are not a compatibility claim.',
'- Native FFmpeg recipes use the existing 8.0.1 binaries, one job at a time, verified 8-bit encoders and independent probing/decode/frame QA. Platform limits must be rechecked before a real platform delivery.',
'- Screen-demo and screenshot guides are installed for future authorized tasks. No actual desktop, microphone or camera was captured.',
'- Root instructions, provider choices, credential handling, sandbox/approval controls and authorization boundaries take precedence over upstream examples.','',
'## Documented local adaptations','',
'Every new skill has _bytesstudio-source.json recording its source commit, upstream SKILL.md SHA256, installed SKILL.md SHA256 and changes. The installation added compatibility notes rather than rewriting existing skills. Specific fixes include:',
'',
'- Screenshot Windows examples use PowerShell 7 without an execution-policy bypass. The helper no longer assigns the read-only HOME variable.',
'- Export and video-QA helpers resolve absolute verified FFmpeg/FFprobe paths. The exporter refuses existing output files instead of overwriting them.',
'- Obvious copied desktop-guide examples were corrected: Audacity PDF output became WAV, Kdenlive PDF/render became MLT XML export, and Inkscape project-info became document-info. Harness execution remains unverified.',
'- Blender shared publisher references were included; all references detected in the added skill entrypoints resolve.','',
'## Validation','',
"All six checks passed. Existing skill files preserved: $($validation.preservedExistingFiles). Protected package.json, package-lock.json, activate.ps1, workstation.json and storage.json hashes remained unchanged. Second installer run installed zero skills and changed no installed skill file hashes.",'',
'The checks covered source provenance/frontmatter/reference files, Python syntax, PowerShell parsing, read-only video QA of the completed 1080p24 sample, export dry-run and transcription offline dry-run. The intentional absence of audio in the visual sample is reported as an expected QA warning, not a missing required soundtrack. No new render was run.','',
'Evidence: reports/skills-install/20261229/validation.json, checks.json, install-latest.json, source metadata/archives and review records. The complete per-file manifest is config/production-skills.lock.json. Official-installer logs are under logs/setup/skills/.','',
'## Complete list of additions','', '| Skill | Source | Runtime notes |','| --- | --- | --- |')
foreach($skill in $lock.skills){
    $notes=if($skill.conditions.Count){$skill.conditions -join '; '}else{'Guide available; use verified local tools'}
    $lines+="| ``$($skill.name)`` | [$($skill.repository)]($($skill.sourceUrl)) | $notes |"
}
$lines+=@('','## Recheck','', '```powershell',
'pwsh -NoProfile -File C:\BytesStudio\scripts\setup\install-production-skills.ps1 -CheckOnly',
'pwsh -NoProfile -File C:\BytesStudio\scripts\setup\check-production-skills.ps1',
'```','',
'The guides will be available for discovery on the next user turn. Load only those relevant to the active task. Installing these guides does not mark unfinished workstation phases, desktop workflows or production pipelines complete.')
$lines | Set-Content "$studio/documentation/production-skills.md"
$agentPath="$studio/AGENTS.md"
$agentText=Get-Content $agentPath -Raw
if($agentText -notmatch '## Reviewed production skill library'){
    @'

## Reviewed production skill library

The project-local skill catalog is documented in [production-skills.md](documentation/production-skills.md), with source revisions and file hashes in [production-skills.lock.json](config/production-skills.lock.json). Select and read only the skills relevant to the task. Keep the existing HyperFrames workflow as the primary SVG/HTML compositor and use the exact installed CLI/library pins.

The Blender community guides provide modeling, rigging, animation, camera, material and QA knowledge. Adapt their MCP transport examples to reviewed local bpy on Blender 4.5.18; do not install or activate a Blender MCP server implicitly. Verify installed API/RNA names before applying legacy or newer-version examples. Keep the workstation's 24 FPS project defaults, two Blender threads, one render job and one browser worker. EEVEE is verified; Cycles CPU/CUDA remain separately unverified.

Skill installation alone does not install CLI-Anything harnesses, speech SDKs/models, optional framework packages or external services, and does not complete pending desktop acceptance checks. Use the existing native applications first. Review any later runtime installation separately for compatibility and scope. Do not use floating npx installs, replace the pinned browser, alter existing profiles, begin recording/streaming or spend API credits merely because an example says to do so. Preserve the existing credential, provider, publishing, privacy and approval rules. Always validate rendered outputs independently.
'@ | Add-Content $agentPath
}
foreach($file in 'software-inventory.md','remaining-work.md'){
    $path="$studio/documentation/$file";$text=Get-Content $path -Raw
    if($text -notmatch '## Reviewed production skill expansion'){
        "`n## Reviewed production skill expansion`n`n$verifiedAt — 54 new project-local guides installed and verified, with all 25 prior skill entries preserved. See [production-skills.md](production-skills.md) for the full catalog, sources, compatibility adaptations and optional runtime prerequisites. This does not complete pending desktop checks, speech runtimes or the remaining production implementation phases.`n" | Add-Content $path
    }
}
$summary=[ordered]@{timestamp=$verifiedAt;newSkills=54;previousSkills=$validation.previousSkills;totalSkills=$validation.totalDiscoveredSkills;validationFailed=$checks.failed;reinstallCount=$install.installedThisRun;protectedFilesUnchanged=$validation.protectedFiles;documentation='documentation/production-skills.md';manifest='config/production-skills.lock.json';available='next user turn'}
$summary | ConvertTo-Json -Depth 10 | Set-Content "$record/completion.json"
Write-Host "Complete: 54 new skills; $($validation.totalDiscoveredSkills) total; all checks passed; second installer was a no-op."
