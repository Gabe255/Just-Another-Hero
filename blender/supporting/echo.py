"""Echo: original sound hero. Music lover: over-ear headphones, undercut bob, equaliser chest, speaker cuffs.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/echo.py -- export front three side back face
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims

job = Patch("Echo")
swap = job.swap

job.palette({
    "ink": ("150c22", "Suit"), "seal": ("2a1a40", "Suit"), "dark": ("33204d", "Suit"),
    "body": ("ab78df", "Suit"), "cloth": ("2a1a40", "Fabric"), "fold": ("3d2a5c", "Fabric"),
    "tape": ("f4effb", "Fabric"), "blade": ("f4effb", "Armor"), "slate": ("d9c9ef", "Armor"),
    "iron": ("d9c9ef", "Metal"), "gun": ("7a5aa6", "Metal"), "steel": ("f4effb", "Metal"),
    "silver": ("ffffff", "Metal"), "heel": ("ff5fb0", "Armor"),
    "blue": ("ff4fa8", "Energy"), "arc": ("ff7cc0", "Energy"), "ice": ("ffb3da", "Energy"),
    "core": ("fff0f8", "Energy"), "hair": ("1c1418", "Fabric"), "streak": ("ff5fb0", "Fabric"),
    "skin": ("7a4a33", "Skin"), "skin2": ("5c3424", "Skin"), "lip": ("6b3040", "Skin"),
})

swap(" curls(A)\n", " bob()\n phones()\n")
swap("if not P:face()\nif P:\n assign('02 • Cowl','Head')", "face()\n# finer jaw\nF_=batch['02 • Face'][0]\nfor i,(x,y,z) in enumerate(F_):F_[i]=(x*(.93 if z<1.66 else .97),y,z)\nif False:\n assign('02 • Cowl','Head')")
swap("def face():", '''def bob():
 assign('01 • Bob','Head')
 cy,cz=1.0,173.6
 orb('hair',(0,cy+.8,cz+3),(9.3,10.2,7.4),18,9)
 # one long side swept across the brow, the other cropped close
 for j in range(21):
  phi=math.radians((j-10)/10*88);long=(j-10)/10
  start=-64+abs(long)*44;end=128 if long>-.35 else 96
  pts=[]
  for k in range(11):
   t=math.radians(start+(end-start)*k/10)
   d=V((sin(phi),cos(phi)*sin(t),cos(phi)*cos(t)))
   front=max(0,1-abs(math.degrees(t)+30)/42);top=max(0,cos(phi-.35))**2
   off=(.7+.8*max(0,long))+2.2*front*top
   p=V((0,cy,cz))+V((9.6*d.x,10.4*d.y,10.7*d.z))+d*off
   pts.append((p.x,p.y,p.z,(2.4-.6*k/10)*(.55+.45*top)))
  pipe('streak' if j in(13,14) else 'hair',pts,n=10,steps=2)
 # chin-length curtain on the long side, tucked at the back
 for k in range(7):
  a=math.radians(38+k*20)
  x,y=9.9*sin(a),1-10.2*cos(a)
  pipe('streak' if k==0 else 'hair',[(x*.82,y*.84,179,1.5),(x*1.02,y,173,2.1),(x*1.07,y*1.03,166.5,1.9),(x*.97,y*.95,161.2-(k==0)*1.4,.3)],n=9,steps=3)
 # fringe
 for k in range(4):
  pipe('streak' if k==3 else 'hair',[(-3+k*2,-7.5,181.8,1.2),(0+k*2.1,-10.6,179,1.35),(3.4+k*1.9,-10.6,175.6,1),(5.6+k*1.35,-9.2,172.6-k*.5,.2)],n=8,steps=3)
def phones():
 assign('01 • Headphones','Head')
 pipe('blade',[(11.6*sin(radians(a)),1.4,170+16.3*cos(radians(a)),1.15) for a in range(-88,89,8)],n=10)
 pipe('heel',[(12.4*sin(radians(a)),1.4,170+17.3*cos(radians(a)),.55) for a in range(-46,47,8)],n=8)
 for s in(-1,1):
  def disc(mat,x0,x1,r):
   skin(mat,[[(s*x,1.4+q*cos(2*pi*i/20),168+q*1.12*sin(2*pi*i/20)) for i in range(20)] for x,q in((x0,r*.86),(x0+.35,r),(x1-.35,r),(x1,r*.86))])
  disc('seal',9.4,11.3,4.5);disc('blade',11,13,4.1);disc('arc',12.9,13.3,2.7);disc('seal',13.2,13.6,1.7)
def face():''')

# Equaliser bars across the chest.
swap(""" flash([[(8.5,-12.84,149.3,.34),(10.07,-13.45,146.92,2.4),(4.4,-14.3,139.6,.13)],
        [(4.4,-14.32,139.6,.2),(9,-14.22,142.9,2.15),(16.2,-13.29,145.33,2.1),(18.25,-12.4,145.71,.04)],
        [(17.4,-12.94,145.36,1.74),(14.65,-13.89,141.28,2.27),(9.2,-14.14,133.75,1.85),(1.18,-11.09,120.4,.12)]])
 flash([[(-.15,14.12,149,.2),(1.2,14.18,147.6,2.5),(-6.7,14.05,138,.71)],
        [(-6.7,14.14,138,.72),(-1,14.24,141.4,2.5),(7,14.35,144,.65)],
        [(6.57,14.4,144,1.66),(1.74,14.4,136,2.5),(-6.4,11.1,121.2,.06)]],(0,-1,0))""",
""" for k,h in enumerate([2.6,5.6,9.4,6.8,11.2,7.4,4.2]):
  x=-9+k*3
  flash([[(x,-14,141.5-h/2,1.02),(x,-14,141.5+h/2,1.02)]])""")

swap(" if not A:\n  # asymmetrical pleats", " if False:\n  # asymmetrical pleats")
swap(" if A:\n  boot('iron',[(14,21,-.66", " if True:\n  boot('iron',[(14,21,-.66")
swap("T(hand if not (P and j==2) else 'skin',", "T(hand,")

# Speaker cuffs: a broad ring with a glowing cone facing out from each forearm, and round shoulder caps.
job.before("# Construct", '''
for s in (-1,1):
 assign('10 • Speaker'+side(s),'ForeArm'+side(s))
 loft('blade',[(102,s*34.5,-3,6.2,6.2),(103.2,s*34.4,-2.8,7.4,7.4),(109.6,s*33.7,-1.3,7.9,7.9),(110.8,s*33.5,-1,6.8,6.8)],20,1)
 for mat,x0,x1,r in(('seal',40.5,42.4,3.6),('arc',42.2,42.7,2.7),('seal',42.6,43,1.3)):
  skin(mat,[[(s*x,-2+q*cos(2*pi*i/18),106.4+q*sin(2*pi*i/18)) for i in range(18)] for x,q in((x0,r),(x1,r*.88))])
 assign('08 • Cap'+side(s),'UpperArm'+side(s))
 orb('blade',(s*28.2,0,144.2),(6.6,8.2,7.2),18,9)
 T_=[(s*(29+6.4*cos(radians(a))*.7),-8.3+abs(sin(radians(a)))*.7,143.5+4.2*sin(radians(a)),.55) for a in range(0,361,24)]
 pipe('arc',T_,n=7)
''')
anims.add(job, anims.HERO)
job.physique(torso=(.9, .92), neck=.86, upper=.86, fore=.9, hand=.92, leg=.92, scale=.955)
job.run("echo_from_pair")
