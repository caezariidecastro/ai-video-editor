"""Prepare pinned instruction-only installations and retain full source review text."""
import json,zipfile,re,hashlib,sys
from pathlib import Path
sys.stdout.reconfigure(encoding='utf-8')
root=Path(__file__).resolve().parents[2];record=root/'reports/skills-install/20261229'
repos={r['repository']:r for r in json.loads((record/'repositories.json').read_text(encoding='utf-8-sig'))}
selection={
 'greensock/gsap-skills':['skills/'+n for n in ['gsap-plugins','gsap-scrolltrigger','gsap-react','gsap-frameworks']],
 'cloudai-x/threejs-skills':['skills/'+n for n in ['threejs-asset-pipeline','threejs-audio','threejs-exporters','threejs-interaction','threejs-labels','threejs-loaders','threejs-performance','threejs-postprocessing','threejs-shaders','threejs-textures']],
 'arjun988/blender-skills':['.claude/skills/'+n for n in ['blender-modeler','hard-surface','prop-artist','environment-artist','character-artist','sculpting','retopology','uv-workflow','materials','texture-workflow','lighting','rendering','lookdev','asset-optimization','export-pipeline','qa-review','realistic-style','stylized-style','animation','rigging','camera-cinematography','compositing','geometry-nodes','scene-assembly']],
 'microsoft/playwright-cli':['skills/playwright-cli'],
 'openai/skills':['skills/.curated/screenshot','skills/.curated/transcribe'],
 'HKUDS/CLI-Anything':['skills/'+n for n in ['cli-anything-audacity','cli-anything-inkscape','cli-anything-kdenlive','cli-anything-krita','cli-anything-obs-studio']],
 'iamaanahmad/agents-video-editing-skills':['skills/'+n for n in ['audio-mixing','captions-subtitles','platform-export','video-qa','thumbnails','vertical-shorts','screen-recording-demos']],
 'n0an/ffmpeg-skill':['ffmpeg'],
}
items=[]
for repository,paths in selection.items():
 repo=repos[repository]
 with zipfile.ZipFile(repo['archive']) as archive:
  prefix=archive.namelist()[0].split('/')[0]+'/'
  for path in paths:
   data=archive.read(prefix+path+'/SKILL.md');text=data.decode('utf-8-sig')
   front=text.split('---',2)[1] if text.startswith('---') else ''
   match=re.search(r'^name:\s*["\']?([a-z0-9-]+)',front,re.M)
   if not match:raise ValueError('Invalid name: '+path)
   name=match.group(1)
   if name!=path.split('/')[-1]:raise ValueError('Folder/name mismatch: '+path)
   if (root/'.agents/skills'/name).exists():raise ValueError('Already exists: '+name)
   review=record/'reviews'/repository.replace('/','--')/path
   review.mkdir(parents=True,exist_ok=True);(review/'SKILL.md').write_bytes(data)
   files=[]
   for member in archive.infolist():
    if member.filename.startswith(prefix+path+'/') and not member.is_dir():
     local=member.filename.removeprefix(prefix+path+'/')
     if '..' in Path(local).parts:raise ValueError('Unsafe source path')
     files.append({'path':local,'bytes':member.file_size,'sha256':hashlib.sha256(archive.read(member)).hexdigest()})
     if local.endswith(('.py','.ps1','.sh','.mjs','.cjs','.js','.ts','.yaml','.yml','.json')):
      target=review/local;target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(archive.read(member))
   conditional=[]
   if repository=='HKUDS/CLI-Anything':conditional=['Additional cli-anything Python harness not installed or activated; native desktop applications unchanged']
   if name=='transcribe':conditional=['Optional OpenAI API workflow; SDK/key and authorization for paid use/private upload required before use; no API called']
   if repository=='arjun988/blender-skills':conditional=['MCP-oriented upstream guide; local compatibility note routes recipes to reviewed bpy on Blender 4.5.18; no MCP server installed','Legacy EEVEE settings require API inspection before use']
   if name=='threejs-asset-pipeline':conditional=['gltf-transform optional CLI not installed; use only after separate runtime review']
   if name in ('gsap-react','gsap-frameworks'):conditional=['Framework-specific examples apply only to projects using that framework; no React/Vue/Svelte dependency installed']
   items.append(dict(name=name,repository=repository,path=path,commit=repo['commit'],sourceUrl=f'https://github.com/{repository}/tree/{repo["commit"]}/{path}',starsAtResearch=repo['stars'],license=repo['license'],upstreamSkillSha256=hashlib.sha256(data).hexdigest(),files=files,conditions=conditional,reviewFile=str(review/'SKILL.md')))
plan=dict(schemaVersion=1,scope='project-local instruction skills only',destination=str(root/'.agents/skills'),items=items,excluded=[
 {'source':'EL4CTEO/blender-skills','reason':'Current core targets Blender 5.2/5.3, incompatible with preserved 4.5.18 target'},
 {'source':'kajisho5/ffmpeg-skill','reason':'Guide requires a separate ffmpeg-skill runtime and tells agents to omit independent probing/verification; native FFmpeg recipe skill selected instead'},
 {'source':'kajisho5/blender-skill','reason':'Smaller overlapping toolkit; broader established Blender knowledge collection selected'},
 {'source':'arjun988/blender-skills / director, game genres and niche style packs','reason':'Core production, animation and scene skills selected; orchestration and unrelated game-genre packs omitted'},
 {'source':'Three.js WebXR, Rapier physics and React Three Fiber','reason':'Additional hardware/framework/runtime prerequisites outside this workstation baseline'},
 {'source':'ComfyUI, AudioCraft, Demucs and diffusion/model skills','reason':'Uninstalled ML runtimes, hardware restrictions and unnecessary model/tool downloads'},
 {'source':'Already installed HyperFrames, ImageGen, Sound, Canva, Figma and core GSAP/Three.js guides','reason':'Existing guides retained; no duplicates or upgrades'},
])
(record/'install-plan.json').write_text(json.dumps(plan,indent=2),encoding='utf-8')
scripts=[(i['name'],f['path'],f['bytes']) for i in items for f in i['files'] if f['path'].endswith(('.py','.ps1','.sh','.js','.mjs','.cjs'))]
print(json.dumps({'selected':len(items),'groups':{r:len(p) for r,p in selection.items()},'bundledScripts':scripts},indent=2))
