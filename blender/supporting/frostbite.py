"""Frostbite: original ice racer. Swept ice-spike hair, wrap visor, crystal shoulders, wind-blown scarf.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/frostbite.py -- export front three side back face
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims, kit

job = Patch("Frostbite")
job.palette({
    "ink": ("0a1626", "Suit"), "seal": ("12304f", "Suit"), "dark": ("1a4066", "Suit"),
    "body": ("eef8ff", "Suit"), "cloth": ("12304f", "Fabric"), "fold": ("1a4066", "Fabric"),
    "tape": ("5cc6f2", "Fabric"), "blade": ("bfe9fb", "Armor"), "slate": ("7fcdf0", "Armor"),
    "iron": ("2d6592", "Metal"), "gun": ("5fa3cc", "Metal"), "steel": ("d8f3ff", "Metal"),
    "silver": ("ffffff", "Metal"), "heel": ("2d9fe0", "Armor"),
    "blue": ("19b9ff", "Energy"), "arc": ("58d8ff", "Energy"), "ice": ("b5f1ff", "Energy"),
    "core": ("f4fdff", "Energy"), "hair": ("dff4ff", "Fabric"), "scarf": ("1f7fc4", "Fabric"),
    "crystal": ("9fe6ff", "Glass"), "skin": ("e2b196", "Skin"), "skin2": ("b9836c", "Skin"), "lip": ("a8665c", "Skin"),
})
kit.head(job, '''def spikes():
 assign('01 • Ice spikes','Head')
 strands('hair',17,80,-60,112,lambda u,t,top:.5+.6*top,2.2)
 for j in range(5):
  t=math.radians(-34+j*30)
  for x in(-6,-3,0,3,6):
   d=V((x*.045,sin(t+.42),cos(t+.42)+.1)).normalized();q=V((x*(1-.1*abs(j-1)),1+9.4*sin(t),174+(10-.09*x*x)*cos(t)))
   L_=(9.5-abs(x)*.55)*(1 if j<3 else .8)
   pipe('hair',[(*(q-d*1.2),2.1),(*(q+d*L_*.45+V((0,.6,0))),1.5),(*(q+d*L_+V((0,2.6,-.4))),.06)],n=6,steps=2)
def visor():
 assign('02 • Visor','Head')
 band_('ink',169.7,2.5,.35,-104,104,.75);band_('arc',169.8,1.55,1.0,-78,78,.42)
''', ["spikes()", "visor()"], jaw=(.97, .99))
kit.emblem(job, ''' for k in range(6):
  a=k*pi/3;X=lambda r,b=0:(r*sin(a+b),-14,141.5+r*cos(a+b))
  flash([[(*X(.6),1.05),(*X(7),.75)],[(*X(4.1),.6),(*X(6.2,.42),.4)],[(*X(4.1),.6),(*X(6.2,-.42),.4)]])''')
kit.armour(job, vambraces=True)
job.before("# Construct", '''
def shard(mat,base,tip,r):
 b0,t0=V(base),V(tip);ax=(t0-b0).normalized();u=ax.orthogonal().normalized();w=ax.cross(u);m=b0.lerp(t0,.34)
 skin(mat,[[tuple(c+(u*cos(i*pi/2.5)+w*sin(i*pi/2.5))*q) for i in range(5)] for c,q in((b0,r*.7),(m,r),(t0,.08))],False)
for s in(-1,1):
 assign('08 • Crystals'+side(s),'Shoulder'+side(s))
 for(x,y,z),(dx,dy,dz),r in[((21,1,150),(11,3,17),3.4),((25,-3,148),(14,-6,9),2.9),((24,5,148),(13,9,10),2.8),((17,3,152),(3,5,13),2.5)]:
  shard('crystal',(s*x,y,z),(s*(x+dx),y+dy,z+dz),r)
 assign('10 • Ice fin'+side(s),'ForeArm'+side(s))
 for z,l in((117,11),(111,8.5),(105.5,6)):shard('crystal',(s*37,2,z),(s*(37+l*.62),5,z+l),2)
assign('07 • Scarf','Spine2')
pipe('scarf',[((13.6)*sin(radians(a)),.5-13.2*cos(radians(a)),154.4+1.6*sin(radians(a*.5)),3) for a in range(0,361,20)],n=9)
for x,o,l in((-4,0,1),(5,2.4,.8)):
 pts=[V((x+o*.3+l*4*sin(k*.9+o),11+k*5.2*l,154-k*2.4+3*sin(k*.85+o))) for k in range(9)]
 skin('scarf',[[tuple(p+V((cos(t),0,sin(t)))*w*e+V((-sin(t),0,cos(t)))*h) for e,h in((-1,.55),(1,.55),(1,-.55),(-1,-.55))] for k,p in enumerate(pts) for w,t in((3.1+k*.36,.75+.55*sin(k*.8+o)),)],False)
''')
anims.add(job, anims.HERO)
job.physique(torso=(.95, .95), neck=.94, upper=.94, fore=.95, leg=1.0, scale=.985)
job.run("frostbite_from_pair")
