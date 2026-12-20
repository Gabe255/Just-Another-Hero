"""Shared builder for JAH characters: Hero_Skeleton, heroic base body, plate/tube/decal helpers, weights, export.

Conventions (docs/ART_HANDOFF.md): metres, Z up in Blender (glTF Y up), character faces -Y (+Z in Godot),
left side = +X, bone names "<Name>.L/.R". Soft parts (body, cloth, decals) get smooth weights copied from the
auto-weighted body; rigid parts (armor, buckles, hair) get 100% to one bone.
Material name suffix is the shader contract (_Suit/_Armor/_Metal/_Energy/_Fabric/_Skin/_Paint).
"""
import bpy, bmesh, math, random
from mathutils import Vector

V = Vector
RIGID, SOFT = [], []


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    RIGID.clear(); SOFT.clear()


def mat(name, rgb, rough=0.5, metal=0.0, emit=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1); b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit:
        b.inputs["Emission Color"].default_value = (*rgb, 1); b.inputs["Emission Strength"].default_value = emit
    return m


# ---------------- skeleton (names are the animation contract) ----------------
def skeleton():
    B = {"Hips": (V((0, 0, 1.00)), V((0, 0, 1.10)), None),
         "Spine": (V((0, 0, 1.10)), V((0, 0, 1.24)), "Hips"),
         "Spine1": (V((0, 0, 1.24)), V((0, 0, 1.38)), "Spine"),
         "Spine2": (V((0, 0, 1.38)), V((0, 0, 1.56)), "Spine1"),
         "Neck": (V((0, 0, 1.56)), V((0, -0.01, 1.66)), "Spine2"),
         "Head": (V((0, -0.01, 1.66)), V((0, -0.01, 1.90)), "Neck")}
    L = {"Shoulder": (V((0.04, 0, 1.51)), V((0.20, 0.0, 1.52)), "Spine2"),
         "UpperArm": (V((0.21, 0.0, 1.50)), V((0.30, 0.01, 1.22)), "Shoulder"),
         "ForeArm": (V((0.30, 0.01, 1.22)), V((0.35, -0.03, 0.97)), "UpperArm"),
         "Hand": (V((0.35, -0.03, 0.97)), V((0.37, -0.04, 0.86)), "ForeArm"),
         "UpLeg": (V((0.105, 0, 0.97)), V((0.135, 0.0, 0.55)), "Hips"),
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
    return B


def make_rig(B, name):
    bpy.ops.object.armature_add(location=(0, 0, 0)); rig = bpy.context.object
    rig.name = name + "_Rig"; rig.data.name = "Hero_Skeleton"
    bpy.ops.object.mode_set(mode="EDIT"); eb = rig.data.edit_bones; eb.remove(eb[0])
    for n, (h, t, p) in B.items():
        b = eb.new(n); b.head, b.tail = h, t
    for n, (h, t, p) in B.items():
        if p:
            eb[n].parent = eb[p]; eb[n].use_connect = (eb[p].tail - eb[n].head).length < 1e-4
    bpy.ops.object.mode_set(mode="OBJECT")
    return rig


# ---------------- heroic base body: V-taper torso, defined deltoids, biceps, calves ----------------
def base_body(m, bulk=1.0):
    k = bulk
    n = [(V((0, 0, 0.98)), (0.15 * k, 0.11 * k)), (V((0, 0, 1.12)), (0.125 * k, 0.09 * k)),
         (V((0, 0, 1.27)), (0.15 * k, 0.10 * k)), (V((0, -0.005, 1.41)), (0.19 * k, 0.118 * k)),
         (V((0, 0, 1.50)), (0.17 * k, 0.105 * k)), (V((0, 0, 1.58)), (0.058, 0.058)), (V((0, -0.01, 1.68)), (0.05, 0.05))]
    e = [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6)]
    for s in (1, -1):
        P = lambda x, y, z: V((x * s, y, z)); i = len(n)
        n += [(P(0.19, 0, 1.50), (0.07 * k, 0.07 * k)), (P(0.255, 0.005, 1.36), (0.057 * k, 0.057 * k)),
              (P(0.30, 0.01, 1.22), (0.043 * k, 0.043 * k)), (P(0.325, -0.01, 1.10), (0.048 * k, 0.048 * k)),
              (P(0.35, -0.03, 0.97), (0.034, 0.034)), (P(0.37, -0.04, 0.87), (0.036, 0.044)),
              (P(0.105, 0, 0.95), (0.095 * k, 0.095 * k)), (P(0.12, 0, 0.75), (0.082 * k, 0.082 * k)),
              (P(0.135, 0, 0.55), (0.056, 0.056)), (P(0.14, 0.02, 0.36), (0.06 * k, 0.06 * k)),
              (P(0.145, 0.03, 0.13), (0.04, 0.04)), (P(0.15, -0.14, 0.045), (0.042, 0.03))]
        e += [(4, i), (i, i + 1), (i + 1, i + 2), (i + 2, i + 3), (i + 3, i + 4), (i + 4, i + 5),
              (0, i + 6), (i + 6, i + 7), (i + 7, i + 8), (i + 8, i + 9), (i + 9, i + 10), (i + 10, i + 11)]
    me = bpy.data.meshes.new("body"); me.from_pydata([x[0] for x in n], e, [])
    o = bpy.data.objects.new("body", me); bpy.context.collection.objects.link(o)
    bpy.ops.object.select_all(action="DESELECT"); bpy.context.view_layer.objects.active = o; o.select_set(True)
    bpy.ops.object.modifier_add(type="SKIN")
    for i, (_, r) in enumerate(n): me.skin_vertices[0].data[i].radius = r
    me.skin_vertices[0].data[0].use_root = True
    o.modifiers["Skin"].use_smooth_shade = True
    o.modifiers.new("sub", "SUBSURF").levels = 2
    bpy.ops.object.convert(target="MESH"); o.data.materials.append(m)
    for p in o.data.polygons: p.use_smooth = True
    return o


# ---------------- shape helpers ----------------
NR = 9

def ring(c, X, Y, w, d, ch, k):
    hw, hd = w / 2, d / 2; cf = ch * min(hw, hd)
    pts = [(hw - cf, hd), (0, hd + k), (-hw + cf, hd), (-hw, hd - cf), (-hw, -hd + cf),
           (-hw + cf, -hd), (hw - cf, -hd), (hw, -hd + cf), (hw, hd - cf)]
    return [c + X * x + Y * y for x, y in pts]


def frame(a, b):
    z = (b - a).normalized()
    X = V((1, 0, 0)); X = X - z * X.dot(z)
    X = X.normalized() if X.length > 1e-4 else V((0, 1, 0))
    Y = z.cross(X).normalized()
    if Y.y > 0.5: Y = -Y          # Y = the character's front (-Y world)
    return z, X, Y


def _mesh(name, verts, faces, m, caps=True):
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.validate()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); me.materials.append(m)
    return o


def _rings_to_faces(n):
    f = []
    for r in range(n - 1):
        for i in range(NR):
            j = (i + 1) % NR; f.append((r * NR + i, r * NR + j, (r + 1) * NR + j, (r + 1) * NR + i))
    f.append(tuple(range(NR - 1, -1, -1))); f.append(tuple((n - 1) * NR + i for i in range(NR)))
    return f


def _finish(o, bevel, subd):
    if bevel:   # holding edges keep flat facets crisp but not razor sharp
        bv = o.modifiers.new("bev", "BEVEL"); bv.width = bevel; bv.segments = 2
        bv.limit_method = "ANGLE"; bv.angle_limit = math.radians(30)
    if subd:
        o.modifiers.new("sub", "SUBSURF").levels = subd


def loft(a, b, prof, m, bone, bevel=0.006, subd=0, name="part"):
    """Rigid plate along a->b. prof rows: (t, w, d, chamfer[, dx, dy, keel])."""
    z, X, Y = frame(a, b); verts = []
    for row in prof:
        t, w, d, ch = row[:4]; dx, dy, k = (list(row[4:]) + [0, 0, 0])[:3]
        verts += ring(a + (b - a) * t + X * dx + Y * dy, X, Y, w, d, ch, k)
    o = _mesh(name, verts, _rings_to_faces(len(prof)), m)
    _finish(o, bevel, subd); o["bone"] = bone; RIGID.append(o); return o


def tube(pts, prof, m, name="tube", subd=1, bevel=0.0):
    """Soft tube (cloth) along a polyline. prof rows per point: (w, d, chamfer[, dy])."""
    verts = []
    for i, p in enumerate(pts):
        a, b = pts[max(i - 1, 0)], pts[min(i + 1, len(pts) - 1)]
        z, X, Y = frame(a, b); w, d, ch = prof[i][:3]; dy = prof[i][3] if len(prof[i]) > 3 else 0
        verts += ring(p + Y * dy, X, Y, w, d, ch, 0)
    o = _mesh(name, verts, _rings_to_faces(len(pts)), m)
    _finish(o, bevel, subd); SOFT.append(o); return o


def decal(poly, origin, X, Y, target, m, name="decal", offset=0.004, cuts=3, scale=1.0, bone=None):
    """Flat glowing shape laid onto target's surface (lightning bolts, eye lenses, trim lines).
    Faces X x Y; winding is fixed so mirrored shapes still face out. bone=None: soft (follows body weights)."""
    area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(poly, poly[1:] + poly[:1]))
    if area < 0: poly = poly[::-1]
    bm = bmesh.new(); vs = [bm.verts.new(origin + (X * x + Y * y) * scale) for x, y in poly]
    f = bm.faces.new(vs); bmesh.ops.triangulate(bm, faces=[f], ngon_method="EAR_CLIP")
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); me.materials.append(m)
    sw = o.modifiers.new("sw", "SHRINKWRAP"); sw.target = target
    sw.wrap_method = "NEAREST_SURFACEPOINT"; sw.wrap_mode = "OUTSIDE_SURFACE"; sw.offset = offset
    if bone:
        o["bone"] = bone; RIGID.append(o)
    else:
        SOFT.append(o)
    return o


def blob(c, r, m, bone, name="blob", sub=1, scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub, radius=r, location=c)
    o = bpy.context.object; o.name = name; o.scale = scale; o.data.materials.append(m)
    bpy.ops.object.transform_apply(scale=True)
    o["bone"] = bone; RIGID.append(o); return o


# ---------------- weights, join, export ----------------
def finalize(rig, B, body, name):
    for o in RIGID + SOFT:
        bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.object.convert(target="MESH")
        for p in o.data.polygons: p.use_smooth = True
    for o in RIGID:
        o.vertex_groups.new(name=o["bone"]).add(list(range(len(o.data.vertices))), 1.0, "REPLACE")
    for n in B:   # wing bones must not pull the body
        if n.startswith("Wing"): rig.data.bones[n].use_deform = False
    bpy.ops.object.select_all(action="DESELECT"); body.select_set(True); rig.select_set(True)
    bpy.context.view_layer.objects.active = rig; bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    for n in B:
        if n.startswith("Wing"): rig.data.bones[n].use_deform = True
    body.modifiers.clear(); body.parent = None
    for o in SOFT:   # cloth and decals follow the body's weights at the nearest surface point
        bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
        dt = o.modifiers.new("dt", "DATA_TRANSFER"); dt.object = body; dt.use_vert_data = True
        dt.data_types_verts = {"VGROUP_WEIGHTS"}; dt.vert_mapping = "POLYINTERP_NEAREST"
        dt.layers_vgroup_select_src = "ALL"; dt.layers_vgroup_select_dst = "NAME"
        bpy.ops.object.datalayout_transfer(modifier="dt"); bpy.ops.object.modifier_apply(modifier="dt")
    bpy.ops.object.select_all(action="DESELECT")
    for o in RIGID + SOFT + [body]: o.select_set(True)
    bpy.context.view_layer.objects.active = body; bpy.ops.object.join()
    out = bpy.context.object; out.name = name; out.data.name = name + "_Mesh"
    out.data.use_auto_smooth = True; out.data.auto_smooth_angle = math.radians(35)
    for b in B:
        if b not in out.vertex_groups: out.vertex_groups.new(name=b)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.004); bpy.ops.object.mode_set(mode="OBJECT")
    out.parent = rig; out.modifiers.new("Armature", "ARMATURE").object = rig
    return out


def action(rig, name, keys):
    """keys: {frame: {bone: (rotX, rotY, rotZ) degrees or ((loc), (rot))}}."""
    act = bpy.data.actions.new(name); rig.animation_data_create(); rig.animation_data.action = act
    bones = sorted({b for k in keys.values() for b in k})
    for f, pose in sorted(keys.items()):
        for b in bones:
            pb = rig.pose.bones[b]; pb.rotation_mode = "XYZ"; v = pose.get(b, (0, 0, 0))
            loc, rot = (v if isinstance(v[0], tuple) else ((0, 0, 0), v))
            pb.location = loc; pb.rotation_euler = [math.radians(a) for a in rot]
            pb.keyframe_insert("location", frame=f); pb.keyframe_insert("rotation_euler", frame=f)
    act.use_fake_user = True
    rig.animation_data.nla_tracks.new().strips.new(name, int(min(keys)), act)
    rig.animation_data.action = None
    return act


IDLE = {"Hips": ((0, -0.012, 0), (0, 0, 0)), "Spine1": (-1.5, 0, 0), "Spine2": (-2.0, 0, 0), "Head": (2.5, 0, 0),
        "UpperArm.L": (0, 0, 2.5), "UpperArm.R": (0, 0, -2.5), "ForeArm.L": (-4, 0, 0), "ForeArm.R": (-4, 0, 0)}


def export(rig, out, path, fname):
    sc = bpy.context.scene; sc.render.fps = 30; sc.frame_start, sc.frame_end = 1, 60
    bpy.ops.wm.save_as_mainfile(filepath=path + "/" + fname + ".blend")
    bpy.ops.export_scene.gltf(filepath=path + "/" + fname + ".glb", export_format="GLB", export_animations=True,
                              export_animation_mode="ACTIONS", export_skins=True, export_yup=True)
    tris = sum(len(p.vertices) - 2 for p in out.data.polygons)
    print("BUILD_OK %s verts=%d tris=%d bones=%d" % (fname, len(out.data.vertices), tris, len(rig.data.bones)))
