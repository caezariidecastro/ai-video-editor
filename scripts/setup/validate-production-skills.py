"""Validate instruction installation without running desktop capture or API calls."""
import ast,hashlib,json,re,sys
from pathlib import Path
sys.stdout.reconfigure(encoding='utf-8')
root=Path(__file__).resolve().parents[2];record=root/'reports/skills-install/20261229'
plan=json.loads((record/'install-plan.json').read_text());base=root/'.agents/skills'
issues=[];warnings=[];results=[]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for item in plan['items']:
    folder=base/item['name'];md=folder/'SKILL.md';text=md.read_text(encoding='utf-8')
    match=re.match(r'^---\r?\n(.*?)\r?\n---',text,re.S)
    if not match:issues.append(f'{item["name"]}: missing YAML frontmatter');continue
    name=re.search(r'^name:\s*["\']?([a-z0-9-]+)',match.group(1),re.M)
    if not name or name.group(1)!=item['name']:issues.append(f'{item["name"]}: invalid/mismatched name')
    if not re.search(r'^description:',match.group(1),re.M):issues.append(f'{item["name"]}: missing description')
    provenance=json.loads((folder/'_bytesstudio-source.json').read_text())
    if provenance['commit']!=item['commit'] or provenance['installedSkillSha256']!=sha(md):issues.append(f'{item["name"]}: provenance mismatch')
    python=[]
    for file in folder.rglob('*.py'):
        try:ast.parse(file.read_text(encoding='utf-8-sig'));python.append(str(file.relative_to(folder)))
        except SyntaxError as e:issues.append(f'{item["name"]}/{file.name}: {e}')
    missing=[]
    for link in set(re.findall(r'(?<![A-Za-z0-9_/])((?:\.\./)?references/[A-Za-z0-9_./-]+\.md)',text)):
        if not (folder/link).is_file():missing.append(link)
    if missing:warnings.append(dict(skill=item['name'],missingUpstreamReferences=sorted(missing)))
    results.append(dict(name=item['name'],repository=item['repository'],commit=item['commit'],sourceUrl=item['sourceUrl'],license=item.get('license'),conditions=item['conditions'],patches=provenance['patches'],skillSha256=sha(md),pythonSyntaxChecked=python,files=[dict(path=str(p.relative_to(folder)).replace('\\','/'),sha256=sha(p),bytes=p.stat().st_size) for p in sorted(folder.rglob('*')) if p.is_file()]))
preserved=[]
for row in json.loads((record/'initial-skill-hashes.json').read_text(encoding='utf-8-sig')):
    p=Path(row['Path']);ok=p.is_file() and sha(p).lower()==row['Hash'].lower()
    if not ok:issues.append('Previously installed skill file changed: '+str(p))
    preserved.append(ok)
protected=[]
for row in json.loads((record/'protected-file-hashes.json').read_text(encoding='utf-8-sig')):
    p=Path(row['Path']);ok=p.is_file() and sha(p).lower()==row['Hash'].lower()
    protected.append(dict(path=str(p),unchanged=ok))
    if not ok:issues.append('Protected workstation file changed: '+str(p))
existing_names=[p.parent.name for p in base.glob('*/SKILL.md')]
initial_count=sum(Path(r['Path']).name.lower()=='skill.md' for r in json.loads((record/'initial-skill-hashes.json').read_text(encoding='utf-8-sig')))
manifest=dict(schemaVersion=1,scope='BytesStudio project-local skills',newSkillCount=len(results),previousSkillCount=initial_count,totalDiscoveredSkillCount=len(existing_names),skills=results,sharedReferences=[dict(path=str(p.relative_to(base)),sha256=sha(p)) for p in sorted((base/'references').rglob('*')) if p.is_file()],excluded=plan['excluded'])
(root/'config/production-skills.lock.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
validation=dict(schemaVersion=1,newSkills=len(results),previousSkills=initial_count,totalDiscoveredSkills=len(existing_names),existingSkillFilesPreserved=all(preserved),preservedExistingFiles=len(preserved),protectedFiles=protected,issues=issues,upstreamReferenceWarnings=warnings)
(record/'validation.json').write_text(json.dumps(validation,indent=2),encoding='utf-8')
print(json.dumps(validation,indent=2))
sys.exit(1 if issues else 0)
