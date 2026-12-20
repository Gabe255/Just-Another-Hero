"""Armored Hero: builds rig + armor mesh, idle action, saves .blend and exports .glb.

Run: blender -b --python-exit-code 1 -P build.py -- OUT_DIR
Character faces -Y (Blender front view). Left side = +X. Units: metres (about 1.9 m tall).
Armor plates are rigid: each piece is weighted 100% to one bone, so plates never stretch.
"""
import bpy, bmesh, sys, math
from mathutils import Vector, Matrix

OUT = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
V = Vector

# ---------- materials (Principled for export; render.py swaps in toon shading) ----------
def mat(name, rgb, rough=0.5, metal=0.0, emit=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1); b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit:
        b.inputs["Emission Color"].default_value = (*rgb, 1); b.inputs["Emission Strength"].default_value = emit
    return m
M = {"black": mat("Armor_Black", (0.018, 0.02, 0.027), 0.45),
     "graphite": mat("Armor_Graphite", (0.075, 0.08, 0.095), 0.4, 0.3),
     "silver": mat("Armor_Silver", (0.42, 0.45, 0.5), 0.35, 0.6),
     "glow": mat("Energy_Blue", (0.04, 0.32, 1.0), 0.3, 0.0, 6.0)}

# ---------- skeleton (L side; R mirrored) ----------
B = {"Hips": (V((0, 0, 1.00)), V((0, 0, 1.10)), None),
     "Spine": (V((0, 0, 1.10)), V((0, 0, 1.24)), "Hips"),
     "Spine1": (V((0, 0, 1.24)), V((0, 0, 1.38)), "Spine"),
     "Spine2": (V((0, 0, 1.38)), V((0, 0, 1.56)), "Spine1"),
     "Neck": (V((0, 0, 1.56)), V((0, -0.01, 1.66)), "Spine2"),
     "Head": (V((0, -0.01, 1.66)), V((0, -0.01, 1.92)), "Neck")}
L = {"Shoulder": (V((0.04, 0, 1.51)), V((0.20, 0.0, 1.53)), "Spine2"),
     "UpperArm": (V((0.22, 0.0, 1.50)), V((0.30, 0.01, 1.22)), "Shoulder"),
     "ForeArm": (V((0.30, 0.01, 1.22)), V((0.35, -0.03, 0.97)), "UpperArm"),
     "Hand": (V((0.35, -0.03, 0.97)), V((0.37, -0.04, 0.86)), "ForeArm"),
     "UpLeg": (V((0.11, 0, 0.98)), V((0.135, 0.0, 0.55)), "Hips"),
     "Leg": (V((0.135, 0.0, 0.55)), V((0.145, 0.03, 0.12)), "UpLeg"),
     "Foot": (V((0.145, 0.03, 0.12)), V((0.15, -0.09, 0.035)), "Leg"),
     "Toes": (V((0.15, -0.09, 0.035)), V((0.15, -0.19, 0.035)), "Foot"),
     "Wing": (V((0.07, 0.17, 1.46)), V((0.22, 0.25, 1.70)), "Spine2")}
mx = lambda v: V((-v.x, v.y, v.z))
for n, (h, t, p) in L.items():
    B[n + ".L"] = (h, t, p and (p + ".L" if p in L else p))
    B[n + ".R"] = (mx(h), mx(t), p and (p + ".R" if p in L else p))

bpy.ops.object.armature_add(location=(0, 0, 0)); rig = bpy.context.object; rig.name = "ArmoredHero_Rig"
rig.data.name = "ArmoredHero_Skeleton"
bpy.ops.object.mode_set(mode="EDIT"); eb = rig.data.edit_bones; eb.remove(eb[0])
for n, (h, t, p) in B.items():
    b = eb.new(n); b.head, b.tail = h, t
for n, (h, t, p) in B.items():
    if p: eb[n].parent = eb[p]; eb[n].use_connect = (eb[p].tail - eb[n].head).length < 1e-4
bpy.ops.object.mode_set(mode="OBJECT")

# ---------- geometry helpers ----------
parts = []
def ring(c, X, Y, w, d, ch):
    hw, hd = w / 2, d / 2; cf = ch * min(hw, hd)
    pts = [(hw - cf, hd), (-hw + cf, hd), (-hw, hd - cf), (-hw, -hd + cf),
           (-hw + cf, -hd), (hw - cf, -hd), (hw, -hd + cf), (hw, hd - cf)]
    return [c + X * x + Y * y for x, y in pts]

def frame(a, b):
    z = (b - a).normalized()
    X = V((1, 0, 0)); X = (X - z * X.dot(z))
    X = X.normalized() if X.length > 1e-4 else V((0, 1, 0))
    Y = z.cross(X).normalized()
    if abs(Y.y) > 0.5 and Y.y > 0: Y = -Y          # depth axis points to the character's front (-Y)
    return z, X, Y

def loft(a, b, prof, m, bone, shift=V((0, 0, 0)), bevel=0.006, name="part"):
    """prof: [(t, w, d, chamfer, dx, dy)] along a->b; dx/dy offset in the ring plane (X side, Y front)."""
    z, X, Y = frame(a, b); verts, faces = [], []
    for t, w, d, ch, *o in prof:
        dx, dy = (o + [0, 0])[:2]
        verts += ring(a + (b - a) * t + X * dx + Y * dy + shift, X, Y, w, d, ch)
    n = len(prof)
    for r in range(n - 1):
        for i in range(8):
            j = (i + 1) % 8; faces.append((r * 8 + i, r * 8 + j, (r + 1) * 8 + j, (r + 1) * 8 + i))
    faces.append(tuple(range(7, -1, -1))); faces.append(tuple((n - 1) * 8 + i for i in range(8)))
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.validate()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); me.materials.append(M[m])
    if bevel:
        bv = o.modifiers.new("bev", "BEVEL"); bv.width = bevel; bv.segments = 2; bv.limit_method = "ANGLE"
        bv.angle_limit = math.radians(35); bv.harden_normals = False
    o["bone"] = bone; parts.append(o); return o

def seg(bone, prof, m, shift=V((0, 0, 0)), **k):
    h, t, _ = B[bone]; return loft(h, t, prof, m, bone, shift, name=bone + "_" + m, **k)

def strip(a, b, w, d, bone, m="glow"):
    return loft(a, b, [(0, w, d, 0.3), (1, w, d, 0.3)], m, bone, bevel=0.0015, name=bone + "_strip")

def side(s):
    """Build one side. s=+1 left, -1 right."""
    S = ".L" if s > 0 else ".R"; P = lambda v: V((v[0] * s, v[1], v[2]))
    # shoulder pauldron: layered silver dome plates + graphite under-plate
    sh = B["Shoulder" + S]
    loft(P((0.15, 0.0, 1.62)), P((0.29, 0.0, 1.43)), [(0, 0.10, 0.20, 0.7), (0.35, 0.20, 0.25, 0.6), (0.8, 0.20, 0.22, 0.5), (1, 0.13, 0.15, 0.6)], "silver", "UpperArm" + S, name="pauldron")
    loft(P((0.22, 0.0, 1.47)), P((0.31, 0.0, 1.36)), [(0, 0.17, 0.21, 0.5), (1, 0.12, 0.16, 0.6)], "graphite", "UpperArm" + S, name="pauldron_low")
    strip(P((0.255, -0.118, 1.55)), P((0.30, -0.10, 1.44)), 0.014, 0.01, "UpperArm" + S)
    loft(sh[0], sh[1], [(0.2, 0.12, 0.16, 0.5), (1, 0.12, 0.15, 0.5)], "black", "Shoulder" + S, name="trap")
    # arm
    seg("UpperArm" + S, [(0.05, 0.12, 0.13, 0.6), (0.45, 0.125, 0.13, 0.6), (1, 0.095, 0.10, 0.6)], "black")
    seg("UpperArm" + S, [(0.35, 0.085, 0.07, 0.5, 0.0, 0.045), (0.85, 0.07, 0.05, 0.5, 0.0, 0.035)], "graphite")
    seg("ForeArm" + S, [(0.0, 0.095, 0.10, 0.6), (0.2, 0.125, 0.125, 0.5), (0.75, 0.115, 0.11, 0.5), (1, 0.085, 0.085, 0.6)], "silver")
    seg("ForeArm" + S, [(0.08, 0.135, 0.06, 0.5, 0, -0.035), (0.7, 0.125, 0.05, 0.5, 0, -0.035)], "black")   # inner black sleeve
    fa = B["ForeArm" + S]; d = (fa[1] - fa[0])
    strip(fa[0] + d * 0.2 + V((0.064 * s, -0.01, 0)), fa[0] + d * 0.75 + V((0.06 * s, -0.012, 0)), 0.012, 0.014, "ForeArm" + S)
    strip(fa[0] + d * 0.25 + V((0.0, -0.066, 0)), fa[0] + d * 0.7 + V((0.0, -0.062, 0)), 0.03, 0.01, "ForeArm" + S)
    # fist: palm block, knuckle plate, four fingers, thumb
    seg("Hand" + S, [(0.0, 0.08, 0.095, 0.5), (0.6, 0.095, 0.105, 0.5), (1.0, 0.09, 0.095, 0.6)], "black")
    hh, ht, _ = B["Hand" + S]
    loft(hh + V((0.005 * s, -0.05, -0.02)), hh + V((0.008 * s, -0.06, -0.085)), [(0, 0.09, 0.03, 0.4), (1, 0.085, 0.03, 0.4)], "silver", "Hand" + S, name="knuckles")
    for i in range(4):
        x = (-0.032 + i * 0.021) * s
        loft(ht + V((x, -0.045, 0.02)), ht + V((x, -0.02, -0.03)), [(0, 0.019, 0.03, 0.6), (1, 0.018, 0.028, 0.6)], "black", "Hand" + S, name="finger", bevel=0.003)
    loft(hh + V((-0.045 * s, -0.04, -0.04)), hh + V((-0.035 * s, -0.07, -0.09)), [(0, 0.024, 0.026, 0.6), (1, 0.02, 0.022, 0.6)], "black", "Hand" + S, name="thumb", bevel=0.003)
    strip(hh + V((0.0, -0.082, -0.03)), hh + V((0.0, -0.088, -0.075)), 0.05, 0.006, "Hand" + S)
    # leg
    seg("UpLeg" + S, [(0.0, 0.20, 0.21, 0.6), (0.3, 0.195, 0.20, 0.6), (1, 0.135, 0.14, 0.6)], "black")
    seg("UpLeg" + S, [(0.08, 0.11, 0.06, 0.5, 0.045 * s, 0.085), (0.55, 0.10, 0.05, 0.5, 0.04 * s, 0.08), (0.85, 0.07, 0.04, 0.5, 0.025 * s, 0.06)], "silver")
    seg("UpLeg" + S, [(0.1, 0.05, 0.12, 0.5, 0.085 * s, 0.0), (0.7, 0.04, 0.1, 0.5, 0.068 * s, 0.0)], "graphite")
    ul = B["UpLeg" + S]; d = ul[1] - ul[0]
    strip(ul[0] + d * 0.12 + V((0.03 * s, -0.115, 0)), ul[0] + d * 0.55 + V((0.024 * s, -0.106, 0)), 0.014, 0.01, "UpLeg" + S)
    lg = B["Leg" + S]; d = lg[1] - lg[0]
    loft(lg[0] + V((0, -0.065, 0.06)), lg[0] + V((0, -0.08, -0.07)), [(0, 0.10, 0.04, 0.6), (0.5, 0.12, 0.05, 0.5), (1, 0.09, 0.04, 0.6)], "silver", "Leg" + S, name="kneecap")
    seg("Leg" + S, [(0.0, 0.13, 0.14, 0.6), (0.35, 0.145, 0.16, 0.6), (1, 0.11, 0.12, 0.6)], "black")
    seg("Leg" + S, [(0.15, 0.14, 0.05, 0.5, 0, 0.08), (0.45, 0.155, 0.06, 0.5, 0, 0.09), (0.95, 0.125, 0.05, 0.5, 0, 0.075)], "silver")
    strip(lg[0] + d * 0.25 + V((0.05 * s, -0.115, 0)), lg[0] + d * 0.85 + V((0.045 * s, -0.098, 0)), 0.012, 0.01, "Leg" + S)
    strip(lg[0] + d * 0.3 + V((-0.07 * s, 0.0, 0)), lg[0] + d * 0.8 + V((-0.06 * s, 0.0, 0)), 0.008, 0.03, "Leg" + S)
    # boot: thick sole, black shell, silver toe cap and heel, glow band
    fh, ft, _ = B["Foot" + S]; th, tt, _ = B["Toes" + S]
    loft(V((0.15 * s, 0.06, 0.0)), V((0.15 * s, -0.22, 0.0)), [(0, 0.12, 0.05, 0.4, 0, -0.02), (0.6, 0.135, 0.05, 0.4, 0, -0.02), (1, 0.11, 0.05, 0.6, 0, -0.02)], "graphite", "Foot" + S, name="sole")
    loft(V((0.148 * s, 0.05, 0.05)), V((0.15 * s, -0.12, 0.06)), [(0, 0.12, 0.12, 0.5), (0.5, 0.13, 0.13, 0.5), (1, 0.125, 0.09, 0.5)], "black", "Foot" + S, name="boot")
    loft(V((0.15 * s, -0.10, 0.055)), V((0.15 * s, -0.215, 0.04)), [(0, 0.13, 0.085, 0.5), (1, 0.105, 0.06, 0.7)], "silver", "Toes" + S, name="toecap")
    loft(V((0.148 * s, 0.07, 0.09)), V((0.148 * s, 0.03, 0.09)), [(0, 0.11, 0.10, 0.6), (1, 0.13, 0.12, 0.5)], "silver", "Foot" + S, name="heel")
    strip(V((0.214 * s, 0.02, 0.035)), V((0.214 * s, -0.17, 0.03)), 0.008, 0.016, "Foot" + S)
    strip(V((0.15 * s, -0.135, 0.105)), V((0.15 * s, -0.165, 0.09)), 0.09, 0.008, "Toes" + S)
    # folded glide wing: root arm + three blades with glowing leading edges
    wh, wt, _ = B["Wing" + S]
    loft(wh, wh + (wt - wh) * 0.45, [(0, 0.05, 0.06, 0.5), (1, 0.04, 0.05, 0.5)], "silver", "Wing" + S, name="wing_root")
    for i, (ang, ln) in enumerate(((0.0, 0.40), (0.3, 0.36), (0.6, 0.31))):
        base = wh + (wt - wh) * 0.4 + V((0.01 * s * i, 0.012 * i, -0.015 * i))
        tip = base + V((math.sin(2.35 + ang) * s * ln, 0.04 + 0.015 * i, math.cos(2.35 + ang) * ln))
        loft(base, tip, [(0, 0.075, 0.016, 0.3), (0.7, 0.06, 0.014, 0.3), (1, 0.012, 0.01, 0.2)], "graphite", "Wing" + S, name="blade", bevel=0.003)
        strip(base + (tip - base) * 0.1 + V((0, -0.006, 0)) + (V((-0.03 * s, 0, 0.0))), tip + V((0, -0.006, 0)), 0.008, 0.006, "Wing" + S)
    # back thruster
    loft(V((0.08 * s, 0.16, 1.26)), V((0.085 * s, 0.17, 1.15)), [(0, 0.06, 0.06, 0.9), (1, 0.07, 0.07, 0.9)], "silver", "Spine2", name="thruster")
    loft(V((0.085 * s, 0.17, 1.152)), V((0.085 * s, 0.17, 1.142)), [(0, 0.05, 0.05, 0.9), (1, 0.05, 0.05, 0.9)], "glow", "Spine2", name="thruster_glow", bevel=0)

for s in (1, -1): side(s)

# ---------- core: pelvis, abdomen, chest, back pack, neck ----------
seg("Hips", [(-0.4, 0.30, 0.20, 0.6), (0.4, 0.33, 0.21, 0.6), (1.0, 0.30, 0.19, 0.6)], "black")
loft(V((0, 0, 1.07)), V((0, 0, 1.13)), [(0, 0.345, 0.225, 0.6), (1, 0.34, 0.22, 0.6)], "silver", "Hips", name="belt")
loft(V((0, -0.11, 1.07)), V((0, -0.115, 1.13)), [(0, 0.07, 0.02, 0.5), (1, 0.07, 0.02, 0.5)], "glow", "Hips", name="buckle", bevel=0.002)
loft(V((0, -0.095, 1.06)), V((0, -0.085, 0.93)), [(0, 0.12, 0.04, 0.6), (1, 0.06, 0.035, 0.7)], "graphite", "Hips", name="codpiece")
for z0, z1, w in ((1.13, 1.24, 0.29), (1.25, 1.37, 0.31)):
    loft(V((0, 0, z0)), V((0, 0, z1)), [(0, w, 0.19, 0.6), (0.5, w + 0.015, 0.2, 0.6), (1, w, 0.19, 0.6)], "black", "Spine" if z0 < 1.2 else "Spine1", name="abs")
    for x in (-0.055, 0.055):
        loft(V((x, -0.1, z0 + 0.01)), V((x, -0.1, z1 - 0.01)), [(0, 0.085, 0.025, 0.5), (1, 0.09, 0.025, 0.5)], "graphite", "Spine" if z0 < 1.2 else "Spine1", name="abplate", bevel=0.004)
    for x in (-0.135, 0.135):
        strip(V((x, -0.07, z0 + 0.02)), V((x * 1.06, -0.075, z1 - 0.02)), 0.012, 0.012, "Spine" if z0 < 1.2 else "Spine1")
seg("Spine2", [(0.0, 0.33, 0.21, 0.6), (0.45, 0.44, 0.27, 0.6), (0.85, 0.44, 0.25, 0.6), (1.0, 0.34, 0.2, 0.6)], "black")
for s in (1, -1):   # pec plates angled into a V, glow lines beneath and a sternum V
    loft(V((0.03 * s, -0.12, 1.53)), V((0.15 * s, -0.115, 1.44)), [(0, 0.12, 0.035, 0.5), (0.6, 0.15, 0.04, 0.5), (1, 0.10, 0.03, 0.6)], "graphite", "Spine2", name="pec", bevel=0.005)
    strip(V((0.03 * s, -0.142, 1.445)), V((0.17 * s, -0.128, 1.40)), 0.014, 0.008, "Spine2")
    strip(V((0.008 * s, -0.142, 1.53)), V((0.06 * s, -0.142, 1.47)), 0.012, 0.008, "Spine2")
    strip(V((0.19 * s, -0.08, 1.50)), V((0.205 * s, -0.06, 1.42)), 0.01, 0.02, "Spine2")
loft(V((0, 0.12, 1.52)), V((0, 0.13, 1.22)), [(0, 0.26, 0.07, 0.6), (0.5, 0.24, 0.08, 0.6), (1, 0.18, 0.06, 0.7)], "graphite", "Spine2", name="backpack")
for x in (-0.05, 0.05):
    strip(V((x, 0.172, 1.48)), V((x, 0.18, 1.30)), 0.022, 0.008, "Spine2")
seg("Neck", [(0, 0.12, 0.12, 0.7), (1, 0.10, 0.10, 0.7)], "black")
for s in (1, -1):   # collar plates
    loft(V((0.05 * s, -0.02, 1.565)), V((0.13 * s, 0.0, 1.57)), [(0, 0.06, 0.16, 0.6), (1, 0.05, 0.14, 0.6)], "silver", "Spine2", name="collar")

# ---------- helmet: smooth shell shaped by hand, silver crest/cheeks, glowing V visor ----------
bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, radius=1, location=(0, -0.012, 1.775))
h = bpy.context.object; h.name = "helmet"
for v in h.data.vertices:
    x, y, z = v.co
    sx, sy, sz = 0.112, 0.128, 0.148
    if y < 0: sy *= 1.06                       # face plate leans forward
    if z < -0.2: sx *= 1 + 0.55 * z * (y < 0)  # chin tapers to a point in front
    v.co = V((x * sx, y * sy, z * sz))
h.data.materials.append(M["black"]); bpy.ops.object.shade_smooth()
sub = h.modifiers.new("sub", "SUBSURF"); sub.levels = 1; sub.render_levels = 1
h["bone"] = "Head"; parts.append(h)
loft(V((0, -0.11, 1.88)), V((0, 0.13, 1.80)), [(0, 0.03, 0.02, 0.5), (0.4, 0.05, 0.04, 0.5), (1, 0.035, 0.03, 0.5)], "silver", "Head", name="crest", shift=V((0, 0, 0.035)))
for s in (1, -1):
    loft(V((0.098 * s, -0.05, 1.745)), V((0.07 * s, -0.10, 1.685)), [(0, 0.022, 0.06, 0.5), (1, 0.018, 0.045, 0.6)], "silver", "Head", name="jaw")
    loft(V((0.0, -0.142, 1.772)), V((0.092 * s, -0.104, 1.83)), [(0, 0.022, 0.014, 0.3), (0.55, 0.034, 0.014, 0.3), (1, 0.008, 0.012, 0.2)], "glow", "Head", name="visor", bevel=0.002)

# ---------- finalize: apply modifiers, smooth shading, join, weights, skin ----------
for o in parts:
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.convert(target="MESH")
    o.data.use_auto_smooth = True; o.data.auto_smooth_angle = math.radians(40)
    for p in o.data.polygons: p.use_smooth = True
    vg = o.vertex_groups.new(name=o["bone"]); vg.add(list(range(len(o.data.vertices))), 1.0, "REPLACE")
bpy.ops.object.select_all(action="DESELECT")
for o in parts: o.select_set(True)
bpy.context.view_layer.objects.active = parts[0]; bpy.ops.object.join()
body = bpy.context.object; body.name = "ArmoredHero"; body.data.name = "ArmoredHero_Mesh"
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.004); bpy.ops.object.mode_set(mode="OBJECT")
for b in B:
    if b not in body.vertex_groups: body.vertex_groups.new(name=b)
body.parent = rig; am = body.modifiers.new("Armature", "ARMATURE"); am.object = rig

# ---------- idle animation: 2 s breathing loop with a slight weight shift ----------
sc = bpy.context.scene; sc.render.fps = 30; sc.frame_start, sc.frame_end = 1, 60
bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode="POSE")
for pb in rig.pose.bones: pb.rotation_mode = "XYZ"
def key(f, poses):
    for n, (loc, rot) in poses.items():
        pb = rig.pose.bones[n]; pb.location = loc; pb.rotation_euler = [math.radians(a) for a in rot]
        pb.keyframe_insert("location", frame=f); pb.keyframe_insert("rotation_euler", frame=f)
rest = lambda: {"Hips": ((0, 0, 0), (0, 0, 0)), "Spine1": ((0, 0, 0), (0, 0, 0)), "Spine2": ((0, 0, 0), (0, 0, 0)),
                "Head": ((0, 0, 0), (0, 0, 0)), "UpperArm.L": ((0, 0, 0), (0, 0, 0)), "UpperArm.R": ((0, 0, 0), (0, 0, 0)),
                "ForeArm.L": ((0, 0, 0), (0, 0, 0)), "ForeArm.R": ((0, 0, 0), (0, 0, 0)),
                "Wing.L": ((0, 0, 0), (0, 0, 0)), "Wing.R": ((0, 0, 0), (0, 0, 0))}
a = rest(); key(1, a); key(60, a)
b = rest()
b["Hips"] = ((0, -0.012, 0), (0, 0, 0)); b["Spine1"] = ((0, 0, 0), (-1.5, 0, 0)); b["Spine2"] = ((0, 0, 0), (-2.0, 0, 0))
b["Head"] = ((0, 0, 0), (2.5, 0, 0)); b["UpperArm.L"] = ((0, 0, 0), (0, 0, 2.5)); b["UpperArm.R"] = ((0, 0, 0), (0, 0, -2.5))
b["ForeArm.L"] = ((0, 0, 0), (-4, 0, 0)); b["ForeArm.R"] = ((0, 0, 0), (-4, 0, 0))
b["Wing.L"] = ((0, 0, 0), (0, 0, 3)); b["Wing.R"] = ((0, 0, 0), (0, 0, -3))
key(30, b)
bpy.ops.object.mode_set(mode="OBJECT")
act = rig.animation_data.action; act.name = "Idle"
for fc in act.fcurves:
    for kp in fc.keyframe_points: kp.interpolation = "BEZIER"
rig.animation_data.action = act
sc.frame_set(1)

bpy.ops.wm.save_as_mainfile(filepath=OUT + "/armored_hero.blend")
bpy.ops.export_scene.gltf(filepath=OUT + "/armored_hero.glb", export_format="GLB", export_animations=True,
                          export_skins=True, export_apply=False, export_yup=True)
tris = sum(len(p.vertices) - 2 for p in body.data.polygons)
print("BUILD_OK verts=%d tris=%d bones=%d" % (len(body.data.vertices), tris, len(rig.data.bones)))
