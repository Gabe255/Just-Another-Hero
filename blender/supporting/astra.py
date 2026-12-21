"""Astra: original gravity hero. Weightless hair drifting upward, orbiting halo ring, long star panels.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/astra.py -- export front three side back face
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims, kit

job = Patch("Astra")
job.palette({
    "ink": ("07081c", "Suit"), "seal": ("10133a", "Suit"), "dark": ("181c4d", "Suit"),
    "body": ("262c70", "Suit"), "cloth": ("10133a", "Fabric"), "fold": ("1d2260", "Fabric"),
    "tape": ("c9cfe8", "Fabric"), "blade": ("d5daf0", "Armor"), "slate": ("9aa3cf", "Armor"),
    "iron": ("5a6299", "Metal"), "gun": ("8790c4", "Metal"), "steel": ("e6e9f8", "Metal"),
    "silver": ("ffffff", "Metal"), "heel": ("9aa3cf", "Armor"),
    "blue": ("8d4dff", "Energy"), "arc": ("b98aff", "Energy"), "ice": ("ddc9ff", "Energy"),
    "core": ("faf5ff", "Energy"), "hair": ("ece6ff", "Fabric"), "panel": ("1b2060", "Fabric"), "star": ("ffd977", "Energy"),
    "skin": ("5e3a29", "Skin"), "skin2": ("452718", "Skin"), "lip": ("6d2f3d", "Skin"),
})
kit.head(job, '''def drift():
 assign('01 • Drifting hair','Head')
 strands('hair',17,84,-62,118,lambda u,t,top:.5+.5*top,2.2)
 R=random.Random(9)
 for ring,(rad_,n,h) in enumerate(((3.5,6,19),(7.2,12,15),(9.3,14,9))):
  for j in range(n):
   a=2*pi*(j+.5*ring)/n;x,y=rad_*sin(a),1.6-rad_*cos(a)*1.05
   if y<-4 and ring==2:continue
   z=175+8.6*sqrt(max(0,1-(rad_/10.4)**2));l=h*(.8+.4*R.random());w=R.uniform(-1.6,1.6)
   pipe('hair',[(x,y,z-1.5,2),(x*1.25+w*.4,y*1.2+1,z+l*.32,2.2),(x*1.45+w,y*1.25+2.4,z+l*.68,1.6),(x*1.2-w*.6,y*1.1+4.2,z+l,.08)],n=8,steps=3)
def star():
 assign('02 • Star mark','Head')
 for k in range(4):
  a=k*pi/2;pipe('star',[(0,-10.35,176.3,.42),(1.9*sin(a)*(1 if k%2 else .9),-10.1+abs(cos(a))*.15,176.3+2.2*cos(a),.05)],n=6)
''', ["drift()", "star()"], jaw=(.92, .96))
kit.emblem(job, ''' for k in range(4):
  a=k*pi/2;l=8.5 if k%2==0 else 6
  flash([[(0,-14,141.5,2.1),(l*sin(a),-14,141.5+l*cos(a),.06)]])
 flash([[(5.2*cos(t*pi/18),-14,141.5+5.2*sin(t*pi/18),.42) for t in range(37)]])''')
kit.armour(job)
job.before("# Construct", '''
assign('06 • Halo','Spine2')
cx,cy_,cz_=0,17,160
pipe('steel',[(29*sin(2*pi*i/48),cy_,cz_+29*cos(2*pi*i/48),.75) for i in range(49)],n=8)
pipe('arc',[(26.6*sin(2*pi*i/48),cy_,cz_+26.6*cos(2*pi*i/48),.42) for i in range(49)],n=6)
for a,r,m in((38,3.6,'star'),(128,2.4,'steel'),(205,2.9,'arc'),(303,4.4,'slate')):
 orb(m,(29*sin(radians(a)),cy_,cz_+29*cos(radians(a))),(r,r,r),16,10)
a=radians(303);pipe('star',[(29*sin(a)+6.6*cos(t*pi/12),cy_+2.4*sin(t*pi/12),cz_+29*cos(a)+2.2*cos(t*pi/12),.42) for t in range(25)],n=6)
for x in(-7,7):pipe('steel',[(x,11,148,.7),(x*.9,cy_,cz_-28.4,.7)],n=6)
assign('20 • Star panels','Hips')
for a0,a1 in((-24,24),(146,214)):
 cloth('panel',[(48,1,31,25,a0,a1),(66,.8,27,21,a0,a1),(86,.5,22.6,17,a0,a1),(104,.3,18.4,14,a0,a1)])
 for a in(a0,a1):
  pipe('star',[(W*powr(sin(radians(a)),.9),c-D*powr(cos(radians(a)),.9),z,.42) for z,c,W,D in((48,1,31,25),(66,.8,27,21),(86,.5,22.6,17),(104,.3,18.4,14))],n=6,steps=3)
for s in(-1,1):
 assign('08 • Moon cap'+side(s),'UpperArm'+side(s));orb('blade',(s*28,0,144),(6.6,8.3,7.4),18,9)
 pipe('star',[(s*(24.5+9.8*sin(radians(t))),-5.5*cos(radians(t*.6)),139.5+3*sin(radians(t)),.45) for t in range(0,91,15)],n=6)
''')
anims.add(job, anims.HERO + anims.FLIGHT)
job.physique(torso=(.88, .92), neck=.84, upper=.84, fore=.88, hand=.9, leg=.9, scale=.98)
job.run("astra_from_pair")
