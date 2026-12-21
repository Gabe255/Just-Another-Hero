"""Overkill: original strength hero. Cheerful giant: mohawk, grin, bare arms, oversized orange gauntlets.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/overkill.py -- export front three side back face
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims

job = Patch("Overkill")
swap = job.swap

job.palette({
    "ink": ("1a0f0a", "Suit"), "seal": ("201e28", "Suit"), "dark": ("2a2833", "Suit"),
    "body": ("454250", "Suit"), "cloth": ("2b2a30", "Fabric"), "fold": ("3a3940", "Fabric"),
    "tape": ("f6ead6", "Fabric"), "blade": ("f5852c", "Armor"), "slate": ("c4561a", "Armor"),
    "iron": ("3b3a42", "Metal"), "gun": ("5b5963", "Metal"), "steel": ("ffc27a", "Metal"),
    "silver": ("ffe3b8", "Metal"), "heel": ("c9611f", "Armor"),
    "blue": ("ff6a00", "Energy"), "arc": ("ffa51f", "Energy"), "ice": ("ffd98a", "Energy"),
    "core": ("fff6e0", "Energy"), "hair": ("8f2d14", "Fabric"),
    "skin": ("a8683f", "Skin"), "skin2": ("83492a", "Skin"), "lip": ("7d3f30", "Skin"),
})

swap(" curls(A)\n", " mohawk()\n beard()\n")
swap("if not P:face()\nif P:\n assign('02 • Cowl','Head')", "face()\n# wide jaw\nF_=batch['02 • Face'][0]\nfor i,(x,y,z) in enumerate(F_):F_[i]=(x*(1.13 if z<1.66 else 1.05),y,z)\nif False:\n assign('02 • Cowl','Head')")
# No lips over the teeth; raised friendly brows.
swap(" for s in [-1,1]:orb('lip',", " if False:orb('lip',")
swap("(1.1,-10.28,172.25),(1.4,-10.25,171.12),(5.65,-8.95,172.35),(7.6,-6.8,172),(5.5,-9.05,173.4)", "(1.3,-10.2,173.1),(1.6,-10.2,172.0),(5.65,-8.95,173.3),(8.2,-6.6,171.7),(5.5,-9.05,174.5)")
# Broad open grin replaces the neutral mouth.
swap(" pipe('ink',[(-3.2,-10.27,163.3,.07)", " F_grin=[(x,-10.95+abs(x)*.24,163.05+abs(x)**1.5*.17) for x in(-4.2,-2.8,-1.4,0,1.4,2.8,4.2)]\n geo('milk',[p for x,y,z in F_grin for p in((x,y-.42,z+.5),(x,y-.42,z-1.15+abs(x)*.22))],[(2*i,2*i+1,2*i+3,2*i+2) for i in range(6)],False)\n pipe('ink',[(x,y-.3,z+.62,.2) for x,y,z in F_grin],steps=2)\n pipe('ink',[(x,y-.3,z-1.25+abs(x)*.22,.17) for x,y,z in F_grin],steps=2)\n if False:pipe('ink',[(-3.2,-10.27,163.3,.07)")
swap("def face():", '''def mohawk():
 assign('01 • Mohawk','Head')
 # shaved sides: a thin cap, then a tall crest from brow to nape
 orb('skin2',(0,1.6,175.4),(9.25,10.15,8.9),18,9)
 for j in range(13):
  t=math.radians(-52+j*14.5);h=10.5*sin(pi*min(1,(j+2.2)/13))**.7+1.2
  for x,k in((-1.7,.86),(0,1),(1.7,.86)):
   y0,z0=1.2+10*sin(t),174+10.2*cos(t);d=(sin(t+.24),cos(t+.24))
   pipe('hair',[(x*1.1,y0-d[0],z0-d[1],2),(x,y0+d[0]*h*.45*k,z0+d[1]*h*.45*k,1.9),(x*.5,y0+d[0]*h*k,z0+d[1]*h*k,.2)],n=8,steps=3)
def beard():
 assign('01 • Beard','Head')
 rows=[(158.6,-5,3.27,4.2),(159.6,-4,5.85,6.5),(163,-1,8.15,9.7),(168,-.1,8.9,10.1)]
 def surf(a,z,off):
  for (z0,y0,w0,d0),(z1,y1,w1,d1) in zip(rows,rows[1:]):
   if z<=z1 or z1==rows[-1][0]:break
  t=min(1,max(0,(z-z0)/(z1-z0)))
  y,w,d=y0+(y1-y0)*t,w0+(w1-w0)*t,d0+(d1-d0)*t
  return ((w+off)*powr(sin(a),.88),y-(d+off)*powr(cos(a),.88),z)
 rings=[]
 for i in range(17):
  a=radians(-80+i*10)
  zb=158.8+2.4*(1-cos(a))
  zt=162.5+4.6*abs(sin(a))**2.2
  outer=[surf(a,zb+(zt-zb)*k/5,.7-.25*abs(sin(a))) for k in range(6)]
  inner=[surf(a,zb+(zt-zb)*k/5,-.4) for k in range(6)]
  rings.append(outer+inner[::-1])
 skin('hair',rings)
 pipe('hair',[(-3.6,-10.1,163.2,.3),(-1.6,-10.95,164.05,.55),(0,-11.15,164.25,.55),(1.6,-10.95,164.05,.55),(3.6,-10.1,163.2,.3)],n=8,steps=2)
def face():''')

# Chest: a chunky up-arrow chevron pair (strength, "level up") instead of the lightning.
swap(""" flash([[(8.5,-12.84,149.3,.34),(10.07,-13.45,146.92,2.4),(4.4,-14.3,139.6,.13)],
        [(4.4,-14.32,139.6,.2),(9,-14.22,142.9,2.15),(16.2,-13.29,145.33,2.1),(18.25,-12.4,145.71,.04)],
        [(17.4,-12.94,145.36,1.74),(14.65,-13.89,141.28,2.27),(9.2,-14.14,133.75,1.85),(1.18,-11.09,120.4,.12)]])
 flash([[(-.15,14.12,149,.2),(1.2,14.18,147.6,2.5),(-6.7,14.05,138,.71)],
        [(-6.7,14.14,138,.72),(-1,14.24,141.4,2.5),(7,14.35,144,.65)],
        [(6.57,14.4,144,1.66),(1.74,14.4,136,2.5),(-6.4,11.1,121.2,.06)]],(0,-1,0))""",
""" for z,r in((136.5,1.7),(142.5,2)):
  flash([[(-8,-14,z-2.6,.3),(-6.4,-14,z-1.4,r),(0,-14,z+4,r),(6.4,-14,z-1.4,r),(8,-14,z-2.6,.3)]])""")

# Big pauldrons and vambraces; armoured boots.
swap(" if A:\n  L('seal',[(132.8,27.5", " if True:\n  L('seal',[(132.8,27.5")
swap("  if A:\n   L('blade',[(99,34.6", "  if True:\n   L('blade',[(99,34.6")
swap(" if not A:\n  # asymmetrical pleats", " if False:\n  # asymmetrical pleats")
swap(" if A:\n  boot('iron',[(14,21,-.66", " if True:\n  boot('iron',[(14,21,-.66")
swap(" hand='skin' if C else 'dark'", " hand='iron'")
swap("T('skin' if C or (P and k==2) else ('body' if k==0 else 'seal')", "T('blade' if k==0 else 'iron'")
swap("T(hand if not (P and j==2) else 'skin',", "T(hand,")

# Knuckle plate and a wide wrestling-style belt.
job.before("# Construct", '''
for s in (-1,1):
 assign('11 • Knuckles'+side(s),'Hand'+side(s))
 loft('blade',[(88.2,s*35,-7.6,5,1.8),(89.4,s*35,-7.9,5.5,2.4),(92.2,s*35,-7.7,5.1,2.2),(93.4,s*35,-7.3,4.3,1.5)],16,.6)
 for k in range(4):orb('steel',(s*(31.8+k*2.15),-10,90.6),(.8,.8,.9),10,6)
assign('13 • Belt','Hips')
loft('iron',[(100.4,0,.4,17.4,12.8),(101.4,0,.4,18.3,13.6),(106.2,0,.4,17.9,13.5),(107.2,0,.4,17,12.7)],28,.92)
loft('blade',[(98.8,0,-13,4.4,1.4),(100.2,0,-13.4,6.4,1.9),(107,0,-13.4,6.4,1.9),(108.6,0,-13,4.4,1.4)],18,.6)
pipe('arc',[(-3.4,-15.5,102,.5),(0,-15.7,105.4,.75),(3.4,-15.5,102,.5)],n=8)
''')
anims.add(job, anims.HERO)
job.physique(torso=(1.27, 1.2), neck=1.38, upper=1.42, fore=1.5, hand=1.42, leg=1.24, scale=1.06)
job.run("overkill_from_pair")
