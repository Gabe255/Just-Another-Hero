"""Disposable skinning fixture. Run in an empty directory with factory startup."""
from pathlib import Path
import bpy

base = Path.cwd() / "probe"
scene = bpy.context.scene
mesh = bpy.context.object
mesh.scale = (0.4, 0.4, 1)
mesh.location.z = 1
bpy.ops.object.armature_add()
rig = bpy.context.object
group = mesh.vertex_groups.new(name="Bone")
group.add(list(range(len(mesh.data.vertices))), 1, "REPLACE")
mesh.modifiers.new("Rig", "ARMATURE").object = rig
mesh.parent = rig
bone = rig.pose.bones[0]
bone.rotation_mode = "XYZ"
for frame, angle in [(1, 0), (13, 0.6), (25, 0)]:
    bone.rotation_euler.z = angle
    bone.keyframe_insert("rotation_euler", frame=frame)
scene.frame_end = 25
scene.frame_set(13)
scene.render.engine = "CYCLES"
scene.cycles.samples = 4
scene.cycles.use_denoising = False
scene.render.resolution_x = scene.render.resolution_y = 256
scene.render.filepath = str(base.with_suffix(".png"))
bpy.ops.wm.save_as_mainfile(filepath=str(base.with_suffix(".blend")))
bpy.ops.render.render(write_still=True)
bpy.ops.export_scene.gltf(filepath=str(base.with_suffix(".glb")), export_format="GLB")
