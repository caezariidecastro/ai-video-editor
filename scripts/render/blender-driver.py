"""Reviewed local Blender entrypoint. The registered project source remains executable code."""
import bpy
import json
import runpy
import sys
import hashlib
from pathlib import Path

manifest = json.loads(Path(sys.argv[sys.argv.index('--') + 1]).read_text(encoding='utf-8-sig'))
source = Path(manifest['sourcePath'])
if source.suffix == '.py':
    runpy.run_path(str(source), run_name='__bytesstudio_scene__')
scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE_NEXT'
scene.render.resolution_x = manifest['width']
scene.render.resolution_y = manifest['height']
scene.render.resolution_percentage = 100
scene.render.fps = manifest['frameRate']
scene.render.fps_base = 1.0
scene.render.threads_mode = 'FIXED'
scene.render.threads = 2
scene.frame_start = manifest['startFrame']
scene.frame_end = manifest['endFrame']
scene.eevee.taa_render_samples = 8 if manifest['preset'] != 'final' else 32
output = Path(manifest['outputDirectory']) / manifest['outputFile']
if manifest['operation'] == 'frame':
    scene.frame_set(manifest['startFrame'])
    scene.render.image_settings.file_format = 'PNG'
    scene.render.filepath = str(output)
    bpy.ops.render.render(write_still=True)
else:
    frame_directory = output.with_suffix('.frames')
    frame_directory.mkdir(exist_ok=True)
    receipt_path = frame_directory / 'frames.json'
    receipt = json.loads(receipt_path.read_text()) if receipt_path.exists() else {}
    scene.render.image_settings.file_format = 'PNG'
    for frame in range(scene.frame_start, scene.frame_end + 1):
        destination = frame_directory / f'frame-{frame:06d}.png'
        if destination.is_symlink():
            raise RuntimeError('Frame destination must not be a symlink')
        if destination.exists() and receipt.get(str(frame)) == hashlib.sha256(destination.read_bytes()).hexdigest():
            continue
        if destination.exists():
            raise RuntimeError('Unverified frame exists; preserve it and choose a new output version')
        scene.frame_set(frame)
        scene.render.filepath = str(destination)
        bpy.ops.render.render(write_still=True)
        receipt[str(frame)] = hashlib.sha256(destination.read_bytes()).hexdigest()
        temporary = receipt_path.with_suffix('.tmp')
        temporary.write_text(json.dumps(receipt, indent=2))
        temporary.replace(receipt_path)
print(json.dumps(dict(bpy=True, python=sys.version, version=bpy.app.version_string, engine=scene.render.engine, output=str(output))))
