"""Review, adapt and verify pinned project-local cinematography guides."""
import argparse
import ast
import hashlib
import json
import re
import shutil
import sys
import zipfile
from datetime import datetime, timezone
from pathlib import Path, PurePosixPath

sys.stdout.reconfigure(encoding='utf-8')
ROOT = Path(__file__).resolve().parents[2]
RECORD = ROOT / 'reports/skills-install/20261229-cinematography'
BASE = ROOT / '.agents/skills'
RECORD.mkdir(parents=True, exist_ok=True)
SELECTED = [
    ('huashu-art-motion', 'alchaincyf/huashu-art-motion', '.', '2D'),
    ('cartoon-3d-short', 'mromidev/claude-animated-shorts', '.', '2D in 3D'),
]
CANDIDATES = {
    'alchaincyf/huashu-art-motion': 'Selected: highest-star reviewed dedicated flat-art animation source with explicit camera language and shot planning.',
    'mromidev/claude-animated-shorts': 'Selected: highest-star reviewed source specifically for 2D characters staged in a 3D world.',
    'arjun988/blender-skills': 'Retained: existing camera-cinematography skill; highest-star reviewed Blender cinematography collection compatible with our adapted 4.5.18 workflow.',
    'cth9191/animate': 'Lower-star 2D alternative; overlaps selected flat-animation guide and existing motion skills.',
    'Moh4696/cinematic-skill': 'Lower-star continuous-camera documentary alternative; separate Skia/Python rendering framework.',
    'buildwithhanif/claude-animation-skill': 'Lower-star hand-drawn 2D alternative; separate native Canvas runtime.',
    'iart-ai/motion-skills': 'Lower-star motion collection; overlaps installed motion direction and animation guides.',
    'michaelheina/threejs-cinematic-skill-for-agents': 'Lower-star browser 3D alternative; existing higher-star Blender cinematography skill already fills full 3D.',
    'openfilm/openfilm': 'Broader video-agent/editor platform, rather than a direct cinematography specialist; not selected to replace the pinned production stack.',
}


def digest(data):
    return hashlib.sha256(data).hexdigest()


def file_hash(path):
    return digest(path.read_bytes())


def write_json(path, data):
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')


def snapshot(folder):
    return {p.relative_to(ROOT).as_posix(): file_hash(p)
            for p in sorted(folder.rglob('*')) if p.is_file()}


def prepare():
    if not (RECORD / 'before.json').exists():
        protected = ['package.json', 'package-lock.json', 'activate.ps1',
                     'config/workstation.json', 'config/storage.json',
                     'config/dependencies.lock.json', 'config/production-skills.lock.json',
                     'config/motion-audio-skills.lock.json', 'documentation/motion-audio-skills.md']
        write_json(RECORD / 'before.json', {
            'skills': snapshot(BASE),
            'protected': {p: file_hash(ROOT / p) for p in protected},
            'existingSkillCount': sum(p.name.lower() == 'skill.md' for p in BASE.glob('*/*')),
            'observedAt': datetime.now(timezone.utc).isoformat(),
        })
    repos = {r['repository']: r for r in json.loads(
        (ROOT / 'reports/skills-install/20261229/repositories.json').read_text(encoding='utf-8-sig'))
        if isinstance(r.get('repository'), str)}
    ranking = [{**repos[k], 'decision': v} for k, v in CANDIDATES.items()]
    write_json(RECORD / 'research.json', {
        'scope': 'Targeted review of dedicated animation/camera skills, not an exhaustive ranking of all GitHub repositories. Stars belong to repositories, not individual skills.',
        'candidates': sorted(ranking, key=lambda r: r['stars'], reverse=True),
    })
    plan = []
    audit = []
    for name, repository, path, mode in SELECTED:
        repo = repos[repository]
        if file_hash(Path(repo['archive'])).lower() != repo['archiveSha256'].lower():
            raise ValueError('Archive hash mismatch: ' + repository)
        entries = []
        with zipfile.ZipFile(repo['archive']) as archive:
            prefix = archive.namelist()[0].split('/')[0] + '/'
            for entry in archive.infolist():
                if entry.is_dir():
                    continue
                rel = entry.filename.removeprefix(prefix)
                parts = PurePosixPath(rel)
                if not entry.filename.startswith(prefix) or parts.is_absolute() or '..' in parts.parts:
                    raise ValueError('Unsafe archive member')
                if ((entry.external_attr >> 16) & 0o170000) == 0o120000:
                    raise ValueError('Symlink requires separate review')
                if parts.suffix.lower() in {'.mp3', '.wav', '.flac', '.ogg', '.m4a', '.mp4', '.webm', '.mid', '.midi'}:
                    raise ValueError('Media/audio asset outside this guide installation')
                data = archive.read(entry)
                target = RECORD / 'review' / name / rel
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(data)
                entries.append({'path': rel, 'sha256': digest(data)})
                if target.suffix == '.py':
                    ast.parse(data.decode('utf-8-sig'), filename=rel)
                if target.suffix.lower() in {'.py', '.js', '.mjs', '.ts', '.tsx', '.sh'}:
                    text = data.decode('utf-8-sig')
                    matches = sorted(set(re.findall(
                        r'\b(?:subprocess|requests|urlopen|fetch|execSync|spawn|shell|rmtree|unlink|remove|install|train)\b', text)))
                    if matches:
                        audit.append({'skill': name, 'path': rel, 'reviewTerms': matches})
        skill = (RECORD / 'review' / name / 'SKILL.md').read_bytes()
        if not re.search(r'^name:\s*' + re.escape(name) + r'\s*$', skill.decode('utf-8-sig'), re.M):
            raise ValueError('Unexpected skill identity')
        plan.append({'name': name, 'repository': repository, 'path': path,
                     'commit': repo['commit'], 'license': repo['license'],
                     'stars': repo['stars'], 'starsObservedAt': repo['observedAt'], 'mode': mode,
                     'sourceUrl': f'https://github.com/{repository}/tree/{repo["commit"]}',
                     'archiveSha256': repo['archiveSha256'],
                     'upstreamSkillSha256': digest(skill), 'files': entries})
    write_json(RECORD / 'plan.json', plan)
    write_json(RECORD / 'source-audit.json', {
        'pythonSyntax': 'passed using installed Python 3.11 parser',
        'sourceFileCount': sum(len(item['files']) for item in plan),
        'mediaAssets': 0, 'scriptsExecuted': False,
        'reviewTerms': audit,
        'notes': ['Bundled helpers include downloads, model/voice configuration, cleanup and separate rendering transports. They are source references only and are not executed or activated by this installation.',
                  'Upstream examples and private visual-study images remain local. No example story, character, shot or soundtrack is adopted as a production asset.'],
    })
    print(json.dumps({'selected': [p['name'] for p in plan], 'sourceFiles': sum(len(p['files']) for p in plan)}))


COMMON = """> **BytesStudio installation scope:** Read [the local cinematography guide](references/bytesstudio-cinematography.md) first. The upstream material below is a conditional reference, including its bundled helpers. Use existing HyperFrames 0.10.81, GSAP 3.15.1, Three.js 0.188.0, Blender 4.5.18 and explicit verified FFmpeg/FFprobe 8.0.1 paths. Do not run upstream installers, floating npx commands, browser downloads, model/voice setup, cleanup, publishing or automatic self-updates. No Remotion, Python Playwright, Skia, speech model or alternate runtime is installed by this guide. Use the pinned HyperFrames/Three.js workflow; review any future runtime requirement separately.

> The actual brief and root AGENTS.md take precedence over upstream model-identity branches, reference-project user rules, compulsory approval stops, fixed language/length/aspect, 30 FPS/2K defaults, perpetual camera creep, blanket color/character bans and mandatory delegation. Prefer the workstation's 24 FPS, 960x540 preview, project-selected final aspect, one worker and one sequential render job. Preserve the chosen 2D/2.5D/3D medium. Source-study frames remain local; create original stories, characters and shots. Sound is the default for original music/SFX; do not reconstruct or fetch protected music. Installation does not authorize API spending, recording or profile/security changes. Verify rendered outputs independently; skill validation is not a completed rendering test.
"""

TWO_D = """# BytesStudio: 2D cinematography

Use this guide for flat SVG/Canvas animation, graphic explainers and hand-drawn scenes. Its high-star upstream source is huashu-art-motion. Most upstream references are Chinese; the camera-language and shot-table references below supply the source detail. Their example renderer is optional source material, not our activated rendering stack.

## Shot design

Write a shot table before building: shot ID, start/end seconds, visual action, shot size, focal subject, camera start/end, transition, safe area and audio cue. Give every move a reason: reveal a relationship, follow action, show scale or place emphasis. Let a shot hold when viewers need to read or understand an action. Alternate wide context, medium action and close detail as the story requires; preserve screen direction, eyelines and clear silhouettes. Cut on action or a visual relationship. Avoid repeating the same push-in on every shot.

## Camera in a flat world

Put the world in one SVG group or Canvas coordinate system. Store camera focus `(cx, cy)` in world coordinates and `zoom > 0`. Transform world point `(x, y)` to `(W/2 + zoom*(x-cx), H/2 + zoom*(y-cy))`. Pan changes focus, a graphic push changes zoom, and a hold keeps both fixed. A flat zoom does not produce physical perspective or true 3D depth of field. Keep captions and interface-safe text in a separate screen-space layer.

Use the installed GSAP paused timeline and the existing seekable HyperFrames integration. Derive camera state from composition seconds, not elapsed wall time. Use seeded variations. Plan hold -> move -> settle intervals and inspect start, mid-move and landing frames. Clamp scale and focal bounds so no edge of the intended world or blank canvas enters the frame. Keep text readable during travel; allow a settled reading hold. For multi-plane parallax, declare the 2.5D treatment and assign deliberate plane depths rather than confusing it with a physical 3D camera.

## Installed workflow and checks

Read hyperframes, gsap-timeline and motion-graphics-direction as relevant. Check the installed registry before building a named effect. Reuse local SVG/HTML/Canvas assets and the established explicit render entrypoint. The upstream Python renderer and voice configuration are not required for this route. Keep the brief's aspect ratio and 24 FPS default; translate frame-based examples to seconds.

Inspect contact sheets at every composition change and watch camera moves at normal speed. Verify silhouette, lead/head room, action geography, text safety, motion continuity, intentional holds and final stream/decode properties. Record which checks were actually run. Do not force constant movement or pass a production solely because an upstream motion-percentage gate passes.

## Upstream references

- [Camera language](镜头语言.md)
- [Shot table](镜头表模板.md)
- Camera implementation reference: `../scripts/engine/lib/camera.js`

These guides were installed and checked as instructions. A new production must validate its own representative workload before full rendering.
"""

TWO_IN_THREE = """# BytesStudio: 2D characters in a 3D environment

Use this guide for illustrated character cards staged in a real Three.js world. The upstream cartoon-3d-short supplies billboard, camera, lighting and depth examples. This is a hybrid medium: 2D characters retain their drawing style while the environment, perspective, occlusion and camera movement are spatial.

## Stage the shot

Write a shot table with action, duration, subject, position/look-at, vertical field of view, shot size, character facing, foreground objects, focus and transition. Define one world-up axis (Three.js Y-up), a ground plane and consistent scale. Place an original character texture on a quad with a pivot at its feet; offset the quad's center upward by half its world height. Keep feet attached to the ground and verify contact shadows.

For upright characters, yaw toward the camera on the ground plane; do not copy the camera's full quaternion and accidentally tilt them off the ground. Handle a near-zero horizontal camera-to-character vector without a rotation discontinuity. A flat drawing lacks unseen side/back views: constrain camera travel or supply original alternate poses/views. A large orbit around one front-facing card is not a fully modeled character performance. Coordinate billboard rotation and walk direction to avoid foot sliding.

## Camera and depth

Use the installed Three.js PerspectiveCamera and explicitly set aspect, field of view, near/far and look-at. Recompute its projection matrix when projection settings change. Dolly by moving camera position; zoom by changing field of view deliberately. Keep card framing and world parallax continuous. Check the action axis and eyeline across cuts. Use foreground/middle/background separation without blocking the important action. Inspect occlusion at start, middle and end; fix placement before considering any view-dependent culling.

Use cut or eased, motivated moves rather than copying the example's mandatory perpetual creep, rolls or impact shakes. Prefer a clear hold when appropriate. Derive all transforms from composition seconds. Convert the source's 30 FPS frame constants to seconds before using our 24 FPS timeline; changing FPS without conversion changes performance timing.

## Local rendering route

Read the installed threejs-fundamentals, threejs-animation, threejs-materials and hyperframes guides as needed. Adapt the camera/staging ideas to the existing seekable HyperFrames/Three.js renderer. React/Remotion/@remotion/three examples are not drop-in scripts for this workstation and do not authorize their installation. Make a small representative scene and inspect it before committing a longer render.

Start at 960x540 preview with one worker and one rendering job. Keep shadows, texture sizes, draw calls and post-processing modest on the Maxwell GPU. Begin with a simple material/light/contact-shadow setup; add the source's multiple ink, blur and bloom passes only after validation. Check transparent-card sorting and alpha edges against foreground objects; use appropriate alpha testing/blending and verify actual frames rather than assuming a depth setting fits every shot.

## QA and originality

Check ground contact, silhouette, card edges, texture resolution, consistent lighting, plausible occlusion, clipping planes, lens framing, screen direction and readability throughout each move. Inspect full-speed playback and cut-adjacent frames. Use new stories, character designs, worlds and shot plans. The source's visual-study images stay local and are not production assets. Use Sound for new original music/SFX and the installed mixing guide; do not copy the example soundtrack or invoke its audio generators by default.

## Upstream references

- [Motion/camera analysis](reports/motion.md)
- [Depth analysis](reports/depth.md)
- [Lighting analysis](reports/lighting.md)
- [Character analysis](reports/characters.md)
- Camera timeline reference: `../templates/bridge/story.ts`
- Billboard reference: `../templates/bridge/cast.ts`

The installed guide and its sources are validated. Its Remotion example has not been rendered here, and installation does not constitute a completed hybrid production test.
"""


def finalize():
    for item in json.loads((RECORD / 'plan.json').read_text(encoding='utf-8')):
        target = BASE / item['name']
        if target.exists():
            source = json.loads((target / '_bytesstudio-source.json').read_text(encoding='utf-8'))
            if source['commit'] != item['commit'] or source['installedSkillSha256'] != file_hash(target / 'SKILL.md'):
                raise ValueError('Existing installed identity differs; preserved without replacement')
            continue
        folder = RECORD / 'staging' / item['name']
        for entry in item['files']:
            if file_hash(folder / entry['path']) != entry['sha256']:
                raise ValueError('Downloaded file differs from reviewed source: ' + entry['path'])
        md = folder / 'SKILL.md'
        text = md.read_text(encoding='utf-8-sig')
        if item['name'] == 'huashu-art-motion':
            description = '2D cinematography and flat-art animation: shot planning, composition, motivated pans/pushes/holds, graphic continuity and original SVG/Canvas staging, adapted to the pinned BytesStudio HyperFrames workflow. Read for 2D camera direction or illustrated explainers.'
        else:
            description = '2.5D cinematography: stage original 2D illustrated characters in a 3D environment with billboards, grounded feet, perspective cameras, parallax, occlusion, lighting and motivated camera moves. Adapt upstream Three.js/Remotion examples to the pinned BytesStudio HyperFrames/Three.js workflow.'
        text = re.sub(r'^description:.*$', 'description: ' + json.dumps(description), text, count=1, flags=re.M)
        end = text.index('\n---', 3) + 4
        text = text[:end] + '\n\n' + COMMON + '\n\n## Upstream reference (conditional)\n' + text[end:]
        md.write_text(text, encoding='utf-8')
        local = folder / 'references/bytesstudio-cinematography.md'
        local.parent.mkdir(parents=True, exist_ok=True)
        local.write_text(TWO_D if item['mode'] == '2D' else TWO_IN_THREE, encoding='utf-8')
        source = {k: v for k, v in item.items() if k != 'files'}
        source.update({'installedSkillSha256': file_hash(md),
                       'patches': ['English mode-specific discovery description', 'Local compatibility/authorization scope before conditional upstream text', 'English cinematography adapter for the installed workflow'],
                       'installedAt': datetime.now(timezone.utc).isoformat(),
                       'upstreamFiles': item['files']})
        write_json(folder / '_bytesstudio-source.json', source)
        shutil.copytree(folder, target)
    installed = []
    for name, *_ in SELECTED:
        folder = BASE / name
        source = json.loads((folder / '_bytesstudio-source.json').read_text(encoding='utf-8'))
        source['files'] = [{'path': p.relative_to(folder).as_posix(), 'sha256': file_hash(p)}
                           for p in sorted(folder.rglob('*')) if p.is_file()]
        installed.append(source)
    retained = json.loads((BASE / 'camera-cinematography/_bytesstudio-source.json').read_text(encoding='utf-8'))
    research = json.loads((RECORD / 'research.json').read_text(encoding='utf-8'))
    retained['stars'] = next(r['stars'] for r in research['candidates'] if r['repository'] == retained['repository'])
    manifest = {'schemaVersion': 1, 'installedSkills': installed, 'retained3DSkill': retained,
                'rankingScope': research['scope'], 'sourceAudit': 'reports/skills-install/20261229-cinematography/source-audit.json',
                'runtimeInstalled': False, 'renderingTestedByThisInstallation': False}
    write_json(ROOT / 'config/cinematography-skills.lock.json', manifest)
    verify()


def verify():
    before = json.loads((RECORD / 'before.json').read_text(encoding='utf-8'))
    manifest = json.loads((ROOT / 'config/cinematography-skills.lock.json').read_text(encoding='utf-8'))
    issues = []
    for section in ('skills', 'protected'):
        for rel, expected in before[section].items():
            p = ROOT / rel
            if not p.is_file() or file_hash(p) != expected:
                issues.append('Previously existing file changed: ' + rel)
    for item in manifest['installedSkills']:
        folder = BASE / item['name']
        expected = {entry['path']: entry['sha256'] for entry in item['files']}
        actual = {p.relative_to(folder).as_posix(): file_hash(p) for p in folder.rglob('*') if p.is_file()}
        if expected != actual:
            issues.append('Installed file inventory/hash changed: ' + item['name'])
        text = (folder / 'SKILL.md').read_text(encoding='utf-8')
        if not re.match(r'^---\nname: [a-z0-9-]+\ndescription: .+\n', text):
            issues.append('Invalid discovery frontmatter: ' + item['name'])
        for doc in (folder / 'SKILL.md', folder / 'references/bytesstudio-cinematography.md'):
            content = doc.read_text(encoding='utf-8')
            for href in re.findall(r'\]\(([^)]+)\)', content):
                if '://' not in href and not href.startswith('#') and not (doc.parent / href.split('#')[0]).exists():
                    issues.append('Missing local link: ' + item['name'] + '/' + href)
    retained = manifest['retained3DSkill']
    if file_hash(BASE / 'camera-cinematography/SKILL.md') != retained['installedSkillSha256']:
        issues.append('Retained 3D camera identity changed')
    result = {'verifiedAt': datetime.now(timezone.utc).isoformat(),
              'addedSkills': len(manifest['installedSkills']),
              'retained3DSkill': 'camera-cinematography',
              'existingSkillCount': before['existingSkillCount'],
              'totalProjectSkills': sum(p.name.lower() == 'skill.md' for p in BASE.glob('*/*')),
              'existingSkillFilesPreserved': len(before['skills']),
              'protectedFilesPreserved': not any('Previously existing' in e for e in issues),
              'issues': issues, 'newRenderWorkloadExecuted': False}
    write_json(RECORD / 'validation.json', result)
    print(json.dumps(result, indent=2))
    if issues:
        raise ValueError('Cinematography skill verification failed')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('action', choices=['prepare', 'finalize', 'verify'])
    action = parser.parse_args().action
    {'prepare': prepare, 'finalize': finalize, 'verify': verify}[action]()
