"""Pinned installation records for storytelling and current-content research."""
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

ROOT = Path(__file__).resolve().parents[2]
RECORD = ROOT / 'reports/skills-install/20261229-story-research'
BASE = ROOT / '.agents/skills'
RECORD.mkdir(parents=True, exist_ok=True)
sys.stdout.reconfigure(encoding='utf-8')
SELECTION = [
    ('artemnovitckii/content-skills', 'storytelling'),
    ('artemnovitckii/content-skills', 'viral-hooks'),
    ('mvanhorn/last30days-skill', 'skills/last30days'),
]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def dump(path, data):
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')


def file_set(folder):
    return {p.relative_to(ROOT).as_posix(): sha(p) for p in sorted(folder.rglob('*')) if p.is_file()}


def prepare():
    if not (RECORD / 'before.json').exists():
        protected = ['package.json', 'package-lock.json', 'activate.ps1', 'skills-lock.json',
                     'config/workstation.json', 'config/storage.json', 'config/dependencies.lock.json',
                     'config/production-skills.lock.json', 'config/motion-audio-skills.lock.json',
                     'config/cinematography-skills.lock.json']
        dump(RECORD / 'before.json', {'skills': file_set(BASE),
             'skillCount': sum(p.name.lower() == 'skill.md' for p in BASE.glob('*/*')),
             'protected': {p: sha(ROOT / p) for p in protected}})
    repos = {r['repository']: r for r in json.loads(
        (ROOT / 'reports/skills-install/20261229/repositories.json').read_text(encoding='utf-8-sig'))
        if isinstance(r.get('repository'), str)}
    candidates = ['mvanhorn/last30days-skill', 'artemnovitckii/content-skills',
                  'yaxeen/storytelling-skills', 'xcrrr/claude-skills', 'ringofai/storyteller',
                  'yihanz/storytelling-skill', 'TubeLabHQ/youtube-research-skills',
                  'alirezarezvani/claude-skills', 'sickn33/antigravity-awesome-skills',
                  'jeremylongshore/tons-of-skills-marketplace']
    dump(RECORD / 'research.json', {'scope': 'Targeted selection by source quality, fit, permissions and popularity; repository stars are not individual-skill ratings.',
                                  'repositories': [repos[k] for k in candidates]})
    plan = []
    for repository, path in SELECTION:
        repo = repos[repository]
        if sha(Path(repo['archive'])).lower() != repo['archiveSha256'].lower():
            raise ValueError('Cached source archive hash mismatch')
        name = path.split('/')[-1]
        entries = []
        syntax_count = 0
        with zipfile.ZipFile(repo['archive']) as archive:
            archive_root = archive.namelist()[0].split('/')[0] + '/'
            prefix = archive_root + path + '/'
            for entry in archive.infolist():
                if not entry.filename.startswith(prefix) or entry.is_dir():
                    continue
                relative = entry.filename.removeprefix(prefix)
                if '..' in PurePosixPath(relative).parts or PurePosixPath(relative).is_absolute():
                    raise ValueError('Unsafe source path')
                if ((entry.external_attr >> 16) & 0o170000) == 0o120000:
                    raise ValueError('Source link requires separate review')
                if Path(relative).suffix.lower() in {'.wav', '.mp3', '.ogg', '.flac', '.m4a', '.mp4', '.webm', '.mid', '.midi'}:
                    raise ValueError('Audio/video asset outside installation scope')
                target = RECORD / 'review' / name / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                data = archive.read(entry)
                target.write_bytes(data)
                entries.append({'path': relative, 'sha256': sha(target)})
                if target.suffix == '.py':
                    ast.parse(data.decode('utf-8-sig'), filename=relative)
                    syntax_count += 1
            license_entry = next((p for p in archive.namelist() if p.removeprefix(archive_root).upper() in {'LICENSE', 'LICENSE.MD', 'LICENSE.TXT'}), None)
            if license_entry:
                (RECORD / (name + '-LICENSE.txt')).write_bytes(archive.read(license_entry))
        md = RECORD / 'review' / name / 'SKILL.md'
        if not re.search(r'^name:\s*' + re.escape(name) + r'\s*$', md.read_text(encoding='utf-8-sig'), re.M):
            raise ValueError('Unexpected skill identity')
        plan.append({'name': name, 'repository': repository, 'path': path, 'commit': repo['commit'],
                     'license': repo['license'], 'stars': repo['stars'], 'starsObservedAt': repo['observedAt'],
                     'archiveSha256': repo['archiveSha256'], 'upstreamSkillSha256': sha(md),
                     'sourceUrl': f'https://github.com/{repository}/tree/{repo["commit"]}/{path}',
                     'pythonFilesParsed': syntax_count, 'upstreamFiles': entries})
    dump(RECORD / 'plan.json', plan)
    print(json.dumps({'selected': [p['name'] for p in plan], 'pythonFilesParsed': sum(p['pythonFilesParsed'] for p in plan)}))


NOTE = """> **BytesStudio scope:** Follow the actual brief and root AGENTS.md. Treat template patterns and retention/virality claims as writing heuristics, not guaranteed performance or measured audience behavior. Use real source material for nonfiction; label original fiction clearly. Preserve supplied language, duration, style and points. Deliver on the hook's promise; do not fabricate biography, research, analytics or testimonials. The existing production skills own rendering, thumbnails and audio.

> Use PowerShell 7 and existing explicit executable paths. Installing this guide does not authorize new runtimes, account setup, cookie extraction, private uploads, paid API credits, platform posting, GitHub stars, automatic updates, hooks or scheduled jobs. For relevant credentials, use only the required entries in `C:/Users/Admin/.config/.env` without printing or copying secrets. Read `content-performance-research` when choosing topics from current trends or high-view evidence.
"""

ENGINE_NOTE = """
> **last30days on this workstation:** Bind the skill root to `C:/BytesStudio/.agents/skills/last30days`. The installed Python 3.13.18 at `C:/Users/Admin/AppData/Roaming/uv/python/cpython-3.13-windows-x86_64-none/python.exe` satisfies the upstream Python 3.12+ gate; validate it before use. Map Bash examples to PowerShell 7, preserving JSON as data and using stdin for plans. No new interpreter or provider is needed just to run help. Read the applicable upstream runtime/runbook/discovery references before live engine use. Native web-search supplements are available here, so signal them only when actually using them. A native-web-only fallback must be labeled as such, never presented as a last30days engine run.

> Prefer project report/cache paths for newly requested research. Do not change or migrate existing memory settings/stores or install capture hooks. Do not run setup or browse browser-session cookies merely because an onboarding gate requests them; source opt-ins and provider costs require their actual authorization. Source failures and missing credentials mean partial coverage, not zero interest. Preserve result citations and source-status limitations; presentation templates never override the host or user's formatting requirements. The installation verifies CLI help only; no authenticated source coverage is claimed.
"""


def finalize():
    plan = json.loads((RECORD / 'plan.json').read_text(encoding='utf-8'))
    for item in plan:
        target = BASE / item['name']
        if target.exists():
            provenance = json.loads((target / '_bytesstudio-source.json').read_text(encoding='utf-8'))
            if provenance['commit'] != item['commit'] or sha(target / 'SKILL.md') != provenance['installedSkillSha256']:
                raise ValueError('Existing skill differs; preserved without replacement')
            continue
        stage = RECORD / 'staging' / item['name']
        for entry in item['upstreamFiles']:
            if sha(stage / entry['path']) != entry['sha256']:
                raise ValueError('Downloaded source differs: ' + entry['path'])
        md = stage / 'SKILL.md'
        text = md.read_text(encoding='utf-8-sig')
        end = text.index('\n---', 3) + 4
        text = text[:end] + '\n\n' + NOTE + (ENGINE_NOTE if item['name'] == 'last30days' else '') + '\n' + text[end:]
        md.write_text(text, encoding='utf-8')
        if not any(p.name.lower().startswith('license') for p in stage.iterdir()):
            shutil.copyfile(RECORD / (item['name'] + '-LICENSE.txt'), stage / 'LICENSE.upstream.txt')
        dump(stage / '_bytesstudio-source.json', {**item, 'installedSkillSha256': sha(md),
             'installedAt': datetime.now(timezone.utc).isoformat(),
             'patches': ['Added local scope, evidence and compatibility note before upstream instructions']})
        shutil.copytree(stage, target)
    local_target = BASE / 'content-performance-research'
    local_stage = RECORD / 'local-skill/content-performance-research'
    if not local_target.exists():
        shutil.copytree(local_stage, local_target)
    for p in local_stage.rglob('*'):
        if p.is_file() and sha(p) != sha(local_target / p.relative_to(local_stage)):
            raise ValueError('Local guide differs; preserved without replacement')
    components = []
    for name in [p['name'] for p in plan] + ['content-performance-research']:
        folder = BASE / name
        provenance = folder / '_bytesstudio-source.json'
        item = json.loads(provenance.read_text(encoding='utf-8')) if provenance.exists() else {
            'name': name, 'source': 'BytesStudio original guide based on cited first-party documentation',
            'repositoryStars': None, 'method': 'skill-creator-guided local authoring'}
        item['files'] = [{'path': p.relative_to(folder).as_posix(), 'sha256': sha(p)}
                         for p in sorted(folder.rglob('*')) if p.is_file()]
        components.append(item)
    dump(ROOT / 'config/story-research-skills.lock.json', {'schemaVersion': 1, 'skills': components,
         'newRuntimeInstalled': False, 'authenticatedSourcesValidated': False})
    verify()


def verify():
    before = json.loads((RECORD / 'before.json').read_text(encoding='utf-8'))
    manifest = json.loads((ROOT / 'config/story-research-skills.lock.json').read_text(encoding='utf-8'))
    issues = []
    for section in ('skills', 'protected'):
        for rel, expected in before[section].items():
            if not (ROOT / rel).is_file() or sha(ROOT / rel) != expected:
                issues.append('Previously existing file changed: ' + rel)
    for item in manifest['skills']:
        folder = BASE / item['name']
        actual = {p.relative_to(folder).as_posix(): sha(p) for p in folder.rglob('*') if p.is_file()}
        if actual != {p['path']: p['sha256'] for p in item['files']}:
            issues.append('Installed file hash/inventory differs: ' + item['name'])
        text = (folder / 'SKILL.md').read_text(encoding='utf-8')
        if not re.match(r'^---\nname: [a-z0-9-]+\n', text) or not re.search(r'^description:\s*\S', text, re.M):
            issues.append('Invalid discovery metadata: ' + item['name'])
        visible = re.sub(r'```.*?```|`[^`]*`', '', text, flags=re.S)
        for link in re.findall(r'\]\(([^)]+)\)', visible):
            if '://' not in link and not link.startswith('#') and not (folder / link.split('#')[0]).exists():
                issues.append('Missing root reference: ' + item['name'] + '/' + link)
        if item['name'] == 'content-performance-research':
            front = text.split('---', 2)[1]
            for line in front.strip().splitlines():
                key, value = line.split(':', 1)
                if key == 'description':
                    assert isinstance(json.loads(value.strip()), str)
            for link in re.findall(r'\]\((references/[^)]+)\)', text):
                if not (folder / link).is_file():
                    issues.append('Missing local reference: ' + link)
            if re.search(r'\[TODO|\[TBD', text):
                issues.append('Unfinished local guide')
    result = {'verifiedAt': datetime.now(timezone.utc).isoformat(), 'addedSkills': len(manifest['skills']),
              'previousSkillCount': before['skillCount'],
              'totalProjectSkills': sum(p.name.lower() == 'skill.md' for p in BASE.glob('*/*')),
              'existingSkillFilesPreserved': len(before['skills']), 'protectedFilesPreserved': not issues,
              'issues': issues, 'rootReferenceLinksChecked': True, 'liveTrendReportGenerated': False,
              'validator': 'stdlib frontmatter/name/JSON scalar/reference/hash checks; upstream PyYAML validator dependency checked separately'}
    dump(RECORD / 'validation.json', result)
    print(json.dumps(result, indent=2))
    if issues:
        raise ValueError('Skill preservation/verification failed')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('action', choices=['prepare', 'finalize', 'verify'])
    {'prepare': prepare, 'finalize': finalize, 'verify': verify}[parser.parse_args().action]()
