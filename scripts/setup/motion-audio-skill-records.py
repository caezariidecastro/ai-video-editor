"""Prepare/review or finalize a small motion and audio instruction-only extension."""
import argparse,ast,hashlib,json,re,sys,zipfile
from pathlib import Path
sys.stdout.reconfigure(encoding='utf-8')
root=Path(__file__).resolve().parents[2];record=root/'reports/skills-install/20261229-motion-audio';record.mkdir(parents=True,exist_ok=True)
parser=argparse.ArgumentParser();parser.add_argument('--finish',action='store_true');args=parser.parse_args()
base=root/'.agents/skills';stage=record/'staging'
repos={r['repository']:r for r in json.loads((root/'reports/skills-install/20261229/repositories.json').read_text()) if isinstance(r.get('repository'),str)}
selected={
 'iamaanahmad/agents-video-editing-skills':['skills/motion-design-craft'],
 'charlie947/motion-graphics-skills':['skills/motion-effects'],
 'calesthio/generative-media-skills':[
  'skills/production/post-production/motion-graphics-direction',
  'skills/production/post-production/title-kinetic-typography',
  'skills/production/audio-craft/music-supervision-scoring',
  'skills/production/audio-craft/sound-design-foley'],
}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def files(folder):return {str(p.relative_to(root)).replace('\\','/'):sha(p) for p in folder.rglob('*') if p.is_file()}
if not args.finish:
 if not (record/'before.json').exists():
  (record/'before.json').write_text(json.dumps({'skills':files(base),'protected':{str(p.relative_to(root)):sha(p) for p in [root/'package.json',root/'package-lock.json',root/'activate.ps1',root/'config/workstation.json',root/'config/storage.json']}},indent=2))
 plan=[]
 for repository,paths in selected.items():
  repo=repos[repository]
  with zipfile.ZipFile(repo['archive']) as archive:
   prefix=archive.namelist()[0].split('/')[0]+'/'
   for path in paths:
    data=archive.read(prefix+path+'/SKILL.md');text=data.decode('utf-8-sig');front=text.split('---',2)[1]
    name=re.search(r'^name:\s*["\']?([a-z0-9-]+)',front,re.M).group(1)
    source_files=[]
    for entry in archive.infolist():
     if entry.filename.startswith(prefix+path+'/') and not entry.is_dir():
      relative=entry.filename.removeprefix(prefix+path+'/')
      if '..' in Path(relative).parts:raise ValueError('Invalid source path')
      if Path(relative).suffix.lower() in ('.mp3','.wav','.flac','.mid','.midi','.mp4'):raise ValueError('Media assets are outside this instruction-only installation')
      target=record/'review'/name/relative;target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(archive.read(entry))
      source_files.append({'path':relative,'sha256':hashlib.sha256(archive.read(entry)).hexdigest()})
    license_entry=next((e for e in archive.namelist() if len(e.split('/'))==2 and Path(e).name.upper() in ('LICENSE','LICENSE.MD','LICENSE.TXT')),None)
    if license_entry:(record/(repository.replace('/','--')+'-LICENSE.txt')).write_bytes(archive.read(license_entry))
    plan.append({'name':name,'repository':repository,'path':path,'commit':repo['commit'],'license':repo['license'],'sourceUrl':f'https://github.com/{repository}/tree/{repo["commit"]}/{path}','upstreamSkillSha256':hashlib.sha256(data).hexdigest(),'files':source_files})
 (record/'plan.json').write_text(json.dumps(plan,indent=2))
 print(json.dumps({'selected':len(plan),'skills':[p['name'] for p in plan]},indent=2));sys.exit(0)

plan=json.loads((record/'plan.json').read_text());manifest=[]
for item in plan:
 folder=stage/item['name'];target=base/item['name']
 if target.exists():
  source=json.loads((target/'_bytesstudio-source.json').read_text())
  if source['commit']!=item['commit'] or sha(target/'SKILL.md')!=source['installedSkillSha256']:raise ValueError('Existing target identity mismatch')
  source['files']=[{'path':str(p.relative_to(target)).replace('\\','/'),'sha256':sha(p)} for p in target.rglob('*') if p.is_file()]
  manifest.append(source);continue
 for entry in item['files']:
  if sha(folder/entry['path'])!=entry['sha256']:raise ValueError('Downloaded source identity mismatch')
 md=folder/'SKILL.md';text=md.read_text(encoding='utf-8')
 note=('> **BytesStudio compatibility:** Use the existing HyperFrames 0.10.81, GSAP 3.15.1, Three.js 0.188.0 and verified FFmpeg/FFprobe 8.0.1 paths. Keep project-selected timing (normally 24 FPS), one worker and one rendering job. Use existing briefs and root standing authorization; upstream ask/wait stages and 8-second/30-FPS examples do not override explicit project requirements. Check the installed HyperFrames registry before hand-building named effects. Preserve independent render/decode/frame/audio QA. Installing this guide does not authorize new packages, models, recordings, paid calls, private uploads or profile changes.\n\n'
       '> **Music and effects:** Sound (`audiogen:generate-audio`) is the default for original music, SFX and ambience; generate separate assets where needed, then sync/mix with the verified local tools. Do not switch providers to bypass a failed or blocked generation. Use original, non-reproducing musical briefs; do not reconstruct protected melodies/hooks or fetch protected music externally. User-provided music may be edited within the supplied material. Inspect timing and loudness, and only claim listening when audio was actually heard. Do not generate audio merely to validate this skill installation.')
 end=text.find('\n---',3)+4;text=text[:end]+'\n\n'+note+'\n'+text[end:]
 text=text.replace('HyperFrames (`npx skills add heygen-com/hyperframes`) does this in one step if it is installed.','Use the existing pinned project-local HyperFrames workflow for rendering; no skills or software installation is required.')
 md.write_text(text,encoding='utf-8')
 license_file=record/(item['repository'].replace('/','--')+'-LICENSE.txt')
 if license_file.exists() and not any(p.name.lower().startswith('license') for p in folder.iterdir()):(folder/'LICENSE.upstream.txt').write_bytes(license_file.read_bytes())
 source={**item,'installedSkillSha256':sha(md),'patches':['Added local tool/timing/authorization guidance','Set Sound as default original music/SFX provider and preserved music-use constraints','Removed floating HyperFrames install suggestion where present'],'conditions':['Instruction-only extension; no generation, provider account or runtime activation performed']}
 (folder/'_bytesstudio-source.json').write_text(json.dumps(source,indent=2))
 import shutil
 shutil.copytree(folder,target)
 source['files']=[{'path':str(p.relative_to(target)).replace('\\','/'),'sha256':sha(p)} for p in target.rglob('*') if p.is_file()]
 manifest.append(source)
before=json.loads((record/'before.json').read_text());issues=[]
for collection in ('skills','protected'):
 for path,expected in before[collection].items():
  if not (root/path).is_file() or sha(root/path)!=expected:issues.append('Previously existing file changed: '+path)
for item in manifest:
 folder=base/item['name'];text=(folder/'SKILL.md').read_text();front=re.match(r'^---\n.*?\n---',text,re.S)
 if not front or not re.search(r'^description:',front.group(0),re.M):issues.append('Invalid frontmatter: '+item['name'])
 for p in folder.rglob('*.py'):ast.parse(p.read_text(encoding='utf-8-sig'))
 for link in set(re.findall(r'(?<![\w/])((?:\.\./)?references/[\w./-]+\.md)',text)):
  if not (folder/link).is_file():issues.append('Missing reference: '+item['name']+'/'+link)
if issues:raise ValueError('; '.join(issues))
total=len(list(base.glob('*/SKILL.md')))
result={'schemaVersion':1,'addedSkills':len(manifest),'totalProjectSkills':total,'existingSkillFilesPreserved':len(before['skills']),'protectedFilesPreserved':True,'issues':issues,'skills':manifest,'audioGenerated':False,'videoModified':False}
(record/'validation.json').write_text(json.dumps(result,indent=2));(root/'config/motion-audio-skills.lock.json').write_text(json.dumps(result,indent=2))
lines=['# Motion graphics, music scoring and sound effects skills','',f'Added {len(manifest)} guides; current project catalog: {total} skills. Existing skills and software files are preserved.','',
 'The existing motion stack is HyperFrames, GSAP, Blender and Three.js, with FFmpeg for assembly. Sound provides original music, effects and ambience; audio-mixing and the existing audio tools cover ducking, fades, normalization and final muxing.','',
 '| Added guide | Purpose | Source |','| --- | --- | --- |']
purpose={'motion-design-craft':'Timing, easing, springs, beat grids and visual hierarchy','motion-effects':'Sixteen seekable motion-effect recipes','motion-graphics-direction':'Shot direction, motion language and compositing decisions','title-kinetic-typography':'Type animation, reading time and title design','music-supervision-scoring':'Spotting, score briefs, music cue sheets and stem handoff','sound-design-foley':'Foley, ambience, transitions, impacts, sync and sound QA'}
for item in manifest:lines.append(f'| `{item["name"]}` | {purpose[item["name"]]} | [{item["repository"]}]({item["sourceUrl"]}) |')
lines+=['','All source commits and upstream/installed hashes are recorded in config/motion-audio-skills.lock.json. Bundled references resolve and the existing file hashes match the pre-install snapshot. A repeat installation performs no downloads or replacement of installed guides.','',
 'The audio guides are planning and production instructions, not proof that a new soundtrack was generated or auditioned. No audio was generated, no video modified, and no alternative music engine, DAW, model or paid account was installed. Sound remains the default generation provider. Only original non-reproducing music is generated; supplied musical material may be edited within its supplied scope.','',
 'The earlier Little Steps, Big Ideas sample remains intentionally silent. These guides are available for discovery on the next user turn.']
(root/'documentation/motion-audio-skills.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
index=root/'documentation/production-skills.md';index_text=index.read_text(encoding='utf-8')
if '## Motion and audio extension' not in index_text:
 with index.open('a',encoding='utf-8') as f:f.write(f'\n## Motion and audio extension\n\nSix further guides were added for motion direction/effects, kinetic typography, music scoring and Foley. The catalog now contains {total} skills. See [motion-audio-skills.md](motion-audio-skills.md) and config/motion-audio-skills.lock.json. The 54-skill installation above remains a preserved historical batch.\n')
agents=root/'AGENTS.md';agent_text=agents.read_text(encoding='utf-8')
if 'Music scoring and Foley extension' not in agent_text:
 with agents.open('a',encoding='utf-8') as f:f.write('\nMusic scoring and Foley extension: see [motion-audio-skills.md](documentation/motion-audio-skills.md). Use the installed motion/cue-sheet guides with the pinned local render stack. Sound remains the default for new original music, SFX and ambience; keep separate stems where useful and perform sync/loudness/listening QA. This does not authorize protected-music reconstruction, external protected-music fetching, extra runtimes or provider/account changes.\n')
print(json.dumps({'added':len(manifest),'total':total,'issues':issues,'preservedExistingFiles':len(before['skills'])},indent=2))
