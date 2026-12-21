"""Nocturnal: original night villain (Daybreak's opposite), built on the locked protagonist pipeline.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/nocturnal.py -- export front three side back face
Powered Human cowl with violet lenses under a deep pointed hood, crescent-moon chest sigil,
gunmetal-violet armour, violet shadow energy. Reads blender/pair/build.py as text; never writes it.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims

job = Patch("Nocturnal")
swap = job.swap

job.palette({
    "ink": ("05050b", "Suit"), "seal": ("16142a", "Suit"), "dark": ("1c1a30", "Suit"),
    "body": ("141226", "Suit"), "mask": ("0d0c1a", "Suit"), "cloth": ("17152b", "Fabric"),
    "fold": ("221f3a", "Fabric"), "tape": ("3a2f66", "Fabric"), "blade": ("3b3656", "Armor"),
    "slate": ("2a263f", "Armor"), "iron": ("24213a", "Metal"), "gun": ("4a4468", "Metal"),
    "steel": ("6e66a0", "Metal"), "silver": ("a99cff", "Metal"), "heel": ("3b3656", "Armor"),
    "blue": ("6a3cff", "Energy"), "arc": ("9a74ff", "Energy"), "ice": ("c8b6ff", "Energy"),
    "core": ("f2ecff", "Energy"), "hood": ("100e1e", "Fabric"), "hoodin": ("2a1f55", "Fabric"),
    "pierce": ("6e66a0", "Metal"), "tan": ("3a2f66", "Fabric"), "navy": ("2a1f55", "Fabric"),
    "indigo": ("2a1f55", "Fabric"), "denim": ("17152b", "Fabric"), "glide": ("6a3cff", "Glass"),
})

# No hair under the hood; the cowl stays (violet lenses come from the palette).
swap(" curls()\nif A:\n assign('02 • Retracting", "if A:\n assign('02 • Retracting")

# Crescent moon replaces the lightning chest inlay.
swap(""" flash([[(8.5,-12.84,149.3,.34),(10.07,-13.45,146.92,2.4),(4.4,-14.3,139.6,.13)],
        [(4.4,-14.32,139.6,.2),(9,-14.22,142.9,2.15),(16.2,-13.29,145.33,2.1),(18.25,-12.4,145.71,.04)],
        [(17.4,-12.94,145.36,1.74),(14.65,-13.89,141.28,2.27),(9.2,-14.14,133.75,1.85),(1.18,-11.09,120.4,.12)]])
 flash([[(-.15,14.12,149,.2),(1.2,14.18,147.6,2.5),(-6.7,14.05,138,.71)],
        [(-6.7,14.14,138,.72),(-1,14.24,141.4,2.5),(7,14.35,144,.65)],
        [(6.57,14.4,144,1.66),(1.74,14.4,136,2.5),(-6.4,11.1,121.2,.06)]],(0,-1,0))""",
""" flash([[(1+5.6*cos(radians(55+250*t/30)),-14,141.5+5.6*sin(radians(55+250*t/30)),.12+2.3*sin(pi*t/30)) for t in range(31)]])""")

# Gunmetal armour (pauldrons, vambraces, armoured legs, sabatons) like the Armored Hero; full gloves.
swap(" if A:\n  L('seal',[(132.8,27.5", " if True:\n  L('seal',[(132.8,27.5")
swap("  if A:\n   L('blade',[(99,34.6", "  if True:\n   L('blade',[(99,34.6")
swap(" if not A:\n  # asymmetrical pleats", " if False:\n  # asymmetrical pleats")
swap(" if A:\n  boot('iron',[(14,21,-.66", " if True:\n  boot('iron',[(14,21,-.66")
swap("T(hand if not (P and j==2) else 'skin',", "T(hand,")
swap("T('skin' if C or (P and k==2) else", "T('skin' if C else")

# Deep pointed hood: open at the face, draping onto the shoulders as a short mantle.
job.before("# Construct", '''def ease(t):
 t=max(0,min(1,t));return t*t*(3-2*t)
def shell(mat,rows,thick=.55,n=26,p=.9):
 rings=[]
 for row in curve(rows,2):
  z,cy,W,D,b0,b1=row
  outer=[];inner=[]
  for i in range(n+1):
   a=radians(b0+(b1-b0)*i/n)
   for ring,o in ((outer,0),(inner,thick)):
    ring.append(((W-o)*powr(sin(a),p),cy-(D-o)*powr(cos(a),p),z))
  rings.append(outer+inner[::-1])
 skin(mat,rings)
def hoodw(v):
 z=v[2];t=ease((z-152)/12)
 if z<152:u=ease((z-140)/12);return {'Spine2':1-u,'Neck':u}
 return {'Neck':1-t,'Head':t}
assign('03 • Hood',hoodw)
rows=[(139,2,28,18,60,300),(145,2,27,17.6,54,306),(151,1.8,22,15.8,48,312),(158,1.5,15.5,14,43,317),
      (168,1,13.5,13.8,41,319),(176,1.2,13.2,13.9,40,320),(182,1.8,12.7,13.7,36,324),(186.5,2.8,10.6,11.8,30,330),
      (189.8,4.5,7,8.2,24,336),(192,7,2.8,3.4,20,340)]
shell('hood',rows)
shell('hoodin',[(z,cy,W-.6,D-.6,b0+1,b1-1) for z,cy,W,D,b0,b1 in rows[3:9]],.3)
# torn mantle points over the chest and back
for s in[-1,1]:
 for y0,zt in[(-15,127),(-7,130),(8,128),(16,131)]:
  plate('hood',[(s*22.5,y0*1.08,139.6),(s*27.4,y0*1.08,139.2),(s*25,y0*1.1,zt)],(0,0,.6),.08)
''')
anims.add(job, anims.HERO + anims.FLIGHT)
job.run("nocturnal_from_pair")
