"""Sentinel security drone: armored pod, sensor visor, twin ducted rotors.
Blender Z-up, front = -Y (becomes +Z in Godot). Node names Eye, Rotor_L, Rotor_R are animated by game/sentinel.gd.
  blender -b --python blender/props/sentinel.py
"""
import bpy, math
from pathlib import Path
bpy.ops.wm.read_factory_settings(use_empty=True)
ROOT = Path(__file__).resolve().parents[2]

def mat(name, hexv, rough=.5, metal=0.0, emit=0.0):
    m = bpy.data.materials.new(name); c = [(int(hexv[i:i+2], 16) / 255) ** 2.2 for i in (0, 2, 4)]
    m.use_nodes = True; p = m.node_tree.nodes["Principled BSDF"]
    p.inputs["Base Color"].default_value = (*c, 1); p.inputs["Roughness"].default_value = rough; p.inputs["Metallic"].default_value = metal
    if emit: p.inputs["Emission Color"].default_value = (*c, 1); p.inputs["Emission Strength"].default_value = emit
    m.diffuse_color = (*c, 1); return m
HULL = mat("Hull_Armor", "1a2540", .4)
ACCENT = mat("Accent_Paint", "d33550", .45)
TRIM = mat("Trim_Metal", "596273", .35, .8)
EYE = mat("Eye_Energy", "ff4a3c", .3, 0, 3)
LENS = mat("Lens_Glass", "0d1a2a", .1)

def obj(name, mesh_op, m, loc=(0, 0, 0), scale=(1, 1, 1), rot=(0, 0, 0), bevel=0.0, subsurf=0, parent=None, **kw):
    mesh_op(location=loc, **kw); o = bpy.context.active_object; o.name = name
    o.scale = scale; o.rotation_euler = rot; o.data.materials.append(m)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel: b = o.modifiers.new("Bevel", "BEVEL"); b.width = bevel; b.segments = 3; b.limit_method = "ANGLE"
    if subsurf: s = o.modifiers.new("Sub", "SUBSURF"); s.levels = subsurf; s.render_levels = subsurf
    bpy.ops.object.shade_smooth()
    if parent: o.parent = parent
    return o

cube = bpy.ops.mesh.primitive_cube_add
cyl = bpy.ops.mesh.primitive_cylinder_add
sph = bpy.ops.mesh.primitive_uv_sphere_add
tor = bpy.ops.mesh.primitive_torus_add

# Armored pod: rounded wedge, nose lower than tail.
body = obj("Hull", cube, HULL, (0, 0, 0), (.36, .34, .2), bevel=.09, subsurf=1)
for v in body.data.vertices:
    if v.co.y < 0: v.co.z = v.co.z * .62 - .03; v.co.x *= .74   # nose tapers to a low snout
    elif v.co.z < 0: v.co.y -= .1                                 # tail undercut
plate = obj("TopPlate", cube, ACCENT, (0, .02, .185), (.27, .3, .035), rot=(.17, 0, 0), bevel=.03)
for v in plate.data.vertices:
    if v.co.y < 0: v.co.x *= .62
fin = obj("TailFin", cube, ACCENT, (0, .32, .34), (.022, .13, .14), bevel=.015)
for v in fin.data.vertices:
    if v.co.z > 0: v.co.y = v.co.y * .45 + .1            # swept back
obj("Antenna", cyl, TRIM, (.13, .26, .3), (.012, .012, .09), vertices=8)
# Two slanted eyes under a V brow, joined into one node so the game can recolour and squint them together.
obj("VisorFrame", cube, TRIM, (0, -.31, -.03), (.225, .06, .1), bevel=.03)
parts = [obj(f"E{k}", cube, EYE, (.105 * k, -.368, -.02), (.085, .014, .03), rot=(0, -.3 * k, 0), bevel=.01) for k in (-1, 1)]
for o in parts: bpy.context.view_layer.objects.active = o; o.select_set(True); bpy.ops.object.modifier_apply(modifier="Bevel")
bpy.ops.object.select_all(action="DESELECT")
for o in parts: o.select_set(True)
bpy.context.view_layer.objects.active = parts[0]; bpy.ops.object.join(); parts[0].name = "Eye"
bpy.context.scene.cursor.location = (0, -.368, -.02); bpy.ops.object.origin_set(type="ORIGIN_CURSOR"); bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
for k in (-1, 1):
    obj(f"Brow{k}", cube, ACCENT, (.125 * k, -.36, .055), (.135, .05, .026), rot=(0, -.3 * k, 0), bevel=.015)
    # Stun cannons under the cheeks.
    obj(f"Pod{k}", cube, HULL, (.27 * k, -.16, -.13), (.055, .15, .055), bevel=.025)
    obj(f"Barrel{k}", cyl, TRIM, (.27 * k, -.37, -.13), (.026, .026, .09), rot=(math.pi / 2, 0, 0), vertices=14)
    obj(f"Muzzle{k}", tor, ACCENT, (.27 * k, -.45, -.13), rot=(math.pi / 2, 0, 0), major_radius=.03, minor_radius=.01, major_segments=14, minor_segments=6)
# Chin sensor gimbal.
obj("Gimbal", cyl, TRIM, (0, -.16, -.2), (.07, .07, .05), vertices=16)
obj("Lens", sph, LENS, (0, -.2, -.25), (.075, .075, .075), segments=16, ring_count=10)
obj("LensRing", tor, ACCENT, (0, -.255, -.25), (1, 1, 1), rot=(math.pi / 2, 0, 0), major_radius=.05, minor_radius=.012, major_segments=16, minor_segments=6)
# Under-belly vents and skids.
for s in (-1, 1):
    obj(f"Vent{s}", cube, TRIM, (.17 * s, .06, -.205), (.07, .17, .02), bevel=.01)
    obj(f"Skid{s}", cube, TRIM, (.24 * s, 0, -.33), (.025, .3, .02), bevel=.012)
    obj(f"Strut{s}", cube, TRIM, (.24 * s, 0, -.27), (.02, .02, .06))

for s, side in ((-1, "L"), (1, "R")):
    x = .77 * s
    # Arm: tapered red pylon from body to duct.
    arm = obj(f"Arm_{side}", cube, ACCENT, (.39 * s, .03, .07), (.1, .09, .045), bevel=.025)
    for v in arm.data.vertices:
        if v.co.x * s < 0: v.co.z *= 1.5; v.co.y *= 1.4
    obj(f"Duct_{side}", tor, HULL, (x, 0, .1), (1, 1, 1), major_radius=.3, minor_radius=.055, major_segments=32, minor_segments=10)
    obj(f"DuctLip_{side}", tor, ACCENT, (x, 0, .16), (1, 1, 1), major_radius=.3, minor_radius=.025, major_segments=32, minor_segments=6)
    obj(f"Motor_{side}", cyl, TRIM, (x, 0, .06), (.06, .06, .09), vertices=16, bevel=.01)
    for k in range(4):   # stator struts holding the motor in the duct
        a = k * math.pi / 2 + math.pi / 4
        obj(f"Stator_{side}{k}", cube, TRIM, (x + .15 * math.cos(a), .15 * math.sin(a), .07), (.15, .012, .01), rot=(0, 0, a))
    bpy.ops.object.empty_add(location=(x, 0, .13)); rotor = bpy.context.active_object; rotor.name = f"Rotor_{side}"
    for k in range(3):
        a = k * 2 * math.pi / 3
        b = obj(f"Blade_{side}{k}", cube, TRIM, (0, 0, 0), (.13, .028, .006), rot=(.25, 0, 0), bevel=.005)
        b.location = (.13 * math.cos(a), .13 * math.sin(a), 0); b.rotation_euler = (.25, 0, a); b.parent = rotor
    obj(f"Hub_{side}", sph, ACCENT, (0, 0, 0), (.04, .04, .03), segments=12, ring_count=8, parent=rotor)
    obj(f"NavLight_{side}", sph, EYE, (x + .33 * s, 0, .1), (.022, .022, .022), segments=8, ring_count=6)

# Collapse to four draw nodes (Hull, Eye, Rotor_L, Rotor_R): the game animates only the last three.
def join(name, parts, origin):
    bpy.ops.object.select_all(action="DESELECT")
    for o in parts: o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.convert(target="MESH"); bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    bpy.ops.object.join(); o = bpy.context.active_object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.context.scene.cursor.location = origin; bpy.ops.object.origin_set(type="ORIGIN_CURSOR"); o.name = name
for side, s in (("L", -1), ("R", 1)):
    e = bpy.data.objects[f"Rotor_{side}"]; kids = list(e.children); e.name = "old"
    join(f"Rotor_{side}", kids, (.77 * s, 0, .13)); bpy.data.objects.remove(e)
join("Hull", [o for o in bpy.data.objects if o.type == "MESH" and o.name not in ("Eye", "Rotor_L", "Rotor_R")], (0, 0, 0))
bpy.ops.object.select_all(action="SELECT")
out = ROOT / "game/assets/supporting/Sentinel.glb"
bpy.ops.export_scene.gltf(filepath=str(out), export_format="GLB", use_selection=True, export_apply=True)
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "blender/props/Sentinel.blend"), compress=True)

# Review render: three-quarter front, flat light.
scn = bpy.context.scene; scn.render.engine = "CYCLES"; scn.cycles.samples = 24; scn.cycles.use_denoising = False; scn.render.resolution_x = 900; scn.render.resolution_y = 600
w = bpy.data.worlds.new("W"); scn.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.55, .62, .72, 1)
bpy.ops.object.light_add(type="SUN", rotation=(.8, .2, -.6)); bpy.context.active_object.data.energy = 4
bpy.ops.object.camera_add(location=(1.25, -2.7, .75)); cam = bpy.context.active_object; scn.camera = cam
c = cam.constraints.new("TRACK_TO"); bpy.ops.object.empty_add(location=(0, 0, 0)); c.target = bpy.context.active_object
scn.render.filepath = "/tmp/claude-0/s/501492526652/scratchpad/sentinel.png"; bpy.ops.render.render(write_still=True)
print("SENTINEL ok", sum(len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH"), "faces")
