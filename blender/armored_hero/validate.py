"""Validates armored_hero.blend + .glb. Run: blender -b BLEND -P validate.py -- GLB
Prints VALID lines; exits 1 on any failure."""
import bpy, sys, math
from mathutils import Vector
glb = sys.argv[sys.argv.index("--") + 1]; fail = []
body, rig = bpy.data.objects["ArmoredHero"], bpy.data.objects["ArmoredHero_Rig"]
me = body.data; bones = {b.name for b in rig.data.bones}
tris = sum(len(p.vertices) - 2 for p in me.polygons)
print("VALID mesh verts=%d faces=%d tris=%d materials=%s" % (len(me.vertices), len(me.polygons), tris, [m.name for m in me.materials]))
unweighted = sum(1 for v in me.vertices if sum(g.weight for g in v.groups if body.vertex_groups[g.group].name in bones) < 0.999)
stray = [g.name for g in body.vertex_groups if g.name not in bones]
print("VALID weights unweighted_verts=%d stray_groups=%s" % (unweighted, stray))
if unweighted or stray: fail.append("weights")
nonmanifold_ngons = sum(1 for p in me.polygons if len(p.vertices) > 8)
print("VALID topology polys>8_sides=%d uv_layers=%d" % (nonmanifold_ngons, len(me.uv_layers)))
if not me.uv_layers: fail.append("uv")
print("VALID rig bones=%d humanoid=%s" % (len(bones), all(b in bones for b in ("Hips","Spine","Spine2","Neck","Head","UpperArm.L","ForeArm.R","Hand.L","UpLeg.R","Leg.L","Foot.R"))))
act = rig.animation_data.action
f0, f1 = act.frame_range
loops = all(abs(fc.evaluate(f0) - fc.evaluate(f1)) < 1e-5 for fc in act.fcurves)
print("VALID action name=%s frames=%s first_equals_last=%s" % (act.name, (f0, f1), loops))
if not loops: fail.append("loop")
# pose test: move every limb; each vertex must follow exactly one bone (rigid armor) -> no vertex left at rest position
bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode="POSE")
rig.pose.bones["UpperArm.L"].rotation_euler = (0, 0, math.radians(70)); rig.pose.bones["ForeArm.L"].rotation_euler = (math.radians(-60), 0, 0)
rig.pose.bones["UpLeg.R"].rotation_euler = (math.radians(-50), 0, 0); rig.pose.bones["Leg.R"].rotation_euler = (math.radians(70), 0, 0)
rig.pose.bones["Head"].rotation_euler = (0, 0, math.radians(30)); rig.pose.bones["Wing.L"].rotation_euler = (0, 0, math.radians(-40))
bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
ev = body.evaluated_get(dg).data
moved = {}
for v in me.vertices:
    g = max(v.groups, key=lambda g: g.weight); name = body.vertex_groups[g.group].name
    if (ev.vertices[v.index].co - v.co).length > 1e-3: moved[name] = moved.get(name, 0) + 1
for b in ("UpperArm.L", "ForeArm.L", "Hand.L", "UpLeg.R", "Leg.R", "Foot.R", "Head", "Wing.L"):
    print("VALID pose %s moved_verts=%d" % (b, moved.get(b, 0)))
    if not moved.get(b): fail.append("pose " + b)
bpy.ops.object.mode_set(mode="OBJECT")
# glb re-import
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
bpy.ops.import_scene.gltf(filepath=glb)
arms = [o for o in bpy.data.objects if o.type == "ARMATURE"]; meshes = [o for o in bpy.data.objects if o.type == "MESH" and o.name != "Icosphere"]  # Icosphere = importer bone shape, not in the file
gb = len(arms[0].data.bones) if arms else 0
acts = [a.name for a in bpy.data.actions if "Idle" in a.name]
print("VALID glb mesh_names=%s" % [o.name for o in meshes])
print("VALID glb armatures=%d bones=%d meshes=%d skinned=%s actions=%s" % (len(arms), gb, len(meshes), bool(meshes and meshes[0].find_armature()), acts))
if gb != len(bones) or not acts: fail.append("glb")
print("VALID RESULT", "PASS" if not fail else "FAIL " + ",".join(fail)); sys.exit(1 if fail else 0)
