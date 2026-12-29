"""Read downloaded archives without executing their contents; write review catalogs."""
import json, zipfile, re, hashlib, sys
sys.stdout.reconfigure(encoding='utf-8')
from pathlib import Path

root=Path(__file__).resolve().parents[2]
record=root/'reports/skills-install/20261229'
catalog=[]
repositories=json.loads((record/'repositories.json').read_text(encoding='utf-8-sig'))
for repo in repositories:
    if isinstance(repo.get('repository'),list):repo['repository']=repo['repository'][0]
    if not repo.get('archive'): continue
    with zipfile.ZipFile(repo['archive']) as archive:
        members=archive.namelist()
        for member in members:
            if not member.endswith('/SKILL.md') and member!='SKILL.md':continue
            source=archive.read(member).decode('utf-8-sig')
            rel=member.split('/',1)[1]
            front=source.split('---',2)[1] if source.startswith('---') else ''
            name=re.search(r'^name:\s*(.+)$',front,re.M)
            desc=re.search(r'^description:\s*(.+)$',front,re.M)
            folder='.' if rel=='SKILL.md' else rel.removesuffix('/SKILL.md')
            flags={key:bool(re.search(pattern,source,re.I)) for key,pattern in {
                'cloud':r'cloud|upload|API.key',
                'install':r'pip install|npm install|uv tool install|curl.+\|.+sh',
                'blender5':r'Blender 5|5\.[0-9]\+',
                'delegation':r'spawn|sub.agent|delegate|parallel agent',
                'controls':r'ignore.*(instruction|rule)|disable.*(security|approval)|bypass.*approval',
            }.items()}
            item=dict(repository=repo['repository'],commit=repo['commit'],path=folder,name=name.group(1).strip('"\'') if name else None,description=desc.group(1)[:250] if desc else None,bytes=len(source.encode()),sha256=hashlib.sha256(source.encode()).hexdigest(),flags=flags)
            catalog.append(item)
        licenses=[n for n in members if re.search(r'(^|/)(LICENSE|LICENSE\.md|LICENSE\.txt)$',n,re.I) and len(n.split('/'))==2]
        if licenses:
            (record/(repo['repository'].replace('/','--')+'-LICENSE.txt')).write_bytes(archive.read(licenses[0]))
(record/'candidate-catalog.json').write_text(json.dumps(catalog,indent=2),encoding='utf-8')
(record/'repositories.json').write_text(json.dumps(repositories,indent=2),encoding='utf-8')
for repository in ('greensock/gsap-skills','cloudai-x/threejs-skills','EL4CTEO/blender-skills','iamaanahmad/agents-video-editing-skills','openai/skills','microsoft/playwright-cli'):
    print(repository)
    for item in catalog:
        if item['repository']==repository:
            print(' ',item['path'], '|', item['name'], '|', str(item['description'])[:115])
print('arjun988/blender-skills roots')
for item in catalog:
    if item['repository']=='arjun988/blender-skills' and item['path'].count('/')<=1: print(' ',item['path'],'|',item['name'])
