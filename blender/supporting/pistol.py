"""Stylised compact pistol prop, modelled in the attach-bone frame (cm): origin where the fist holds the
grip top, +Y along the barrel, +Z out of the slide top. Exported without Y-up conversion so the GLB's
local axes equal the GunHand / GunHolster bone axes in Godot.
  blender -b --python blender/supporting/pistol.py
"""
import bpy, bmesh
from pathlib import Path
bpy.ops.wm.read_factory_settings(use_empty=True)
mats = {}
for name, hexv in [("Grip", "1b1b20"), ("Slide", "4b4b5c"), ("Frame", "2d2d36")]:
    m = bpy.data.materials.new(name); c = tuple(int(hexv[i:i+2], 16) / 255 for i in (0, 2, 4))
    m.diffuse_color = (*[x ** 2.2 for x in c], 1); m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*[x ** 2.2 for x in c], 1)
    m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = .45
    mats[name] = m
bm = bmesh.new()
def box(mat, lo, hi, slant=0.0):
    (x0, y0, z0), (x1, y1, z1) = lo, hi
    vs = [bm.verts.new((x, y + (slant * (z1 - z) if slant else 0), z)) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]
    for f in [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]:
        bm.faces.new([vs[i] for i in f]).material_index = list(mats).index(mat)
box("Slide", (-1.25, -3.2, 0), (1.25, 16.2, 3.4))           # slide + barrel
box("Frame", (-1.15, -2.6, -1.0), (1.15, 12.5, 0))          # frame under slide
box("Grip", (-1.35, -2.8, -8.6), (1.35, 1.6, -0.6), -0.32)  # raked grip
box("Frame", (-0.9, 1.6, -2.6), (0.9, 6.2, -2.0))           # trigger guard
box("Frame", (-0.35, 2.6, -2.0), (0.35, 3.2, -0.9))         # trigger
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Pistol"); bm.to_mesh(me); bm.free()
for m in mats.values(): me.materials.append(m)
ob = bpy.data.objects.new("Pistol", me); bpy.context.scene.collection.objects.link(ob)
ob.scale = (.01, .01, .01)
bev = ob.modifiers.new("Bevel", "BEVEL"); bev.width = .25; bev.segments = 2
bpy.context.view_layer.objects.active = ob; ob.select_set(True)
bpy.ops.object.transform_apply(scale=True)
out = Path.cwd() / "game/assets/supporting/Pistol.glb"
bpy.ops.export_scene.gltf(filepath=str(out), export_format="GLB", use_selection=True, export_yup=False, export_apply=True)
bpy.ops.wm.save_as_mainfile(filepath=str(Path.cwd() / "blender/supporting/Pistol.blend"), compress=True)
print("PISTOL", len(me.polygons), "faces")
