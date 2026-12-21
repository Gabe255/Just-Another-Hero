"""Gold Standard: original celebrity hero. Platinum pompadour, gold shades, black suit, gilded plates, short cape.
Run from repo root (Blender 4.0+):
  blender -b -t 4 --python blender/supporting/goldstandard.py -- export front three side back face
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims, kit

job = Patch("GoldStandard")
job.palette({
    "ink": ("0b0a0d", "Suit"), "seal": ("15131a", "Suit"), "dark": ("1f1c26", "Suit"),
    "body": ("2c2836", "Suit"), "cloth": ("17151c", "Fabric"), "fold": ("24212c", "Fabric"),
    "tape": ("e8b83a", "Fabric"), "blade": ("f2c03c", "Armor"), "slate": ("c78f1f", "Armor"),
    "iron": ("a87618", "Metal"), "gun": ("d9a52c", "Metal"), "steel": ("ffdd78", "Metal"),
    "silver": ("fff2c2", "Metal"), "heel": ("f2c03c", "Armor"),
    "blue": ("ffb400", "Energy"), "arc": ("ffd24a", "Energy"), "ice": ("ffe99a", "Energy"),
    "core": ("fffbe6", "Energy"), "hair": ("f3dfa0", "Fabric"), "cape": ("f0c044", "Fabric"), "capein": ("8c1d2f", "Fabric"),
    "lens": ("3a2a08", "Glass"), "skin": ("d49b73", "Skin"), "skin2": ("a96f4c", "Skin"), "lip": ("9b5a4a", "Skin"),
})
kit.head(job, '''def pompadour():
 assign('01 • Pompadour','Head')
 strands('hair',19,82,-60,122,lambda u,t,top:.45+.4*top,2.2)
 for j in range(11):
  u=(j-5)/5;x=u*7.4;h=1-abs(u)**2.2*.55
  pipe('hair',[(x*.9,-7.2,179.8,1.5),(x*1.02,-11.6*(.86+.14*h),181.5+3*h,2.5),(x,-10.6,184+6.2*h,2.8),(x*.93,-4.4,184.6+5.6*h,2.8),(x*.86,3.2,183+2.6*h,2.4),(x*.8,8,178.5,1.4)],n=10,steps=4)
def shades():
 assign('02 • Shades','Head')
 for a0,a1 in((8,66),(-66,-8)):
  band_('steel',169.6,2.55,.5,a0,a1,.65,12);band_('lens',169.6,1.95,.95,a0+4,a1-4,.42,12)
 band_('steel',170.9,.45,.7,-9,9,.5,4)
 for a0,a1 in((66,100),(-100,-66)):band_('steel',170.6,.6,.5,a0,a1,.5,6)
''', ["pompadour()", "shades()"], jaw=(1.05, 1.02), grin=True)
kit.emblem(job, ''' p=[]
 for k in range(11):
  a=k*pi/5;r=7.4 if k%2==0 else 3.1
  p.append((r*sin(a),-14,141.8+r*cos(a),.8))
 flash([p])''')
kit.armour(job, shoulders=True, vambraces=True)
job.before("# Construct", '''
def capew(v):
 t=min(1,max(0,(v[2]-118)/26));return {'Spine1':1-t,'Spine2':t}
assign('20 • Cape',capew)
rows=[(97,6,34,22,112,248),(110,5,32,20.5,112,248),(126,3.6,29,18.5,110,250),(140,2.2,26.5,16.6,106,254),(149,1.2,24,14.6,100,260),(154.5,.8,17,12.4,96,264)]
cloth('cape',rows,.6,30)
cloth('capein',[(z,c,W-.7,D-.7,a+1,b_-1) for z,c,W,D,a,b_ in rows],.3,30)
for s in(-1,1):orb('steel',(s*17.5,-9.6,149.6),(2.6,1.3,2.6),14,8)
pipe('steel',[(-17,-10.4,148.6,.45),(-8,-14.8,145.8,.45),(0,-15.6,145,.45),(8,-14.8,145.8,.45),(17,-10.4,148.6,.45)],n=7,steps=3)
''')
anims.add(job, anims.HERO)
job.physique(torso=(1.08, 1.05), neck=1.08, upper=1.1, fore=1.06, hand=1.04, leg=1.04, scale=1.02)
job.run("goldstandard_from_pair")
