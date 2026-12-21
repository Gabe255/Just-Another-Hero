"""Heavyweight: original wrestler villain. Flame mask, champion belt, ring-robe mantle, taped fists, colossal frame.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/heavyweight.py -- export front three side back face
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims, kit

job = Patch("Heavyweight")
job.palette({
    "ink": ("3a1d12", "Skin"), "seal": ("8d5535", "Skin"), "dark": ("a96a43", "Skin"),
    "body": ("c98a5c", "Skin"), "cloth": ("8e1226", "Fabric"), "fold": ("a81c33", "Fabric"),
    "tape": ("f3ead9", "Fabric"), "blade": ("a81c33", "Armor"), "slate": ("7d1022", "Armor"),
    "iron": ("e2ab35", "Metal"), "gun": ("c0861f", "Metal"), "steel": ("ffd468", "Metal"),
    "silver": ("ffe9ae", "Metal"), "heel": ("e2ab35", "Armor"),
    "blue": ("8d5535", "Skin"), "arc": ("8d5535", "Skin"), "ice": ("a96a43", "Skin"), "core": ("a96a43", "Skin"),
    "hair": ("ffd468", "Fabric"), "robe": ("b3182f", "Fabric"), "lining": ("ffd468", "Fabric"), "gem": ("3fe0ff", "Energy"),
    "skin": ("a81c33", "Fabric"), "skin2": ("7d1022", "Fabric"), "lip": ("c98a5c", "Skin"),
})
kit.head(job, '''def mask():
 assign('01 • Mask crest','Head')
 orb('skin',(0,1.2,175.2),(9.6,10.6,9.4),20,10)
 for j in range(9):
  t=math.radians(-46+j*17);h=5.6*sin(pi*min(1,(j+1.6)/9.4))**.8
  y0,z0=1.2+10*sin(t),174.6+10*cos(t)
  pipe('hair',[(0,y0-sin(t),z0-cos(t),1.9),(0,y0+sin(t+.3)*h*.55,z0+cos(t+.3)*h*.55,1.6),(0,y0+sin(t+.55)*h,z0+cos(t+.55)*h,.1)],n=8,steps=3)
def flames():
 assign('02 • Mask trim','Head')
 for s in(-1,1):
  pipe('hair',[(s*1.2,-11.1,170.2,.35),(s*2.6,-10.9,171.9,.62),(s*5.6,-9.6,172.6,.7),(s*8.4,-6.6,171.7,.55),(s*9.9,-2.4,174.6,.08)],n=7,steps=4)
  pipe('hair',[(s*1.4,-10.9,168.2,.3),(s*3.6,-10.4,167.2,.55),(s*6.4,-8.8,167.3,.6),(s*9.1,-5,169.2,.5),(s*10,-.6,170.6,.06)],n=7,steps=4)
  pipe('hair',[(s*3.4,-9.9,164.7,.5),(s*6.2,-7.9,163.4,.55),(s*8.2,-3.4,164.4,.08)],n=7,steps=4)
 pipe('hair',[(0,-10.7,172.6,.3),(0,-10.6,176.5,1.2),(0,-8.4,180.6,.9),(0,-5,183,.3)],n=8,steps=4)
 orb('gem',(0,-11.1,176.6),(1.25,.9,1.6),12,8)
''', ["mask()", "flames()"], jaw=(1.16, 1.08))
kit.emblem(job, ''' pass''')
kit.armour(job)
job.swap("T('skin' if C else ('body' if k==0 else 'seal')", "T('tape' if k<2 else 'body'")
job.swap(" hand='skin' if C else 'dark'", " hand='tape'")
# tall red wrestling boots
job.swap("  L('dark',[(14.8,21,1,5,6)", "  L('cloth',[(14.8,21,1,5,6)")
job.swap("boot('dark' if not C else 'navy',", "boot('cloth',")
job.swap("boot('ink',[(17,21,.13", "boot('fold',[(17,21,.13")
job.before("# Construct", '''
assign('13 • Champion belt','Hips')
loft('slate',[(99.5,0,.4,17.6,12.9),(100.6,0,.4,18.7,13.9),(107.6,0,.4,18.4,13.8),(108.8,0,.4,17.3,12.9)],28,.92)
for r,h,y in((9.2,1,-13.4),(7.4,.9,-14.6),(4.6,.8,-15.5)):
 loft('steel' if r!=7.4 else 'iron',[(104-r*.86,0,y,.8,.6),(104-r*.6,0,y,r*.86,h+.3),(104,0,y,r,h+.5),(104+r*.6,0,y,r*.86,h+.3),(104+r*.86,0,y,.8,.6)],20,1)
pipe('gem',[(2.4*sin(2*pi*i/5*2),-16.9,104+2.4*cos(2*pi*i/5*2),.5) for i in range(6)],n=7)
for s in(-1,1):orb('steel',(s*13.6,-10.6,104),(3.1,1.7,3.4),14,8)
def robe(v):
 t=min(1,max(0,(v[2]-122)/24));return {'Spine1':1-t,'Spine2':t}
assign('20 • Ring robe',robe)
rows=[(101,5,37,23,104,256),(116,4,34,21.5,102,258),(132,2.6,30.5,19.5,98,262),(144,1.4,27.5,17.2,92,268),(151,.9,23,14.6,86,274),(155,.8,17,12.4,84,276)]
cloth('robe',rows,.7,30)
cloth('lining',[(z,c,W-.9,D-.9,a+1,b_-1) for z,c,W,D,a,b_ in rows],.3,30)
for a in(104,256):pipe('lining',[(W*powr(sin(radians(a+(m-104)*(1 if a<180 else -1))),.9),c-D*powr(cos(radians(a+(m-104)*(1 if a<180 else -1))),.9),z,1.5) for z,c,W,D,m,_ in rows],n=8,steps=3)
pipe('lining',[(37*powr(sin(radians(a)),.9),5-23*powr(cos(radians(a)),.9),101,1.6) for a in range(104,257,8)],n=8)
for s in(-1,1):
 assign('10 • Wrist tape'+side(s),'ForeArm'+side(s))
 loft('tape',[(98,s*35,-4,4.4,4.8),(99,s*34.9,-3.8,5.2,5.6),(107,s*34.1,-2,6.3,6.2),(108,s*34,-1.8,5.6,5.5)],18,1)
''')
anims.add(job, anims.HERO)
job.physique(torso=(1.34, 1.3), neck=1.6, upper=1.62, fore=1.55, hand=1.38, leg=1.32, scale=1.1)
job.run("heavyweight_from_pair")
