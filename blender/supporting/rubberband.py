"""Rubberband: original elastic hero. Lanky frame, big hands, springy curls, forehead goggles, stretch bands.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/rubberband.py -- export front three side back face
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims, kit

job = Patch("Rubberband")
job.palette({
    "ink": ("0d1f1c", "Suit"), "seal": ("123f3a", "Suit"), "dark": ("17564e", "Suit"),
    "body": ("a7ec63", "Suit"), "cloth": ("17564e", "Fabric"), "fold": ("1f6b61", "Fabric"),
    "tape": ("ff7a3d", "Fabric"), "blade": ("ff7a3d", "Armor"), "slate": ("d9551f", "Armor"),
    "iron": ("1f6b61", "Metal"), "gun": ("3a8f83", "Metal"), "steel": ("ffe1c9", "Metal"),
    "silver": ("ffffff", "Metal"), "heel": ("ff7a3d", "Armor"),
    "blue": ("ffd21f", "Energy"), "arc": ("ffe04d", "Energy"), "ice": ("fff0a0", "Energy"),
    "core": ("fffde6", "Energy"), "hair": ("b5461d", "Fabric"), "lens": ("ffd21f", "Glass"),
    "skin": ("e0a883", "Skin"), "skin2": ("b57d5a", "Skin"), "lip": ("a9614f", "Skin"),
})
kit.head(job, '''def springs():
 assign('01 • Spring curls','Head')
 strands('hair',15,80,-46,112,lambda u,t,top:.4,2.1)
 R=random.Random(4)
 for ring,(rad_,n) in enumerate(((2.6,4),(6.4,9),(9,12))):
  for j in range(n):
   a=2*pi*(j+.4*ring)/n;x,y=rad_*sin(a),1.8-rad_*cos(a)
   if ring==2 and y<-3.5:continue
   z=175.4+9*sqrt(max(0,1-(rad_/10.6)**2));out_=V((x*.12,y*.1,1)).normalized();l=9.5-ring*2.2+R.random()*2.2;ph=R.random()*6
   pipe('hair',[(*(V((x,y,z))+out_*(l*k/16)+V((cos(ph+k*.95),sin(ph+k*.95),0))*1.75),1.15-.03*k) for k in range(17)],n=7,steps=1)
def goggles():
 assign('02 • Goggles','Head')
 band_('ink',175.4,1.1,.5,-180,180,.5,34)
 for a0,a1 in((4,48),(-48,-4)):band_('blade',175.6,2.6,.8,a0,a1,1.1,10);band_('lens',175.6,1.8,1.7,a0+5,a1-5,.5,10)
''', ["springs()", "goggles()"], jaw=(.96, .97), grin=True)
kit.emblem(job, ''' flash([[((.6+.36*t)*cos(t*.62),-14,141.5+(.6+.36*t)*sin(t*.62),.95) for t in range(23)]])''')
kit.armour(job)
job.before("# Construct", '''
def ringband(mat,c,ax,r,h=1.15,t=.75):
 c=V(c);ax=V(ax).normalized();u=ax.orthogonal().normalized();w=ax.cross(u);sec=[]
 for i in range(25):
  q=u*cos(2*pi*i/24)+w*sin(2*pi*i/24);sec.append([tuple(c+q*(r+a)+ax*b_) for a,b_ in((t,-h),(t,h),(-.6,h),(-.6,-h))])
 skin(mat,sec)
for s in(-1,1):
 up,fo=(V((s*31,1,120))-V((s*22,0,147))),(V((s*35,-4,97))-V((s*31,1,120)))
 ul,le=(V((s*15,-1,62))-V((s*9,0,100))),(V((s*21,1,15))-V((s*15,-1,62)))
 for bn,o,d,fr,r,g in(('UpperArm',(s*22,0,147),up,(.42,.62,.82),(8.1,7.4,6.4),'08'),('ForeArm',(s*31,1,120),fo,(.24,.5,.76),(6.9,6.7,5.6),'10')):
  assign(g+' • Bands'+side(s),bn+side(s))
  for f,q in zip(fr,r):ringband('blade',V(o)+d*f,d,q)
 assign('14 • Bands'+side(s),'UpLeg'+side(s))
 for f,q in((.34,10.6),(.5,10)):ringband('blade',V((s*9.6,0,100))+ul*f,ul,q)
''')
anims.add(job, anims.HERO)
job.physique(torso=(.9, .9), neck=.85, upper=.82, fore=.9, hand=1.42, leg=.86, scale=1.03)
job.run("rubberband_from_pair")
