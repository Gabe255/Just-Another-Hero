"""Cel-shaded previews of armored_hero.blend (EEVEE; needs a display, e.g. xvfb-run).

Run: xvfb-run -a blender -b BLEND -P render.py -- OUT_DIR [frame]
Toon look is preview-only: Principled materials stay untouched in the exported GLB.
"""
import bpy, sys, math
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
OUT = args[0]; FRAME = int(args[1]) if len(args) > 1 else 1
sc = bpy.context.scene; sc.render.engine = "BLENDER_EEVEE"; sc.frame_set(FRAME)
sc.eevee.use_bloom = True; sc.eevee.bloom_intensity = 0.06; sc.eevee.bloom_threshold = 1.2
sc.view_settings.view_transform = "Standard"
sc.render.resolution_x, sc.render.resolution_y = 720, 960; sc.render.film_transparent = False
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.03, 0.045, 0.11, 1)

def toon(m):
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    col = tuple(b.inputs["Base Color"].default_value); out = nt.nodes["Material Output"]
    if b.inputs["Emission Strength"].default_value > 0:
        e = nt.nodes.new("ShaderNodeEmission"); e.inputs[0].default_value = col; e.inputs[1].default_value = 1.5
        nt.links.new(e.outputs[0], out.inputs[0]); return
    d = nt.nodes.new("ShaderNodeBsdfDiffuse"); s2r = nt.nodes.new("ShaderNodeShaderToRGB")
    ramp = nt.nodes.new("ShaderNodeValToRGB"); ramp.color_ramp.interpolation = "CONSTANT"
    el = ramp.color_ramp.elements; el[0].position = 0.0; el[0].color = (0.32, 0.34, 0.45, 1)
    el[1].position = 0.18; el[1].color = (0.75, 0.78, 0.88, 1)
    e3 = el.new(0.55); e3.color = (1.15, 1.15, 1.2, 1)
    mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"; mix.inputs[0].default_value = 1
    lift = tuple(max(c, 0.045) for c in col[:3]) + (1,)  # keep black armor readable, not a void
    mix.inputs[6].default_value = lift
    em = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(d.outputs[0], s2r.inputs[0]); nt.links.new(s2r.outputs[0], ramp.inputs[0])
    nt.links.new(ramp.outputs[0], mix.inputs[7]); nt.links.new(mix.outputs[2], em.inputs[0])
    # graphite/silver rim highlight from a fresnel term so plates read against the dark background
    fr = nt.nodes.new("ShaderNodeLayerWeight"); fr.inputs[0].default_value = 0.25
    rr = nt.nodes.new("ShaderNodeValToRGB"); rr.color_ramp.interpolation = "CONSTANT"
    rr.color_ramp.elements[0].color = (0, 0, 0, 1); rr.color_ramp.elements[1].position = 0.75
    rr.color_ramp.elements[1].color = (0.05, 0.12, 0.3, 1)
    add = nt.nodes.new("ShaderNodeMix"); add.data_type = "RGBA"; add.blend_type = "ADD"; add.inputs[0].default_value = 1
    nt.links.new(fr.outputs["Facing"], rr.inputs[0]); nt.links.new(mix.outputs[2], add.inputs[6]); nt.links.new(rr.outputs[0], add.inputs[7])
    nt.links.new(add.outputs[2], em.inputs[0]); nt.links.new(em.outputs[0], out.inputs[0])
for m in bpy.data.materials: toon(m)

body = bpy.data.objects["ArmoredHero"]
ink = bpy.data.materials.new("Ink"); ink.use_nodes = True; ink.use_backface_culling = True
nt = ink.node_tree; e = nt.nodes.new("ShaderNodeEmission"); e.inputs[0].default_value = (0.005, 0.005, 0.01, 1)
nt.links.new(e.outputs[0], nt.nodes["Material Output"].inputs[0])
body.data.materials.append(ink)
sol = body.modifiers.new("ink", "SOLIDIFY"); sol.thickness = 0.006; sol.offset = 1; sol.use_flip_normals = True
sol.material_offset = len(body.data.materials) - 1; sol.use_rim = False

bpy.ops.object.light_add(type="SUN", rotation=(math.radians(50), 0, math.radians(-35))); bpy.context.object.data.energy = 3
bpy.ops.object.light_add(type="SUN", rotation=(math.radians(60), 0, math.radians(150))); bpy.context.object.data.energy = 0.8
bpy.ops.object.camera_add(); cam = bpy.context.object; sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 2.15
target = Vector((0, 0.02, 0.98))
views = {"front": 0, "three_quarter": 35, "side": 90, "back": 180}
for name, az in views.items():
    a = math.radians(az); d = Vector((math.sin(a), -math.cos(a), 0.12)).normalized()
    cam.location = target + d * 6
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = "%s/%s_f%02d.png" % (OUT, name, FRAME); bpy.ops.render.render(write_still=True)
print("RENDER_OK")
