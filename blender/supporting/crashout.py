"""Crashout: original shockwave villain. Shock-tipped spiked hair, snarl, fracture lines, impact gauntlets, torn vest.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/crashout.py -- export front three side back face
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims, kit

job = Patch("Crashout")
job.palette({
    "ink": ("0c0d10", "Suit"), "seal": ("17191f", "Suit"), "dark": ("23262e", "Suit"),
    "body": ("3b4049", "Suit"), "cloth": ("17191f", "Fabric"), "fold": ("2a2d36", "Fabric"),
    "tape": ("e9e6dc", "Fabric"), "blade": ("e9e6dc", "Armor"), "slate": ("9a9b98", "Armor"),
    "iron": ("2f333c", "Metal"), "gun": ("5d626d", "Metal"), "steel": ("dfe23a", "Metal"),
    "silver": ("f6f7c8", "Metal"), "heel": ("dfe23a", "Armor"),
    "blue": ("c6f000", "Energy"), "arc": ("dcff2e", "Energy"), "ice": ("ecff8a", "Energy"),
    "core": ("fbffe0", "Energy"), "hair": ("15161b", "Fabric"), "tip": ("dcff2e", "Fabric"), "vest": ("e9e6dc", "Fabric"),
    "skin": ("c99672", "Skin"), "skin2": ("99684a", "Skin"), "lip": ("8a4a40", "Skin"),
})
kit.head(job, '''def shock():
 assign('01 • Shock hair','Head')
 strands('hair',17,82,-62,114,lambda u,t,top:.5+.5*top,2.2)
 R=random.Random(13)
 for ring,(rad_,n,h) in enumerate(((2.2,3,14),(6,8,13),(9.2,13,10.5))):
  for j in range(n):
   a=2*pi*(j+.5*ring)/n+R.uniform(-.12,.12);x,y=rad_*sin(a),1.6-rad_*cos(a)
   if ring==2 and y<-5.5:continue
   z=175.2+8.8*sqrt(max(0,1-(rad_/10.5)**2));d=V((x*.13+R.uniform(-.25,.25),y*.13+.12,1)).normalized();l=h*R.uniform(.75,1.2);q=V((x,y,z))
   pipe('hair',[(*(q-d*1.5),2.5),(*(q+d*l*.45),1.9),(*(q+d*l*.72),1.1)],n=6,steps=2)
   pipe('tip',[(*(q+d*l*.68),1.24),(*(q+d*l*1.1),.05)],n=6,steps=1)
def scar():
 assign('02 • Fracture mark','Head')
 pipe('arc',[(-6.2,-8.9,173.6,.12),(-5,-9.7,171.6,.3),(-5.8,-9.3,168,.24),(-4.3,-9.95,166.2,.3),(-5.2,-9.1,163.6,.05)],n=6,steps=1)
''', ["shock()", "scar()"], jaw=(1.02, 1.0))
# Angry brows and a bared-teeth snarl.
job.swap("(1.1,-10.28,172.25),(1.4,-10.25,171.12),(5.65,-8.95,172.35),(7.6,-6.8,172),(5.5,-9.05,173.4)", "(.9,-10.4,171.0),(1.3,-10.4,169.9),(5.65,-9.0,172.6),(8.2,-6.6,173.6),(5.3,-9.2,174.2)")
job.swap(" for s in [-1,1]:orb('lip',", " if False:orb('lip',")
job.swap(" pipe('ink',[(-3.2,-10.27,163.3,.07)", ''' q=[(-3.9,-10,162.7),(-2.4,-10.6,163.5),(-.8,-11,163.2),(.8,-11,163.2),(2.4,-10.6,163.7),(4.1,-9.9,163.4)]
 geo('milk',[p for x,y,z in q for p in((x,y-.35,z+.75),(x,y-.35,z-.95))],[(2*i,2*i+1,2*i+3,2*i+2) for i in range(5)],False)
 for e in(.8,-1):pipe('ink',[(x,y-.42,z+e,.2) for x,y,z in q],steps=1)
 for x,y,z in q[1:-1]:pipe('ink',[(x,y-.46,z+.7,.09),(x,y-.46,z-.9,.09)],steps=1)
 if False:pipe('ink',[(-3.2,-10.27,163.3,.07)''')
kit.emblem(job, ''' for p in ([(0,150),(-1.8,146.5),(1.2,143),(-2.2,138.5),(.8,134.5),(-.6,129)],[(-1.8,146.5),(-6,145),(-8.2,147.6),(-13,145.4)],[(1.2,143),(5.6,143.8),(7.4,140.6),(12.4,141.8)],[(-2.2,138.5),(-6.5,136.4),(-8.6,132.6)],[(.8,134.5),(5,132.4),(6.6,128.6)]):
  flash([[(x,-14,z,.95-.8*i/(len(p)-1)) for i,(x,z) in enumerate(p)]])''')
kit.armour(job, vambraces=True)
job.before("# Construct", '''
def vestw(v):
 t=min(1,max(0,(v[2]-116)/22));return {'Spine':1-t,'Spine2':t}
assign('20 • Torn vest',vestw)
for a0,a1 in((40,180),(180,320)):
 R=random.Random(a0);rings=[]
 for z,cy,W,D in curve([(106,.8,21.6,15.4),(118,.6,20.6,14.6),(132,.8,22.4,15.8),(144,1,22.8,15.8),(151,1,18.5,13.6)],2):
  outer=[];inner=[]
  for i in range(17):
   a=radians(a0+(a1-a0)*i/16);zz=z-(4.6*(i%2) if z<106.5 else 0)
   for ring,o in((outer,0),(inner,.6)):ring.append(((W-o)*powr(sin(a),.9),cy-(D-o)*powr(cos(a),.9),zz))
  rings.append(outer+inner[::-1])
 skin('vest',rings)
for s in(-1,1):
 assign('10 • Impact gauntlet'+side(s),'ForeArm'+side(s))
 loft('blade',[(97,s*35,-4,6.4,6.6),(98.4,s*35,-3.9,8,8.2),(105,s*34.4,-2.4,8.5,8.6),(112,s*33.4,-.6,9.3,9.2),(113.4,s*33.2,-.4,8.2,8.1)],8,1)
 for z,r in((100.4,8.35),(108.6,9.15)):
  cx,cy=(34.9,-3.6) if z<104 else (33.9,-1.5)
  pipe('arc',[(s*cx+r*sin(2*pi*i/24),cy+r*1.02*cos(2*pi*i/24),z,.5) for i in range(25)],n=6)
 for a in range(0,360,90):
  d=V((s*cos(radians(a+45)),sin(radians(a+45)),0));q=V((s*34.4,-2.4,105))+d*8.2
  pipe('steel',[(*q,1.7),(*(q+d*3.4),1.5),(*(q+d*3.6),.9)],n=10,steps=1)
 assign('11 • Knuckles'+side(s),'Hand'+side(s))
 loft('blade',[(87.6,s*35,-7.4,5,2),(89,s*35,-7.8,5.8,2.7),(92.4,s*35,-7.5,5.4,2.4),(93.6,s*35,-7,4.4,1.6)],8,.8)
''')
anims.add(job, anims.HERO)
job.physique(torso=(1.04, 1.02), neck=1.02, upper=1.05, fore=1.16, hand=1.2, leg=1.0, scale=1.0)
job.run("crashout_from_pair")
