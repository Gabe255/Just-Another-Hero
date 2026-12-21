"""Flashpoint: original teleporting hero, built on the locked protagonist pipeline.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/flashpoint.py -- export front three side back face
White and charcoal suit with red accents, long dark coat with split tails on their own bones,
exposed face with beard and swept hair, blue dimensional energy.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch

job = Patch("Flashpoint")
swap = job.swap

job.palette({
    "ink": ("07070c", "Suit"), "seal": ("1d1d25", "Suit"), "dark": ("2a2a33", "Suit"),
    "body": ("ececf1", "Suit"), "cloth": ("2a2a33", "Fabric"), "fold": ("34343e", "Fabric"),
    "tape": ("c41e2e", "Fabric"), "blade": ("c8202f", "Armor"), "slate": ("8e1622", "Armor"),
    "iron": ("3a3a45", "Metal"), "gun": ("5a5a68", "Metal"), "steel": ("b4b4c0", "Metal"),
    "silver": ("e6e6ee", "Metal"), "heel": ("c41e2e", "Armor"), "denim": ("1b1b22", "Fabric"),
    "coat": ("1b1b22", "Fabric"), "lining": ("b3192a", "Fabric"),
    "hair": ("17120f", "Fabric"), "skin": ("b98565", "Skin"), "skin2": ("93603f", "Skin"),
    "lip": ("8a4c40", "Skin"),
})

# Head: shared face, no earring, swept hair with a longer back, short boxed beard.
swap("  orb('silver',(s*9.7,-1.75,164.9),(.53,.52,.55))\n", "")
swap(" curls(A)\n", " swept()\n beard()\n")
swap("if not P:face()\nif P:\n assign('02 • Cowl','Head')", "face()\nif False:\n assign('02 • Cowl','Head')")
swap("def face():", '''def swept():
 assign('01 • Swept hair','Head')
 cy,cz=1.0,173.6
 orb('hair',(0,cy+.8,cz+3),(9.25,10.1,7.3),18,9)
 for j in range(19):
  phi=math.radians((j-9)/9*84)
  start=-70+abs(j-9)/9*40
  pts=[]
  for k in range(11):
   t=math.radians(start+(122-start)*k/10)
   d=V((sin(phi),cos(phi)*sin(t),cos(phi)*cos(t)))
   top=max(0,cos(phi+.3))**2
   front=max(0,1-abs(math.degrees(t)+30)/42)
   off=.65+.6*top+2.4*front*top
   p=V((0,cy,cz))+V((9.6*d.x,10.4*d.y,10.7*d.z))+d*off
   pts.append((p.x,p.y,p.z,(2.4-.9*k/10)*(.55+.45*top)))
  pipe('hair',pts,n=10,steps=2)
 # one loose lock falls across the brow
 pipe('hair',[(-1,-9.6,180.5,1.1),(2.5,-10.4,178.6,.9),(5.2,-10,176.2,.55),(6.4,-9.2,174.6,.2)],n=8,steps=2)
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

# Chest: blue portal rings replace the lightning inlay (same surface-wrapped band technique).
swap(""" flash([[(8.5,-12.84,149.3,.34),(10.07,-13.45,146.92,2.4),(4.4,-14.3,139.6,.13)],
        [(4.4,-14.32,139.6,.2),(9,-14.22,142.9,2.15),(16.2,-13.29,145.33,2.1),(18.25,-12.4,145.71,.04)],
        [(17.4,-12.94,145.36,1.74),(14.65,-13.89,141.28,2.27),(9.2,-14.14,133.75,1.85),(1.18,-11.09,120.4,.12)]])
 flash([[(-.15,14.12,149,.2),(1.2,14.18,147.6,2.5),(-6.7,14.05,138,.71)],
        [(-6.7,14.14,138,.72),(-1,14.24,141.4,2.5),(7,14.35,144,.65)],
        [(6.57,14.4,144,1.66),(1.74,14.4,136,2.5),(-6.4,11.1,121.2,.06)]],(0,-1,0))""",
""" cx,cz=0,141
 flash([[(cx+3.6*sin(t*pi/20),-14,cz+3.6*cos(t*pi/20),1.05) for t in range(41)]])
 flash([[(cx+1.9*sin(t*pi/14+.6),-14,cz+1.9*cos(t*pi/14+.6),.7) for t in range(23)]])""")

# Coat sleeves (civilian jacket sleeves, recoloured) over the suit arms; armoured legs and boots.
swap(" if C:\n  L('denim',[(117,31,1,6.7,7.4)", " if True:\n  L('denim',[(117,31,1,6.7,7.4)")
swap(" if C:\n  L('denim',[(97,35,-4,4.67,5)", " if True:\n  L('denim',[(97,35,-4,4.67,5)")
swap(" if not A:\n  # asymmetrical pleats", " if False:\n  # asymmetrical pleats")
swap(" if A:\n  boot('iron',[(14,21,-.66", " if True:\n  boot('iron',[(14,21,-.66")

# Long coat: open-front shell over the torso, two split tails on CoatTail bones.
job.before("# Construct, preserve named parts in source and bind", '''
for s in (-1,1):
 bone('CoatTail1'+side(s),(s*13,6,104),(s*17,8,80),'Hips')
 bone('CoatTail2'+side(s),(s*17,8,80),(s*19,9,56),'CoatTail1'+side(s))
def ease(t):
 t=min(1,max(0,t));return t*t*(3-2*t)
def shell(mat,rows,a0,a1,thick=.6,n=26,p=.9):
 rings=[];front=[];back=[]
 for z,cy,W,D in curve(rows,2):
  outer=[];inner=[]
  for i in range(n+1):
   a=radians(a0+(a1-a0)*i/n)
   for ring,o in ((outer,0),(inner,thick)):
    ring.append(((W-o)*powr(sin(a),p),cy-(D-o)*powr(cos(a),p),z))
  rings.append(outer+inner[::-1])
  front.append(outer[0]);back.append(outer[-1])
 skin(mat,rings)
 return front,back,rings[-1][:n+1]
def trim(path,r=.32):pipe('lining',[(*p,r) for p in path],n=6)
def coatw(v):
 x,y,z=v
 if z<112:t=ease((z-100)/12);w={'Hips':1-t,'Spine':t}
 elif z<130:t=ease((z-112)/18);w={'Spine':1-t,'Spine1':t}
 else:t=ease((z-130)/14);w={'Spine1':1-t,'Spine2':t}
 k=ease((abs(x)-15)/7)*ease((z-136)/8)
 if k>0:
  w={b:f*(1-k) for b,f in w.items()}
  w['Shoulder'+side(x)]=k
 return w
assign('20 • Coat',coatw)
upper=[(100,1.2,18.2,13.6),(112,.8,17.2,13.2),(122,.6,17,13.2),(130,.4,18.2,13.8),(136,.2,21,14.4),(143,0,23.2,14.8),(148,.4,22.8,13.4),(151,.4,19.8,11.8),(155,.6,13,10.2),(159,1.4,11.2,9.4)]
f,b_,hem=shell('coat',upper,34,326)
trim(f);trim(b_)
for s in (-1,1):
 def tailw(v,s=s):
  u=(106-v[2])/50
  if u<.22:a=ease(u/.22);return {'Hips':1-a,'CoatTail1'+side(s):a}
  c=ease((u-.38)/.5);return {'CoatTail1'+side(s):1-c,'CoatTail2'+side(s):c}
 assign('21 • Coat tail'+side(s),tailw)
 tail=[(56,4.6,24.4,15),(64,4,24,15),(74,3,23.2,14.6),(86,2,22,14.2),(96,1.4,19.8,13.8),(106,1.2,17.8,13.3)]
 a0,a1=(30,177) if s>0 else (183,330)
 f,b_,hem=shell('coat',tail,a0,a1,.55,22)
 trim(f);trim(b_);trim(hem,.36)
''')

import anims
anims.add(job, anims.HERO)
job.run("flashpoint_from_pair")
