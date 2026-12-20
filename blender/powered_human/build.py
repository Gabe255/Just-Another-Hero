"""Powered Human: black high-collar top, full mask with white glowing eyes, curly hair, baggy cargo pants with
straps and pockets, belt, chunky sneakers, blue lightning-bolt energy marks (approved-hero-sheet.png, left panel).

Run: blender -b --python-exit-code 1 -P build.py -- OUT_DIR   ->  OUT_DIR/powered_human.blend/.glb
"""
import bpy, sys, os, math, random
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import hero_base as H
from hero_base import V, loft, tube, decal, blob

OUT = sys.argv[sys.argv.index("--") + 1]
H.reset()
M = {"suit": H.mat("PH_Black_Suit", (0.012, 0.013, 0.018), 0.7),
     "pants": H.mat("PH_Black_Fabric", (0.018, 0.019, 0.025), 0.85),
     "mask": H.mat("PH_Mask_Suit", (0.007, 0.008, 0.011), 0.45),
     "hair": H.mat("PH_Hair_Fabric", (0.011, 0.008, 0.006), 0.8),
     "grey": H.mat("PH_Grey_Paint", (0.06, 0.065, 0.075), 0.6),
     "silver": H.mat("PH_Silver_Metal", (0.25, 0.26, 0.3), 0.3, 0.7),
     "white": H.mat("PH_Sole_Paint", (0.5, 0.51, 0.55), 0.6),
     "blue": H.mat("PH_Blue_Energy", (0.03, 0.18, 1.0), 0.3, 0.0, 4.0),
     "eye": H.mat("PH_Eye_Energy", (0.85, 0.92, 1.0), 0.3, 0.0, 3.0)}

B = H.skeleton()
rig = H.make_rig(B, "PoweredHuman")
body = H.base_body(M["suit"], bulk=1.12)
X, Z = V((1, 0, 0)), V((0, 0, 1))
flip = lambda poly: [(-x, y) for x, y in poly]
# a bolt = slanted bar + tail triangle (two convex pieces triangulate cleanly; one concave ngon lost faces)
BOLT_PARTS = [[(0.0, 0.16), (0.05, 0.16), (0.0, -0.005), (-0.045, -0.005)], [(-0.012, 0.035), (0.05, 0.035), (-0.055, -0.17)]]
def bolt(origin, target, name, scale=1.0, mirror=False, ax=None):
    for part in BOLT_PARTS:
        decal(flip(part) if mirror else part, origin, ax or X, Z, target, M["blue"], name, scale=scale)

# ---------------- head: full mask, glowing eyes, curly hair ----------------
mask = blob(V((0, -0.012, 1.78)), 0.1, M["mask"], "Head", name="mask", sub=3, scale=(1.0, 1.08, 1.2))
EYE = [(-0.03, -0.004), (-0.012, -0.013), (0.012, -0.012), (0.03, 0.004), (0.036, 0.02), (0.012, 0.006), (-0.014, 0.004)]
for s in (1, -1):
    shape = EYE if s > 0 else flip(EYE)
    decal(shape, V((0.043 * s, -0.12, 1.787)), X, Z, mask, M["blue"], "eye_glow", offset=0.003, scale=1.3, bone="Head")
    decal(shape, V((0.043 * s, -0.12, 1.787)), X, Z, mask, M["eye"], "eye", offset=0.005, bone="Head")
rnd = random.Random(7)
for i in range(140):
    d = V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.2, 1))).normalized()
    if d.z < 0.05 or (d.y < -0.35 and d.z < 0.55):   # keep the face and neck clear; hairline over the forehead
        continue
    c = V((0, 0.01, 1.80)) + V((d.x * 0.112, d.y * 0.122, d.z * 0.145 + 0.02))
    blob(c, rnd.uniform(0.032, 0.048), M["hair"], "Head", name="curl", sub=1)

# ---------------- top: high collar, wrist bands, gloves ----------------
tube([V((0, 0, 1.52)), V((0, 0, 1.59)), V((0, -0.006, 1.665))],
     [(0.17, 0.16, 0.7), (0.145, 0.145, 0.7), (0.175, 0.17, 0.7)], M["suit"], "collar")
for s in (1, -1):
    S = ".L" if s > 0 else ".R"; P = lambda x, y, z: V((x * s, y, z))
    fh, ft, _ = B["ForeArm" + S]
    loft(fh.lerp(ft, 0.84), fh.lerp(ft, 0.96), [(0, 0.078, 0.078, 0.5), (1, 0.074, 0.074, 0.5)], M["silver"], "ForeArm" + S, name="wristband")
    hh, ht, _ = B["Hand" + S]
    loft(hh + V((0.004 * s, -0.036, -0.02)), hh + V((0.006 * s, -0.044, -0.075)), [(0, 0.075, 0.022, 0.6), (1, 0.07, 0.022, 0.6)], M["grey"], "Hand" + S, name="knuckles")
    # energy: bolt down each arm, line on the forearm
    bolt(P(0.262, -0.06, 1.37), body, "arm_bolt", 0.75, s < 0)
    decal([(-0.008, 0.07), (0.008, 0.07), (0.006, -0.07), (-0.006, -0.07)], fh.lerp(ft, 0.45) + V((0, -0.06, 0)), X, Z, body, M["blue"], "arm_line")
bolt(V((0.07, -0.14, 1.40)), body, "chest_bolt", 1.25)
bolt(V((0.02, 0.13, 1.42)), body, "back_bolt", 1.1, ax=V((-1, 0, 0)))

# ---------------- baggy cargo pants, belt, straps, pockets ----------------
tube([V((0, 0, 0.86)), V((0, 0, 0.96)), V((0, 0, 1.06))], [(0.34, 0.245, 0.7), (0.335, 0.24, 0.7), (0.315, 0.225, 0.7)], M["pants"], "pelvis")
legs = {}
for s in (1, -1):
    P = lambda x, y, z: V((x * s, y, z))
    legs[s] = tube([P(0.105, 0, 0.95), P(0.12, -0.005, 0.75), P(0.135, -0.01, 0.55), P(0.14, 0.01, 0.36), P(0.145, 0.025, 0.21), P(0.145, 0.03, 0.15)],
                   [(0.21, 0.205, 0.7), (0.215, 0.205, 0.7), (0.2, 0.195, 0.7), (0.235, 0.22, 0.7), (0.225, 0.21, 0.7), (0.16, 0.16, 0.7)], M["pants"], "pant_leg")
loft(V((0, 0, 1.015)), V((0, 0, 1.06)), [(0, 0.345, 0.255, 0.6), (1, 0.34, 0.25, 0.6)], M["grey"], "Hips", name="belt")
loft(V((0.0, -0.127, 1.012)), V((0.0, -0.13, 1.063)), [(0, 0.07, 0.016, 0.4), (1, 0.07, 0.016, 0.4)], M["silver"], "Hips", name="buckle")
for s in (1, -1):
    S = ".L" if s > 0 else ".R"; P = lambda x, y, z: V((x * s, y, z))
    loft(P(0.215, 0.0, 0.81), P(0.222, 0.0, 0.64), [(0, 0.045, 0.13, 0.5), (0.85, 0.05, 0.13, 0.5), (1, 0.04, 0.11, 0.6)], M["pants"], "UpLeg" + S, name="pocket")
    loft(P(0.236, 0.0, 0.815), P(0.238, 0.0, 0.77), [(0, 0.014, 0.135, 0.5), (1, 0.014, 0.135, 0.5)], M["pants"], "UpLeg" + S, name="flap")
    loft(P(0.12, -0.005, 0.70), P(0.123, -0.006, 0.67), [(0, 0.22, 0.215, 0.6), (1, 0.22, 0.215, 0.6)], M["grey"], "UpLeg" + S, name="strap")
    loft(P(0.205, -0.03, 0.70), P(0.206, -0.035, 0.665), [(0, 0.018, 0.04, 0.4), (1, 0.018, 0.04, 0.4)], M["silver"], "UpLeg" + S, name="strap_clip")
# energy bolts on the pants (right thigh to knee, left shin)
bolt(V((-0.13, -0.1, 0.62)), legs[-1], "leg_bolt", 1.35, True)
bolt(V((0.14, -0.09, 0.30)), legs[1], "shin_bolt", 0.9)

# ---------------- chunky sneakers ----------------
for s in (1, -1):
    S = ".L" if s > 0 else ".R"; P = lambda x, y, z: V((x * s, y, z))
    loft(P(0.15, 0.075, 0.0), P(0.15, -0.205, 0.0), [(0, 0.115, 0.06, 0.5, 0, 0.03), (0.55, 0.13, 0.065, 0.45, 0, 0.032), (1, 0.105, 0.055, 0.7, 0, 0.028)], M["white"], "Foot" + S, name="sole")
    loft(P(0.148, 0.065, 0.06), P(0.15, -0.15, 0.06), [(0, 0.11, 0.12, 0.5, 0, 0.045), (0.5, 0.122, 0.115, 0.5, 0, 0.038), (0.85, 0.118, 0.075, 0.5, 0, 0.018), (1, 0.095, 0.05, 0.6, 0, 0.01)], M["suit"], "Foot" + S, name="upper")
    loft(P(0.15, -0.12, 0.062), P(0.15, -0.2, 0.06), [(0, 0.12, 0.06, 0.5, 0, 0.012), (1, 0.09, 0.04, 0.8, 0, 0.004)], M["white"], "Toes" + S, name="toecap")
    loft(P(0.145, 0.045, 0.12), P(0.145, 0.04, 0.2), [(0, 0.115, 0.125, 0.6), (1, 0.12, 0.13, 0.6)], M["suit"], "Leg" + S, name="ankle_collar")
    loft(P(0.207 if s > 0 else 0.207, -0.0, 0.07), P(0.21, -0.14, 0.07), [(0, 0.008, 0.016, 0.4), (1, 0.008, 0.012, 0.4)], M["blue"], "Foot" + S, bevel=0, name="shoe_glow")
    loft(P(0.09, -0.0, 0.07), P(0.088, -0.13, 0.07), [(0, 0.008, 0.016, 0.4), (1, 0.008, 0.012, 0.4)], M["blue"], "Foot" + S, bevel=0, name="shoe_glow_in")
    loft(P(0.148, 0.075, 0.09), P(0.148, 0.05, 0.09), [(0, 0.09, 0.08, 0.6), (1, 0.11, 0.1, 0.6)], M["silver"], "Foot" + S, name="heel_tab")

out = H.finalize(rig, B, body, "PoweredHuman")
bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode="POSE")
rest = {b: (0, 0, 0) for b in H.IDLE}
H.action(rig, "Idle", {1: rest, 30: H.IDLE, 60: rest})
bpy.ops.object.mode_set(mode="OBJECT")
H.export(rig, out, OUT, "powered_human")
