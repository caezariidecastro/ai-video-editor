"""Original, small EEVEE smoke scene. No user startup, assets or add-ons."""
import bpy, sys, json, time
from pathlib import Path
from mathutils import Vector

start = time.perf_counter()
output = Path(sys.argv[sys.argv.index('--') + 1])
assert bpy.app.version[:3] == (4, 5, 18), bpy.app.version_string
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE_NEXT'
scene.render.resolution_x, scene.render.resolution_y = 640, 360
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'
scene.render.filepath = str(output)
scene.render.threads_mode = 'FIXED'
scene.render.threads = 2
scene.eevee.taa_render_samples = 8
scene.world.color = (0.12, 0.12, 0.12)
bpy.ops.mesh.primitive_cube_add(location=(0, 0, 0), rotation=(0.25, 0.1, 0.4))
cube = bpy.context.object
material = bpy.data.materials.new('BytesStudioBlue')
material.diffuse_color = (0.025, 0.19, 0.8, 1)
material.use_nodes = True
material.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = material.diffuse_color
material.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = 0.4
cube.data.materials.append(material)
bpy.ops.object.camera_add(location=(5, -7, 5))
camera = bpy.context.object
camera.rotation_euler = (Vector((0,0,0))-camera.location).to_track_quat('-Z','Y').to_euler()
camera.data.lens = 48
scene.camera = camera
bpy.ops.object.light_add(type='AREA', location=(3, -4, 6))
bpy.context.object.data.energy = 1100
bpy.context.object.data.size = 5
bpy.context.object.rotation_euler = (Vector((0,0,0))-bpy.context.object.location).to_track_quat('-Z','Y').to_euler()
output.parent.mkdir(parents=True, exist_ok=True)
render_start = time.perf_counter()
bpy.ops.render.render(write_still=True)
result = dict(version=bpy.app.version_string, python=sys.version, executable=sys.executable,
              bpyImported=True, engine=scene.render.engine, width=640, height=360,
              objects=[o.type for o in scene.objects], renderSeconds=time.perf_counter()-render_start,
              scriptSeconds=time.perf_counter()-start, output=str(output))
output.with_suffix('.json').write_text(json.dumps(result,indent=2))
print('BYTESSTUDIO_BLENDER_RESULT '+json.dumps(result))
