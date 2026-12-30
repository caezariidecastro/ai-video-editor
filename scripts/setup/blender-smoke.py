import bpy

scene = bpy.context.scene

scene.render.engine = "BLENDER_EEVEE_NEXT"

scene.render.resolution_x = 640
scene.render.resolution_y = 360
scene.render.resolution_percentage = 100

scene.render.image_settings.file_format = "PNG"

scene.render.filepath = (
    "C:/BytesStudio/reports/phase-2/blender-test.png"
)

if hasattr(scene, "eevee"):
    if hasattr(scene.eevee, "taa_render_samples"):
        scene.eevee.taa_render_samples = 8

cube = bpy.data.objects.get("Cube")

if cube:
    material = bpy.data.materials.new("BytesStudioBlue")
    material.diffuse_color = (0.03, 0.25, 0.85, 1.0)
    cube.data.materials.append(material)
    cube.rotation_euler = (0.3, 0.2, 0.5)

bpy.ops.render.render(write_still=True)

print("BYTESSTUDIO EEVEE RENDER COMPLETE")
