"""Armored Hero v2: continuous skinned undersuit + subdivided armor plates, angular helmet, fanning wings.

Run: blender -b --python-exit-code 1 -P build.py -- OUT_DIR
Writes OUT_DIR/armored_hero.blend and OUT_DIR/armored_hero.glb.
Conventions (docs/ART_HANDOFF.md): metres, Z up in Blender (glTF Y up), character faces -Y (+Z in Godot),
left side = +X, bone names "<Name>.L/.R". Undersuit: smooth automatic weights. Plates: 100% to one bone.
"""
import bpy, bmesh, sys, math
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
V = Vector

def mat(name, rgb, rough=0.5, metal=0.0, emit=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1); b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit:
        b.inputs["Emission Color"].default_value = (*rgb, 1); b.inputs["Emission Strength"].default_value = emit
    return m
# names are the shader contract: comic_apply.gd keys off the suffix (_Suit/_Armor/_Metal/_Energy)
M = {"suit": mat("AH_Black_Suit", (0.012, 0.013, 0.018), 0.7),
     "black": mat("AH_Black_Armor", (0.011, 0.012, 0.017), 0.4),
     "graphite": mat("AH_Graphite_Armor", (0.075, 0.08, 0.095), 0.4, 0.2),
     "silver": mat("AH_Silver_Metal", (0.2, 0.21, 0.24), 0.3, 0.6),
     "glow": mat("AH_Blue_Energy", (0.03, 0.18, 1.0), 0.3, 0.0, 4.0)}

# ---------------- skeleton ----------------
B = {"Hips": (V((0, 0, 1.00)), V((0, 0, 1.10)), None),
     "Spine": (V((0, 0, 1.10)), V((0, 0, 1.24)), "Hips"),
     "Spine1": (V((0, 0, 1.24)), V((0, 0, 1.38)), "Spine"),
     "Spine2": (V((0, 0, 1.38)), V((0, 0, 1.56)), "Spine1"),
     "Neck": (V((0, 0, 1.56)), V((0, -0.01, 1.66)), "Spine2"),
     "Head": (V((0, -0.01, 1.66)), V((0, -0.01, 1.93)), "Neck")}
L = {"Shoulder": (V((0.04, 0, 1.51)), V((0.20, 0.0, 1.53)), "Spine2"),
     "UpperArm": (V((0.22, 0.0, 1.50)), V((0.30, 0.01, 1.22)), "Shoulder"),
     "ForeArm": (V((0.30, 0.01, 1.22)), V((0.35, -0.03, 0.97)), "UpperArm"),
     "Hand": (V((0.35, -0.03, 0.97)), V((0.37, -0.04, 0.86)), "ForeArm"),
     "UpLeg": (V((0.11, 0, 0.98)), V((0.135, 0.0, 0.55)), "Hips"),
     "Leg": (V((0.135, 0.0, 0.55)), V((0.145, 0.03, 0.12)), "UpLeg"),
     "Foot": (V((0.145, 0.03, 0.12)), V((0.15, -0.09, 0.035)), "Leg"),
     "Toes": (V((0.15, -0.09, 0.035)), V((0.15, -0.19, 0.035)), "Foot"),
     "Wing": (V((0.06, 0.17, 1.47)), V((0.16, 0.22, 1.55)), "Spine2"),
     "WingBlade1": (V((0.16, 0.22, 1.55)), V((0.40, 0.27, 1.28)), "Wing"),
     "WingBlade2": (V((0.16, 0.23, 1.53)), V((0.36, 0.28, 1.22)), "Wing"),
     "WingBlade3": (V((0.15, 0.24, 1.51)), V((0.30, 0.29, 1.18)), "Wing")}
mx = lambda v: V((-v.x, v.y, v.z))
for n, (h, t, p) in L.items():
    B[n + ".L"] = (h, t, p and (p + ".L" if p in L else p))
    B[n + ".R"] = (mx(h), mx(t), p and (p + ".R" if p in L else p))

bpy.ops.object.armature_add(location=(0, 0, 0)); rig = bpy.context.object
rig.name = "ArmoredHero_Rig"; rig.data.name = "Hero_Skeleton"
bpy.ops.object.mode_set(mode="EDIT"); eb = rig.data.edit_bones; eb.remove(eb[0])
for n, (h, t, p) in B.items():
    b = eb.new(n); b.head, b.tail = h, t
for n, (h, t, p) in B.items():
    if p: eb[n].parent = eb[p]; eb[n].use_connect = (eb[p].tail - eb[n].head).length < 1e-4
bpy.ops.object.mode_set(mode="OBJECT")

# ---------------- undersuit: one continuous skin-modifier body ----------------
nodes = [(V((0, 0, 0.99)), (0.15, 0.11)), (V((0, 0, 1.18)), (0.13, 0.095)), (V((0, 0, 1.40)), (0.18, 0.115)),
         (V((0, 0, 1.56)), (0.065, 0.065)), (V((0, -0.01, 1.68)), (0.055, 0.055))]
edges = [(0, 1), (1, 2), (2, 3), (3, 4)]
for s in (1, -1):
    P = lambda x, y, z: V((x * s, y, z)); i = len(nodes)
    nodes += [(P(0.19, 0, 1.50), (0.065, 0.065)), (P(0.30, 0.01, 1.22), (0.05, 0.05)), (P(0.35, -0.03, 0.97), (0.04, 0.04)),
              (P(0.37, -0.04, 0.87), (0.038, 0.042)), (P(0.11, 0, 0.96), (0.09, 0.09)), (P(0.135, 0, 0.55), (0.062, 0.062)),
              (P(0.145, 0.03, 0.12), (0.048, 0.048)), (P(0.15, -0.15, 0.045), (0.04, 0.03))]
    edges += [(2, i), (i, i + 1), (i + 1, i + 2), (i + 2, i + 3), (0, i + 4), (i + 4, i + 5), (i + 5, i + 6), (i + 6, i + 7)]
me = bpy.data.meshes.new("suit"); me.from_pydata([n[0] for n in nodes], edges, [])
suit = bpy.data.objects.new("suit", me); bpy.context.collection.objects.link(suit)
bpy.context.view_layer.objects.active = suit; suit.select_set(True)
bpy.ops.object.modifier_add(type="SKIN")
for i, (_, r) in enumerate(nodes): me.skin_vertices[0].data[i].radius = r
me.skin_vertices[0].data[0].use_root = True
suit.modifiers["Skin"].use_smooth_shade = True
sub = suit.modifiers.new("sub", "SUBSURF"); sub.levels = 2
bpy.ops.object.convert(target="MESH"); suit.data.materials.append(M["suit"])
for p in suit.data.polygons: p.use_smooth = True

# ---------------- armor plate helpers ----------------
parts = []
def ring(c, X, Y, w, d, ch, k):
    hw, hd = w / 2, d / 2; cf = ch * min(hw, hd)
    pts = [(hw - cf, hd), (0, hd + k), (-hw + cf, hd), (-hw, hd - cf), (-hw, -hd + cf),
           (-hw + cf, -hd), (hw - cf, -hd), (hw, -hd + cf), (hw, hd - cf)]
    return [c + X * x + Y * y for x, y in pts]
NR = 9

def frame(a, b):
    z = (b - a).normalized()
    X = V((1, 0, 0)); X = X - z * X.dot(z)
    X = X.normalized() if X.length > 1e-4 else V((0, 1, 0))
    Y = z.cross(X).normalized()
    if abs(Y.y) > 0.5 and Y.y > 0: Y = -Y          # Y = the character's front
    return z, X, Y

def loft(a, b, prof, m, bone, bevel=0.006, subd=0, name="part"):
    """prof rows: (t, w, d, chamfer[, dx, dy, keel]); dx = side offset, dy = toward front, keel = front ridge."""
    z, X, Y = frame(a, b); verts, faces = [], []
    for row in prof:
        t, w, d, ch = row[:4]; dx, dy, k = (list(row[4:]) + [0, 0, 0])[:3]
        verts += ring(a + (b - a) * t + X * dx + Y * dy, X, Y, w, d, ch, k)
    n = len(prof)
    for r in range(n - 1):
        for i in range(NR):
            j = (i + 1) % NR; faces.append((r * NR + i, r * NR + j, (r + 1) * NR + j, (r + 1) * NR + i))
    faces.append(tuple(range(NR - 1, -1, -1))); faces.append(tuple((n - 1) * NR + i for i in range(NR)))
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.validate()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); me.materials.append(M[m])
    if bevel:   # holding edges, then subdivision: curved panels with crisp but rounded edges
        bv = o.modifiers.new("bev", "BEVEL"); bv.width = bevel; bv.segments = 2
        bv.limit_method = "ANGLE"; bv.angle_limit = math.radians(30)
    if subd:
        sd = o.modifiers.new("sub", "SUBSURF"); sd.levels = subd
    o["bone"] = bone; parts.append(o); return o

def seg(bone, prof, m, **k):
    h, t, _ = B[bone]; return loft(h, t, prof, m, bone, name=bone + "_" + m, **k)

def glow(a, b, w, d, bone):
    return loft(a, b, [(0, w, d, 0.5), (1, w, d, 0.5)], "glow", bone, bevel=0.0, subd=1, name=bone + "_glow")

def along(bone, t, side=0.0, front=0.0):
    h, tl, _ = B[bone]; z, X, Y = frame(h, tl); return h + (tl - h) * t + X * side + Y * front

def side(s):
    S = ".L" if s > 0 else ".R"; P = lambda x, y, z: V((x * s, y, z))
    # pauldron: three nested curved shells (silver cap, graphite mid, black lip) on the upper arm
    loft(P(0.17, 0.0, 1.635), P(0.33, 0.0, 1.41), [(0, 0.07, 0.15, 0.5), (0.25, 0.20, 0.26, 0.45), (0.6, 0.235, 0.27, 0.4), (0.85, 0.21, 0.245, 0.4), (1, 0.15, 0.17, 0.5)], "graphite", "UpperArm" + S, name="pauldron")
    loft(P(0.19, 0.0, 1.65), P(0.32, 0.0, 1.50), [(0, 0.06, 0.12, 0.5), (0.4, 0.18, 0.22, 0.45), (1, 0.20, 0.215, 0.45)], "silver", "UpperArm" + S, name="pauldron_cap")
    glow(P(0.205, -0.125, 1.57), P(0.285, -0.115, 1.45), 0.014, 0.012, "UpperArm" + S)
    # upper arm sleeve plate + bicep plate
    seg("UpperArm" + S, [(0.25, 0.11, 0.115, 0.5), (0.6, 0.12, 0.125, 0.5), (1.0, 0.095, 0.10, 0.5)], "black")
    seg("UpperArm" + S, [(0.4, 0.075, 0.05, 0.6, 0, 0.04), (0.9, 0.06, 0.04, 0.6, 0, 0.035)], "graphite", bevel=0.006)
    # gauntlet: graphite shell with silver outer guard and blue channel
    seg("ForeArm" + S, [(0.02, 0.11, 0.115, 0.5), (0.25, 0.15, 0.145, 0.4), (0.75, 0.135, 0.125, 0.4), (1, 0.10, 0.10, 0.5)], "black")
    seg("ForeArm" + S, [(0.1, 0.10, 0.06, 0.4, 0.01 * s, 0.055), (0.75, 0.09, 0.055, 0.4, 0.01 * s, 0.05)], "graphite", bevel=0.006)
    glow(along("ForeArm" + S, 0.2, 0.0, 0.066), along("ForeArm" + S, 0.72, 0.0, 0.06), 0.022, 0.01, "ForeArm" + S)
    # fist
    seg("Hand" + S, [(0.0, 0.08, 0.09, 0.6), (0.6, 0.092, 0.10, 0.6), (1.0, 0.085, 0.09, 0.7)], "black")
    hh, ht, _ = B["Hand" + S]
    loft(hh + V((0.005 * s, -0.05, -0.02)), hh + V((0.008 * s, -0.058, -0.08)), [(0, 0.088, 0.028, 0.6), (1, 0.082, 0.028, 0.6)], "graphite", "Hand" + S, bevel=0.005, name="knuckles")
    for i in range(4):
        x = (-0.031 + i * 0.0205) * s
        loft(ht + V((x, -0.045, 0.02)), ht + V((x, -0.02, -0.03)), [(0, 0.018, 0.028, 0.7), (1, 0.017, 0.026, 0.7)], "black", "Hand" + S, bevel=0.0, name="finger")
    loft(hh + V((-0.044 * s, -0.04, -0.04)), hh + V((-0.034 * s, -0.068, -0.088)), [(0, 0.023, 0.025, 0.7), (1, 0.019, 0.021, 0.7)], "black", "Hand" + S, bevel=0.0, name="thumb")
    glow(hh + V((0.0, -0.075, -0.035)), hh + V((0.0, -0.08, -0.07)), 0.045, 0.006, "Hand" + S)
    # hip guard flap
    loft(P(0.17, -0.02, 1.08), P(0.20, -0.01, 0.90), [(0, 0.06, 0.16, 0.6), (0.6, 0.06, 0.17, 0.6), (1, 0.04, 0.12, 0.7)], "graphite", "UpLeg" + S, name="hipguard")
    glow(P(0.205, -0.06, 1.04), P(0.22, -0.055, 0.94), 0.008, 0.012, "UpLeg" + S)
    # thigh: black core shell + graphite front plate + silver outer plate
    seg("UpLeg" + S, [(0.05, 0.185, 0.19, 0.7), (0.35, 0.18, 0.185, 0.7), (1, 0.125, 0.13, 0.7)], "black")
    seg("UpLeg" + S, [(0.12, 0.10, 0.05, 0.4, 0.0, 0.085), (0.55, 0.095, 0.05, 0.4, 0.0, 0.08), (0.88, 0.07, 0.04, 0.4, 0.0, 0.06)], "graphite")
    seg("UpLeg" + S, [(0.15, 0.04, 0.12, 0.6, 0.085 * s, 0), (0.75, 0.035, 0.10, 0.6, 0.068 * s, 0)], "silver", bevel=0.006)
    glow(along("UpLeg" + S, 0.15, 0.0, 0.11), along("UpLeg" + S, 0.6, 0.0, 0.1), 0.012, 0.01, "UpLeg" + S)
    # knee + shin
    lg = B["Leg" + S]
    loft(lg[0] + V((0, -0.062, 0.065)), lg[0] + V((0, -0.078, -0.075)), [(0, 0.09, 0.04, 0.7), (0.5, 0.115, 0.05, 0.6), (1, 0.085, 0.04, 0.7)], "silver", "Leg" + S, name="kneecap")
    seg("Leg" + S, [(0.05, 0.125, 0.135, 0.7), (0.35, 0.14, 0.155, 0.7), (1, 0.105, 0.115, 0.7)], "black")
    seg("Leg" + S, [(0.12, 0.11, 0.06, 0.4, 0, 0.085), (0.45, 0.125, 0.065, 0.4, 0, 0.098), (0.95, 0.10, 0.055, 0.45, 0, 0.08)], "graphite")
    glow(along("Leg" + S, 0.25, 0.0, 0.112), along("Leg" + S, 0.85, 0.0, 0.098), 0.012, 0.01, "Leg" + S)
    loft(along("Leg" + S, 0.2, 0.07 * s, 0.0), along("Leg" + S, 0.8, 0.06 * s, 0.0), [(0, 0.03, 0.10, 0.6), (1, 0.03, 0.08, 0.6)], "silver", "Leg" + S, bevel=0.005, name="shinside")
    # boot: graphite sole, black shell, silver toe cap + heel, blue band
    loft(P(0.15, 0.065, 0.0), P(0.15, -0.225, 0.0), [(0, 0.14, 0.055, 0.4, 0, -0.02), (0.6, 0.16, 0.055, 0.4, 0, -0.02), (1, 0.125, 0.055, 0.6, 0, -0.02)], "graphite", "Foot" + S, name="sole")
    loft(P(0.148, 0.055, 0.045), P(0.15, -0.12, 0.06), [(0, 0.14, 0.15, 0.45), (0.5, 0.155, 0.155, 0.4), (1, 0.15, 0.10, 0.45)], "black", "Foot" + S, name="boot")
    loft(P(0.15, -0.095, 0.055), P(0.15, -0.22, 0.04), [(0, 0.155, 0.10, 0.45), (1, 0.12, 0.065, 0.6)], "silver", "Toes" + S, name="toecap")
    loft(P(0.148, 0.075, 0.09), P(0.148, 0.03, 0.09), [(0, 0.11, 0.10, 0.7), (1, 0.13, 0.12, 0.6)], "graphite", "Foot" + S, name="heel")
    glow(P(0.213, 0.02, 0.035), P(0.213, -0.17, 0.03), 0.008, 0.016, "Foot" + S)
    glow(P(0.15, -0.14, 0.105), P(0.15, -0.17, 0.09), 0.085, 0.008, "Toes" + S)
    # wings: hinge housing on Wing, one blade per blade bone, glowing leading edge
    wh, wt, _ = B["Wing" + S]
    loft(wh, wt, [(0, 0.06, 0.06, 0.7), (1, 0.05, 0.05, 0.7)], "silver", "Wing" + S, name="wing_hinge")
    for i in (1, 2, 3):
        bh, bt, _ = B["WingBlade%d%s" % (i, S)]
        loft(bh, bt, [(0, 0.07, 0.018, 0.4), (0.7, 0.058, 0.016, 0.4), (1, 0.01, 0.01, 0.3)], "graphite", "WingBlade%d%s" % (i, S), bevel=0.003, name="blade")
        z, X, Y = frame(bh, bt)
        glow(bh + (bt - bh) * 0.08 - Y * 0.0 + X * 0.03 * s, bt - X * 0.002 * s, 0.008, 0.02, "WingBlade%d%s" % (i, S))
    # back thruster
    loft(P(0.08, 0.15, 1.27), P(0.085, 0.165, 1.15), [(0, 0.06, 0.06, 0.9), (1, 0.07, 0.07, 0.9)], "silver", "Spine2", name="thruster")
    loft(P(0.085, 0.165, 1.152), P(0.085, 0.165, 1.142), [(0, 0.05, 0.05, 0.9), (1, 0.05, 0.05, 0.9)], "glow", "Spine2", bevel=0, name="thruster_glow")

for s in (1, -1): side(s)

# ---------------- core ----------------
seg("Hips", [(-0.35, 0.29, 0.20, 0.7), (0.4, 0.32, 0.21, 0.7), (1.0, 0.29, 0.19, 0.7)], "black")
loft(V((0, 0, 1.07)), V((0, 0, 1.13)), [(0, 0.335, 0.225, 0.7), (1, 0.33, 0.22, 0.7)], "graphite", "Hips", bevel=0.006, name="belt")
loft(V((0, -0.112, 1.075)), V((0, -0.117, 1.125)), [(0, 0.06, 0.02, 0.6), (1, 0.06, 0.02, 0.6)], "glow", "Hips", bevel=0, name="buckle")
loft(V((0, -0.095, 1.06)), V((0, -0.085, 0.93)), [(0, 0.12, 0.04, 0.7), (1, 0.06, 0.035, 0.8)], "graphite", "Hips", name="codpiece")
for (z0, z1, w), bone in (((1.135, 1.24, 0.255), "Spine"), ((1.25, 1.37, 0.29), "Spine1")):
    loft(V((0, 0, z0)), V((0, 0, z1)), [(0, w, 0.185, 0.7), (0.5, w + 0.012, 0.195, 0.7), (1, w, 0.185, 0.7)], "black", bone, name="core")
    for x in (-0.05, 0.05):
        loft(V((x, -0.098, z0 + 0.012)), V((x, -0.098, z1 - 0.012)), [(0, 0.082, 0.026, 0.6), (1, 0.088, 0.026, 0.6)], "graphite", bone, bevel=0.005, name="abplate")
    for x in (-0.13, 0.13):
        loft(V((x * 1.05, -0.02, z0 + 0.01)), V((x * 1.08, -0.02, z1 - 0.01)), [(0, 0.035, 0.12, 0.6), (1, 0.035, 0.13, 0.6)], "silver", bone, bevel=0.005, name="sidepanel")
# chest: one sculpted graphite breastplate over the black torso, blue V channels
seg("Spine2", [(0.0, 0.31, 0.20, 0.6), (0.45, 0.48, 0.28, 0.5), (0.85, 0.48, 0.26, 0.5), (1.0, 0.34, 0.20, 0.6)], "black")
loft(V((0, -0.06, 1.385)), V((0, -0.07, 1.565)), [(0, 0.28, 0.10, 0.5, 0, 0.0, 0.0), (0.35, 0.38, 0.14, 0.4, 0, 0.02, 0.03), (0.75, 0.40, 0.13, 0.4, 0, 0.018, 0.03), (1, 0.32, 0.09, 0.5, 0, 0, 0.0)], "graphite", "Spine2", name="breastplate")
for s in (1, -1):
    glow(V((0.012 * s, -0.142, 1.545)), V((0.07 * s, -0.142, 1.47)), 0.012, 0.008, "Spine2")
    glow(V((0.04 * s, -0.138, 1.44)), V((0.165 * s, -0.12, 1.405)), 0.013, 0.008, "Spine2")
    glow(V((0.155 * s, -0.115, 1.52)), V((0.18 * s, -0.1, 1.44)), 0.01, 0.008, "Spine2")
    loft(V((0.05 * s, -0.02, 1.57)), V((0.13 * s, 0.0, 1.575)), [(0, 0.06, 0.16, 0.7), (1, 0.05, 0.14, 0.7)], "graphite", "Spine2", name="collar")
loft(V((0, 0.115, 1.53)), V((0, 0.125, 1.22)), [(0, 0.27, 0.07, 0.7), (0.5, 0.25, 0.08, 0.7), (1, 0.18, 0.06, 0.8)], "graphite", "Spine2", name="backpack")
for x in (-0.05, 0.05):
    glow(V((x, 0.168, 1.48)), V((x, 0.176, 1.30)), 0.02, 0.008, "Spine2")
seg("Neck", [(0, 0.115, 0.115, 0.8), (1, 0.10, 0.10, 0.8)], "black")
loft(V((0, 0, 1.55)), V((0, -0.005, 1.665)), [(0, 0.17, 0.17, 0.7), (0.6, 0.15, 0.15, 0.7), (1, 0.13, 0.14, 0.7)], "graphite", "Neck", name="neckguard")

# ---------------- helmet: angular shell with front keel, brow and chin; V visor ----------------
hb, ht = V((0, -0.005, 1.655)), V((0, -0.005, 1.935))
loft(hb, ht, [(0.0, 0.125, 0.135, 0.5, 0, -0.005, 0.0), (0.12, 0.165, 0.18, 0.4, 0, 0.005, 0.045),
              (0.36, 0.205, 0.225, 0.4, 0, 0.0, 0.03), (0.55, 0.222, 0.24, 0.4, 0, 0.0, 0.04),
              (0.62, 0.228, 0.248, 0.4, 0, 0.006, 0.046), (0.8, 0.205, 0.235, 0.45, 0, 0.0, 0.018),
              (0.94, 0.14, 0.18, 0.7, 0, -0.005, 0.0), (1.0, 0.05, 0.08, 0.8, 0, -0.01, 0.0)],
     "black", "Head", bevel=0.01, subd=2, name="helmet")
loft(V((0, -0.13, 1.905)), V((0, 0.12, 1.86)), [(0, 0.025, 0.02, 0.6), (0.4, 0.045, 0.03, 0.6), (1, 0.03, 0.025, 0.6)], "graphite", "Head", name="crest")
for s in (1, -1):
    loft(V((0.098 * s, -0.06, 1.745)), V((0.07 * s, -0.105, 1.69)), [(0, 0.014, 0.05, 0.6), (1, 0.012, 0.035, 0.7)], "graphite", "Head", bevel=0.003, name="jaw")
    # visor arm: starts at the keel just under the brow, sweeps up and out
    loft(V((0.0, -0.162, 1.765)), V((0.095 * s, -0.115, 1.818)), [(0, 0.024, 0.016, 0.4), (0.6, 0.032, 0.016, 0.4), (1, 0.008, 0.012, 0.3)], "glow", "Head", bevel=0.0, subd=1, name="visor")

# ---------------- finalize ----------------
for o in parts:
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.convert(target="MESH")
    for p in o.data.polygons: p.use_smooth = True
    o.data.use_auto_smooth = True; o.data.auto_smooth_angle = math.radians(35)
    vg = o.vertex_groups.new(name=o["bone"]); vg.add(list(range(len(o.data.vertices))), 1.0, "REPLACE")
# undersuit gets smooth automatic weights; wing bones must not pull the suit
for n in B:
    if n.startswith("Wing"): rig.data.bones[n].use_deform = False
bpy.ops.object.select_all(action="DESELECT"); suit.select_set(True); rig.select_set(True)
bpy.context.view_layer.objects.active = rig; bpy.ops.object.parent_set(type="ARMATURE_AUTO")
for n in B:
    if n.startswith("Wing"): rig.data.bones[n].use_deform = True
suit.modifiers.clear(); suit.parent = None
bpy.ops.object.select_all(action="DESELECT")
for o in parts + [suit]: o.select_set(True)
bpy.context.view_layer.objects.active = suit; bpy.ops.object.join()
body = bpy.context.object; body.data.use_auto_smooth = True; body.data.auto_smooth_angle = math.radians(35); body.name = "ArmoredHero"; body.data.name = "ArmoredHero_Mesh"
for b in B:
    if b not in body.vertex_groups: body.vertex_groups.new(name=b)
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.004); bpy.ops.object.mode_set(mode="OBJECT")
body.parent = rig; am = body.modifiers.new("Armature", "ARMATURE"); am.object = rig

# ---------------- actions (names are the animation contract) ----------------
sc = bpy.context.scene; sc.render.fps = 30
bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode="POSE")
for pb in rig.pose.bones: pb.rotation_mode = "XYZ"
def action(name, keys):
    """keys: {frame: {bone: (rotX, rotY, rotZ) degrees or ((loc), (rot))}}; unlisted bones in a key = rest."""
    act = bpy.data.actions.new(name); rig.animation_data_create(); rig.animation_data.action = act
    bones = sorted({b for k in keys.values() for b in k})
    for f, pose in sorted(keys.items()):
        for b in bones:
            pb = rig.pose.bones[b]; v = pose.get(b, (0, 0, 0))
            loc, rot = (v if isinstance(v[0], tuple) else ((0, 0, 0), v))
            pb.location = loc; pb.rotation_euler = [math.radians(a) for a in rot]
            pb.keyframe_insert("location", frame=f); pb.keyframe_insert("rotation_euler", frame=f)
    act.use_fake_user = True
    track = rig.animation_data.nla_tracks.new(); track.name = name; track.strips.new(name, int(min(keys)), act)
    rig.animation_data.action = None
    return act
breath = {"Hips": ((0, -0.012, 0), (0, 0, 0)), "Spine1": (-1.5, 0, 0), "Spine2": (-2.0, 0, 0), "Head": (2.5, 0, 0),
          "UpperArm.L": (0, 0, 2.5), "UpperArm.R": (0, 0, -2.5), "ForeArm.L": (-4, 0, 0), "ForeArm.R": (-4, 0, 0),
          "Wing.L": (0, 0, 2), "Wing.R": (0, 0, -2)}
action("Idle", {1: {b: (0, 0, 0) for b in breath}, 30: breath, 60: {b: (0, 0, 0) for b in breath}})
open_w = {"Wing.L": (0, -35, -25), "Wing.R": (0, 35, 25),
          "WingBlade1.L": (0, -10, -75), "WingBlade2.L": (0, -5, -55), "WingBlade3.L": (0, 0, -35),
          "WingBlade1.R": (0, 10, 75), "WingBlade2.R": (0, 5, 55), "WingBlade3.R": (0, 0, 35)}
action("WingsDeploy", {1: {b: (0, 0, 0) for b in open_w}, 12: open_w})
sc.frame_start, sc.frame_end = 1, 60
bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.wm.save_as_mainfile(filepath=OUT + "/armored_hero.blend")
bpy.ops.export_scene.gltf(filepath=OUT + "/armored_hero.glb", export_format="GLB", export_animations=True,
                          export_animation_mode="ACTIONS", export_skins=True, export_yup=True)
tris = sum(len(p.vertices) - 2 for p in body.data.polygons)
print("BUILD_OK verts=%d tris=%d bones=%d" % (len(body.data.vertices), tris, len(rig.data.bones)))
