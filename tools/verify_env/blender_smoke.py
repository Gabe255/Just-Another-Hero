"""Smoke test: build a 2-bone rigged mesh with one action, render a PNG, save .blend, export GLB.
Run: blender -b --python-exit-code 1 -P blender_smoke.py -- OUT_DIR"""
import bpy, sys, math
out = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
# mesh: a cube "body" skinned to a 2-bone armature
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 1)); body = bpy.context.object
body.scale = (0.4, 0.3, 1); bpy.ops.object.transform_apply(scale=True)
m = bpy.data.materials.new("mat"); m.use_nodes = True
m.node_tree.nodes["Principled BSDF"].inputs[0].default_value = (0.8, 0.4, 0.2, 1); body.data.materials.append(m)
bpy.ops.object.armature_add(location=(0, 0, 0.5)); arm = bpy.context.object
bpy.ops.object.mode_set(mode="EDIT")
b1 = arm.data.edit_bones[0]; b1.head = (0, 0, 0); b1.tail = (0, 0, 0.5)
b2 = arm.data.edit_bones.new("Top"); b2.head = (0, 0, 0.5); b2.tail = (0, 0, 1); b2.parent = b1
bpy.ops.object.mode_set(mode="OBJECT")
body.select_set(True); arm.select_set(True); bpy.context.view_layer.objects.active = arm
bpy.ops.object.parent_set(type="ARMATURE_AUTO")
# animation: bend Top bone over 24 frames
arm.animation_data_create(); bpy.ops.object.mode_set(mode="POSE")
pb = arm.pose.bones["Top"]; pb.rotation_mode = "XYZ"
for f, a in ((1, 0), (12, 40), (24, 0)):
    pb.rotation_euler = (math.radians(a), 0, 0); pb.keyframe_insert("rotation_euler", frame=f)
bpy.ops.object.mode_set(mode="OBJECT"); arm.animation_data.action.name = "Bend"
sc.frame_start, sc.frame_end = 1, 24
# camera + light + render
bpy.ops.object.camera_add(location=(4, -4, 3), rotation=(math.radians(65), 0, math.radians(45))); sc.camera = bpy.context.object
bpy.ops.object.light_add(type="SUN", rotation=(0.6, 0.3, 0))
sc.render.engine = "CYCLES"; sc.cycles.device = "CPU"; sc.cycles.samples = 8; sc.cycles.use_denoising = False
sc.render.resolution_x = sc.render.resolution_y = 256; sc.render.film_transparent = True
sc.frame_set(12); sc.render.filepath = out + "/preview.png"; bpy.ops.render.render(write_still=True)
bpy.ops.wm.save_as_mainfile(filepath=out + "/test.blend")
bpy.ops.export_scene.gltf(filepath=out + "/test.glb", export_format="GLB", export_animations=True)
print("SCRIPT_OK")
