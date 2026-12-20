"""Armored Hero: black nanotech undersuit, grey faceted armor plates, blue energy channels, V visor, glide wings.
Matches approved-hero-sheet.png (right panel). Shared body/rig/export: ../hero_base.py.

Run: blender -b --python-exit-code 1 -P build.py -- OUT_DIR   ->  OUT_DIR/armored_hero.blend/.glb
"""
import bpy, sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import hero_base as H
from hero_base import V

OUT = sys.argv[sys.argv.index("--") + 1]
H.reset()
# names are the shader contract: comic_apply.gd keys off the suffix (_Suit/_Armor/_Metal/_Energy)
M = {"suit": H.mat("AH_Black_Suit", (0.012, 0.013, 0.018), 0.7),
     "black": H.mat("AH_Black_Armor", (0.011, 0.012, 0.017), 0.4),
     "graphite": H.mat("AH_Graphite_Armor", (0.1, 0.105, 0.12), 0.4, 0.2),
     "silver": H.mat("AH_Silver_Metal", (0.22, 0.23, 0.26), 0.3, 0.6),
     "glow": H.mat("AH_Blue_Energy", (0.03, 0.18, 1.0), 0.3, 0.0, 4.0)}
B = H.skeleton()
rig = H.make_rig(B, "ArmoredHero")
suit = H.base_body(M["suit"], bulk=1.05)

def loft(a, b, prof, m, bone, **k):
    return H.loft(a, b, prof, M[m], bone, **k)

def seg(bone, prof, m, **k):
    h, t, _ = B[bone]; return loft(h, t, prof, m, bone, name=bone + "_" + m, **k)

def glow(a, b, w, d, bone):
    return loft(a, b, [(0, w, d, 0.5), (1, w, d, 0.5)], "glow", bone, bevel=0.0, name=bone + "_glow")

def along(bone, t, side=0.0, front=0.0):
    h, tl, _ = B[bone]; z, X, Y = H.frame(h, tl); return h + (tl - h) * t + X * side + Y * front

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
    seg("UpLeg" + S, [(0.12, 0.10, 0.05, 0.4, 0.0, 0.085), (0.55, 0.095, 0.05, 0.4, 0.0, 0.08), (0.88, 0.07, 0.04, 0.4, 0.0, 0.06)], "black")
    seg("UpLeg" + S, [(0.1, 0.05, 0.15, 0.45, 0.09 * s, 0), (0.75, 0.045, 0.13, 0.45, 0.072 * s, 0)], "silver", bevel=0.006)
    glow(along("UpLeg" + S, 0.15, 0.0, 0.11), along("UpLeg" + S, 0.6, 0.0, 0.1), 0.012, 0.01, "UpLeg" + S)
    # knee + shin
    lg = B["Leg" + S]
    loft(lg[0] + V((0, -0.062, 0.065)), lg[0] + V((0, -0.078, -0.075)), [(0, 0.09, 0.04, 0.7), (0.5, 0.115, 0.05, 0.6), (1, 0.085, 0.04, 0.7)], "silver", "Leg" + S, name="kneecap")
    seg("Leg" + S, [(0.05, 0.125, 0.135, 0.7), (0.35, 0.14, 0.155, 0.7), (1, 0.105, 0.115, 0.7)], "black")
    seg("Leg" + S, [(0.12, 0.11, 0.06, 0.4, 0, 0.085), (0.45, 0.125, 0.065, 0.4, 0, 0.098), (0.95, 0.10, 0.055, 0.45, 0, 0.08)], "black")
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
        z, X, Y = H.frame(bh, bt)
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
        loft(V((x, -0.098, z0 + 0.012)), V((x, -0.098, z1 - 0.012)), [(0, 0.082, 0.026, 0.6), (1, 0.088, 0.026, 0.6)], "black", bone, bevel=0.005, name="abplate")
    for x in (-0.13, 0.13):
        loft(V((x * 1.05, -0.02, z0 + 0.01)), V((x * 1.08, -0.02, z1 - 0.01)), [(0, 0.035, 0.12, 0.6), (1, 0.035, 0.13, 0.6)], "silver", bone, bevel=0.005, name="sidepanel")
# chest: one sculpted graphite breastplate over the black torso, blue V channels
seg("Spine2", [(0.0, 0.31, 0.20, 0.6), (0.45, 0.48, 0.28, 0.5), (0.85, 0.48, 0.26, 0.5), (1.0, 0.34, 0.20, 0.6)], "black")
loft(V((0, -0.06, 1.385)), V((0, -0.07, 1.565)), [(0, 0.28, 0.10, 0.5, 0, 0.0, 0.0), (0.35, 0.38, 0.14, 0.4, 0, 0.02, 0.03), (0.75, 0.40, 0.13, 0.4, 0, 0.018, 0.03), (1, 0.32, 0.09, 0.5, 0, 0, 0.0)], "black", "Spine2", name="breastplate")
for s in (1, -1):
    glow(V((0.012 * s, -0.158, 1.545)), V((0.085 * s, -0.155, 1.465)), 0.016, 0.01, "Spine2")
    glow(V((0.045 * s, -0.152, 1.43)), V((0.17 * s, -0.13, 1.40)), 0.016, 0.01, "Spine2")
    glow(V((0.16 * s, -0.128, 1.525)), V((0.185 * s, -0.11, 1.44)), 0.013, 0.01, "Spine2")
    loft(V((0.05 * s, -0.02, 1.57)), V((0.13 * s, 0.0, 1.575)), [(0, 0.07, 0.17, 0.5), (1, 0.06, 0.15, 0.5)], "silver", "Spine2", name="collar")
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
body = H.finalize(rig, B, suit, "ArmoredHero")
bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode="POSE")
idle = dict(H.IDLE, **{"Wing.L": (0, 0, 2), "Wing.R": (0, 0, -2)})
H.action(rig, "Idle", {1: {b: (0, 0, 0) for b in idle}, 30: idle, 60: {b: (0, 0, 0) for b in idle}})
open_w = {"Wing.L": (0, -35, -25), "Wing.R": (0, 35, 25),
          "WingBlade1.L": (0, -10, -75), "WingBlade2.L": (0, -5, -55), "WingBlade3.L": (0, 0, -35),
          "WingBlade1.R": (0, 10, 75), "WingBlade2.R": (0, 5, 55), "WingBlade3.R": (0, 0, 35)}
H.action(rig, "WingsDeploy", {1: {b: (0, 0, 0) for b in open_w}, 12: open_w})
bpy.ops.object.mode_set(mode="OBJECT")
H.export(rig, body, OUT, "armored_hero")
