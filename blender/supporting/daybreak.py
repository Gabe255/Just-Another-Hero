"""Daybreak: original solar mentor hero, built on the locked protagonist pipeline.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/daybreak.py -- export front three side back face
Reads blender/pair/build.py as text and applies asserted edits; never writes the locked sources.
Body, hands, rig, weights, UVs, cel material and export come from the approved Powered Human /
Armored Hero code paths, so proportions and deformation match the protagonists.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch

job = Patch("Daybreak")
swap = job.swap

# White suit, warm gold armour, solar energy. Material names keep their comic-shader kinds.
palette = {
    "ink": ("5a3d1c", "Suit"), "seal": ("d8d0c0", "Suit"), "dark": ("ece6da", "Suit"),
    "body": ("f8f5ee", "Suit"), "cloth": ("efe9de", "Fabric"), "fold": ("d6cdbd", "Fabric"),
    "tape": ("c9a24a", "Fabric"), "blade": ("e2aa32", "Armor"), "slate": ("c78f24", "Armor"),
    "iron": ("a8741c", "Metal"), "gun": ("d6a03a", "Metal"), "steel": ("f3c95c", "Metal"),
    "silver": ("ffeab0", "Metal"), "heel": ("c99a3a", "Armor"),
    "blue": ("ff8a12", "Energy"), "arc": ("ffbb33", "Energy"), "ice": ("ffe38f", "Energy"),
    "core": ("fffbe8", "Energy"), "hair": ("2a1c16", "Fabric"),
    "skin": ("c99470", "Skin"), "skin2": ("a2694c", "Skin"), "lip": ("94564a", "Skin"),
}
job.palette(palette)

# Head: unmasked face (shared facial construction) with an original swept-back hairstyle.
swap("  orb('silver',(s*9.7,-1.75,164.9),(.53,.52,.55))\n", "")
swap(" curls(A)\n", " swept()\n")
swap("if not P:face()\nif P:\n assign('02 • Cowl','Head')", "face()\n# mature jaw and cheekbones: widen the lower face only\nF_=batch['02 • Face'][0]\nfor i,(x,y,z) in enumerate(F_):F_[i]=(x*(1.075 if z<1.655 else (1.03 if z<1.70 else 1)),y,z)\nif False:\n assign('02 • Cowl','Head')")
swap("def face():", '''def swept():
 assign('01 • Swept hair','Head')
 cy,cz=1.0,173.6
 orb('hair',(0,cy+.8,cz+3),(9.25,10.1,7.3),18,9)
 # strands follow the skull from hairline to nape; lift builds the front sweep
 for j in range(19):
  phi=math.radians((j-9)/9*82)
  start=-68+abs(j-9)/9*42
  pts=[]
  for k in range(10):
   t=math.radians(start+(110-start)*k/9)
   d=V((sin(phi),cos(phi)*sin(t),cos(phi)*cos(t)))
   front=max(0,1-abs(math.degrees(t)+26)/40)
   top=max(0,cos(phi-.22))**2
   off=.55+.7*top+3.3*front*top
   p=V((0,cy,cz))+V((9.5*d.x,10.3*d.y,10.6*d.z))+d*off
   pts.append((p.x,p.y,p.z,(2.45-.75*k/9)*(.5+.5*top)))
  pipe('hair',pts,n=10,steps=2)
def face():''')

# Chest: solar emblem replaces the lightning inlay (same surface-wrapped band technique).
swap(""" flash([[(8.5,-12.84,149.3,.34),(10.07,-13.45,146.92,2.4),(4.4,-14.3,139.6,.13)],
        [(4.4,-14.32,139.6,.2),(9,-14.22,142.9,2.15),(16.2,-13.29,145.33,2.1),(18.25,-12.4,145.71,.04)],
        [(17.4,-12.94,145.36,1.74),(14.65,-13.89,141.28,2.27),(9.2,-14.14,133.75,1.85),(1.18,-11.09,120.4,.12)]])
 flash([[(-.15,14.12,149,.2),(1.2,14.18,147.6,2.5),(-6.7,14.05,138,.71)],
        [(-6.7,14.14,138,.72),(-1,14.24,141.4,2.5),(7,14.35,144,.65)],
        [(6.57,14.4,144,1.66),(1.74,14.4,136,2.5),(-6.4,11.1,121.2,.06)]],(0,-1,0))""",
""" cx,cz=0,141.5
 flash([[(cx+2.6*sin(t*pi/20),-14,cz+2.6*cos(t*pi/20),.95) for t in range(41)]])
 for k in range(12):
  a=k*pi/6
  long=6.9 if k%3==0 else 5.4
  flash([[(cx+3.6*sin(a),-14,cz+3.6*cos(a),1.5),(cx+long*sin(a),-14,cz+long*cos(a),.08)]])""")
swap("if P:\n # asymmetrical lightning inlay", "if True:\n # asymmetrical lightning inlay")

# Gold armour: Armored Hero pauldrons and vambraces, plus armoured legs and sabatons instead of
# cargo trousers and high tops. Full gloves (no exposed fingertips).
swap(" if A:\n  L('seal',[(132.8,27.5", " if True:\n  L('seal',[(132.8,27.5")
swap("  if A:\n   L('blade',[(99,34.6", "  if True:\n   L('blade',[(99,34.6")
swap(" if not A:\n  # asymmetrical pleats", " if False:\n  # asymmetrical pleats")
swap(" if A:\n  boot('iron',[(14,21,-.66", " if True:\n  boot('iron',[(14,21,-.66")
swap("T('skin' if C or (P and k==2) else", "T('skin' if C else")
swap("T(hand if not (P and j==2) else 'skin',", "T(hand,")

import anims
anims.add(job, anims.HERO + anims.FLIGHT)
job.run("daybreak_from_pair")
