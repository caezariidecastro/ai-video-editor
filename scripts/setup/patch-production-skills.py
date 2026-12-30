"""Apply documented workstation adaptations to new staged instruction skills only."""
import ast, hashlib, json, re, sys, zipfile
from pathlib import Path
sys.stdout.reconfigure(encoding='utf-8')
root=Path(__file__).resolve().parents[2];record=root/'reports/skills-install/20261229'
plan=json.loads((record/'install-plan.json').read_text())
repos={r['repository']:r for r in json.loads((record/'repositories.json').read_text())}
stage=record/'staging'
def digest(data):return hashlib.sha256(data).hexdigest()
def note(text,addition):
    if text.startswith('---'):
        end=text.find('\n---',3)+4
        return text[:end]+'\n\n'+addition+'\n'+text[end:]
    raise ValueError('Missing skill frontmatter')

patched=[]
for item in plan['items']:
    folder=stage/item['name']
    if not folder.exists():continue
    for f in item['files']:
        p=folder/f['path']
        if not p.is_file() or digest(p.read_bytes())!=f['sha256']:
            raise ValueError('Staged upstream identity mismatch: '+str(p))
    md=folder/'SKILL.md';text=md.read_text(encoding='utf-8-sig');changes=[]
    addition='> **BytesStudio installation scope:** This is a project-local guide. Use the installed pinned tools and root AGENTS.md. Examples do not authorize software/model installation, paid API calls, private uploads, publishing, profile changes or recording. Adapt commands to PowerShell 7 and explicit verified executable paths. Keep one rendering job and one browser worker; verify outputs independently.'
    if item['repository']=='arjun988/blender-skills':
        addition+=' Blender recipes run through reviewed local bpy in Blender 4.5.18 LTS. The upstream MCP transport is unavailable and must not be installed or enabled implicitly. Use EEVEE first, two threads, 24 FPS, and inspect installed RNA/API names before using legacy EEVEE settings. Cycles CPU/CUDA remain unverified; do not select a GPU from the driver CUDA banner.'
    if item['repository']=='HKUDS/CLI-Anything':
        addition+=' The cli-anything harness is not installed. Treat its command examples as reference until a separate compatible runtime is reviewed and installed. Native desktop apps remain unchanged. This does not complete the pending manual desktop workflow checks.'
    if item['name']=='playwright-cli':
        addition+=' Run the existing local CLI via `& "C:/Program Files/nodejs/node.exe" "C:/BytesStudio/node_modules/@playwright/cli/playwright-cli.js" <arguments>`. Use existing Chrome and a separate test profile. Do not use floating npx installs or download/replace the HyperFrames browser.'
    if item['name']=='transcribe':
        addition+=' This optional API workflow needs an authorized request, relevant credentials loaded selectively from C:/Users/Admin/.config/.env, and the OpenAI SDK. Do not call the API merely to validate installation. The local CLI is `C:/BytesStudio/.agents/skills/transcribe/scripts/transcribe_diarize.py`; do not change CODEX_HOME. Local Whisper/Kokoro models were not installed.'
    if item['name'].startswith('threejs-'):
        addition+=' Prefer the existing Three.js 0.188.0 WebGL2 path; WebGPU/TSL snippets are conditional examples. Rendered animation must be driven by composition time rather than a live clock. Optional gltf-transform/React/physics runtimes are not provisioned by this installation.'
    if item['name']=='ffmpeg':
        addition+=' Use C:/BytesStudio/tools/ffmpeg/ffmpeg-8.0.1-full_build/bin/ffmpeg.exe and its matching ffprobe.exe. H.264 NVENC is the verified default; libx264 is the fallback. Do not adopt veryslow encoding by default on the two-core CPU. Execute reviewed native commands when a file is requested, then perform independent stream/decode/frame QA. Use local provided or synthetic media instead of sample download URLs.'
    if item['name']=='screenshot':
        text=text.replace('powershell -ExecutionPolicy Bypass','pwsh -NoProfile')
        changes.append('Windows examples use existing PowerShell 7 without execution-policy bypass')
        p=folder/'scripts/take_screenshot.ps1'
        p.write_text(re.sub(r'\$home\b','$screenshotUserRoot',p.read_text(encoding='utf-8')),encoding='utf-8')
        changes.append('Windows helper avoids assigning the read-only HOME automatic variable')
    if item['name']=='cli-anything-audacity':
        text=text.replace('export render output.pdf --overwrite','export render output.wav')
        changes.append('Corrected copied PDF export example to versioned WAV output without overwrite')
    if item['name']=='cli-anything-kdenlive':
        text=text.replace('export render output.pdf --overwrite','export xml output.mlt')
        changes.append('Replaced invalid PDF/render example with documented MLT XML export')
    if item['name']=='cli-anything-inkscape':
        text=text.replace('cli-anything-inkscape project info -p project.json','cli-anything-inkscape document info -p project.json')
        changes.append('Corrected document-info example command group')
    text=note(text,addition);md.write_text(text,encoding='utf-8')
    changes.insert(0,'Added project compatibility and authorization note; upstream version/transport defaults are conditional')
    if item['name'] in ('platform-export','video-qa'):
        filename='export_platforms.py' if item['name']=='platform-export' else 'probe.py'
        p=folder/'scripts'/filename;s=p.read_text(encoding='utf-8')
        s=s.replace('import argparse\n','import argparse\nimport os\n')
        tool='ffmpeg' if item['name']=='platform-export' else 'ffprobe'
        explicit=f'C:/BytesStudio/tools/ffmpeg/ffmpeg-8.0.1-full_build/bin/{tool}.exe'
        anchor='AAC = ' if tool=='ffmpeg' else 'def run_ffprobe('
        start=s.index(anchor)
        s=s[:start]+f'VERIFIED_TOOL = os.environ.get("HYPERFRAMES_{tool.upper()}_PATH", "{explicit}")\n\n'+s[start:]
        s=s.replace(f'["{tool}",','[VERIFIED_TOOL,').replace(f'shutil.which("{tool}") is None','not Path(VERIFIED_TOOL).is_file()')
        if tool=='ffmpeg':s=s.replace('"-stats", "-y",','"-stats", "-nostdin", "-n",')
        ast.parse(s);p.write_text(s,encoding='utf-8')
        changes.append('Bundled helper resolves explicit Phase 1 executable; exporter refuses overwriting existing files')
    # Preserve per-skill licenses; add the root license when the skill does not carry one.
    license_path=record/(item['repository'].replace('/','--')+'-LICENSE.txt')
    if license_path.exists() and not any(p.name.lower().startswith('license') for p in folder.iterdir()):
        (folder/'LICENSE.upstream.txt').write_bytes(license_path.read_bytes())
    provenance={**{k:item[k] for k in ('name','repository','path','commit','sourceUrl','upstreamSkillSha256','conditions')},'patches':changes,'installedSkillSha256':digest(md.read_bytes()),'scope':'C:/BytesStudio/.agents/skills'}
    (folder/'_bytesstudio-source.json').write_text(json.dumps(provenance,indent=2),encoding='utf-8')
    patched.append(provenance)
# The Blender guides reference their publisher's shared sibling references.
repo=repos['arjun988/blender-skills']
with zipfile.ZipFile(repo['archive']) as archive:
    top=archive.namelist()[0].split('/')[0]+'/'
    prefix=top+'.claude/skills/references/'
    for info in archive.infolist():
        if info.filename.startswith(prefix) and not info.is_dir():
            rel=info.filename.removeprefix(prefix)
            if '..' in Path(rel).parts:raise ValueError('Unsafe reference path')
            target=stage/'references'/rel;target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(archive.read(info))
(record/'patched-skills.json').write_text(json.dumps(patched,indent=2),encoding='utf-8')
print(f'Prepared {len(patched)} staged skills; upstream hashes verified before documented adaptations.')
