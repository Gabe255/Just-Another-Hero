"""The heavy of the street crews: bald, bearded, biker vest over a gut, bare arms, taped fists.
Run from repo root:
  blender -b -t 4 --python blender/supporting/robber_heavy.py -- export front three side back face
Reads the locked blender/pair/build.py as text and applies asserted edits; never writes it.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims

job = Patch("RobberHeavy")
swap = job.swap
swap("C=model=='Civilian'", "C=True")
F = lambda h: (h, "Fabric")
job.palette({
    "denim": F("2b2f45"), "navy": F("1f2233"), "indigo": F("e6e1d4"), "cloth": F("5a4a3c"), "fold": F("6b5949"), "tape": F("f3ead9"),
    "shoe": F("2a211c"), "hair": F("5a2a16"), "crew": F("d8434a"), "patch": ("ffd23c", "Paint"), "leather": F("17141a"),
    "skin": ("d99a6c", "Skin"), "skin2": ("b57449", "Skin"), "lip": ("a5604c", "Skin"),
    # the hero's muscle arm, wearing nothing but skin
    "body": ("d99a6c", "Skin"), "dark": ("c4855a", "Skin"), "ink": ("251a1c", "Suit"),
    "arc": ("b57449", "Skin"), "blue": ("b57449", "Skin"), "ice": ("b57449", "Skin"), "core": ("b57449", "Skin"),
})
swap("boot('dark' if not C else 'navy',", "boot('dark' if not C else 'shoe',")
swap("  orb('silver',(s*9.7,-1.75,164.9),(.53,.52,.55))\n", "")
# Bare arms, taped hands, no hood, pack or drawstrings.
swap(" arm('08 • Upper arm','UpperArm')\n if C:", " arm('08 • Upper arm','UpperArm')\n if False:")
swap(" L('seal' if not C else 'denim',[(114,32", " L('skin',[(114,32")
swap(" arm('10 • Vambrace','ForeArm')\n if C:", " arm('10 • Vambrace','ForeArm')\n if False:")
swap("  L('ink',[(94.7,35,-4,4.78,4.9)", "  L('tape',[(94.7,35,-4,4.78,4.9)")
swap("  L('iron' if A else 'blade',[(96,35", "  L('tape',[(96,35")
swap("  F('gun',[(32.8,-9,96)", "  F('tape',[(32.8,-9,96)")
swap("  T('ink',[(31.7,-6,117,.13)", "  0 and T('ink',[(31.7,-6,117,.13)")
swap("  T('ink',[(18,-9.5,141,.15)", "  0 and T('ink',[(18,-9.5,141,.15)")
swap(" hand='skin' if C else 'dark'", " hand='tape'")
swap("T('skin' if C or (P and k==2) else", "T('tape' if k==0 else 'skin' if C or (P and k==2) else")
swap("loft('dark' if not C else 'navy',[(130,0,.4,15,10.15)", "loft('indigo',[(130,0,.4,15,10.15)")
for gone in (" loft('navy',[(146,0,4,11,9)", " loft('indigo',[(151,0,0,12,10),(156", " loft('navy',[(110,0,14,12,6)", " loft('denim',[(113,0,21,11,2)",
             "  T('milk',[(3,-10.35,153,.24)", "  T('silver',[(7,-11,108,.23)", "  T('navy',[(12,-12,122,1.7)", "  T('milk',[(8,-13,115,.41)"):
    pad = gone[:len(gone) - len(gone.lstrip())]
    swap(gone, pad + "0 and " + gone.lstrip())

swap(" curls(A)\n", " headwear()\n")
swap("def face():", '''def headwear():
 assign('01 • Headwear','Head')
 orb('skin',(0,1.1,174.6),(9.35,10.35,9.9),20,10)
 # ink creases at the back of a neck this thick
 for z in(160.5,163.6):pipe('skin2',[(7.4*sin(a)*1.05,-1+8.6*cos(a)*1.05,z,.34) for a in(-.9,-.45,0,.45,.9)],steps=2)
 # full beard: a slab along the jaw with a forked point, moustache on top
 loft('hair',[(149.6,0,-10.6,1.2,1),(152,0,-9.6,3.4,2.6),(155,0,-7.6,6.2,5),(158.6,0,-5,8.2,7.9),(162,0,-2.6,9.7,9.9),(165.4,0,-1.2,9.85,9.4)],22,.9,2)
 orb('skin',(0,-9.6,164.6),(4.4,3,2.6),12,8)
 for s in[-1,1]:
  pipe('hair',[(s*.3,-12.7,164.4,.95),(s*2.4,-12.4,164.1,1.35),(s*4.6,-10.9,162.4,1.1),(s*5.8,-9.3,159.6,.5)],n=8,steps=3)
  pipe('hair',[(s*2.6,-10.6,154,1.5),(s*3,-11.6,150.6,1.2),(s*2.2,-12.2,147.4,.2)],n=8,steps=3)
  pipe('hair',[(s*1.2,-10.8,172.4,.5),(s*4.6,-9.9,173.1,1.05),(s*7.6,-7.2,172,.4)],n=8,steps=3)
  pipe('hair',[(s*9.3,-2.4,171.4,.5),(s*9.6,-2.2,167.4,1.0),(s*9.5,-2.8,163,.9)],n=8,steps=2)
 pipe('skin2',[(-3.2,-9.9,177.2,.1),(-4.6,-9.4,173.4,.34),(-5.6,-8.8,168,.3),(-6,-8.4,165.6,.1)],steps=2)
 orb('patch',(9.7,-1.4,163.6),(.75,.75,.9),10,6)
def face():''')
job.before("# Construct", '''
def ease(t):
 t=max(0,min(1,t));return t*t*(3-2*t)
def gut(p):
 x,y,z=p
 k=ease((z-.98)/.14)*ease((1.40-z)/.2)
 return (x*(1+.10*k),y*(1+(.42 if y<0 else .1)*k),z)
for n_,(vs,*_) in batch.items():
 if not any(w in n_ for w in('arm','Elbow','Vambrace','Palm','Finger','Index','Middle','Ring','Little','Thumb')):vs[:]=[gut(v) for v in vs]
assign('20 • Vest trim','Spine2')
for s in[-1,1]:
 L,F,T,E=local(s)
 # stand-up lapel, crew-coloured, and a row of studs down the opening
 T('crew',[(6.2,-10.4,152.6,1.2),(7.4,-13.4,147,1.5),(7,-14.6,138,1.35),(6.6,-15.8,126,1.1)],n=8,steps=4)
 T('crew',[(6.2,-10.4,152.6,1.2),(8.4,-3,155.2,1.6),(7,5,155.6,1.6),(0,9.4,154.6,1.6)],n=8,steps=4)
 for z in(121,128,135,142):orb('patch',(s*11.6,-14.6-.5*(z<130),z),(.85,.6,.85),10,6)
assign('21 • Vest back','Spine2')
loft('denim',[(107,0,9,17.4,4.6),(118,0,9.4,18.4,4.8),(134,0,8.6,19.6,5),(146,0,7.6,19,4.6),(152,0,6.4,13.6,4),(155,0,6,9.4,3)],22,.7,2)
assign('21 • Back patch','Spine2')
loft('crew',[(128,0,13.4,1,1),(129.5,0,13.4,6,1.6),(138,0,13.2,10.4,1.9),(146.5,0,12.4,6,1.6),(148,0,12.4,1,1)],20,1)
for s in[-1,1]:
 pipe('patch',[(s*5.6,15.4,132.6,.9),(-s*5,15.2,143.6,.9)],n=8)
 orb('patch',(-s*5.4,15,144.2),(1.9,1,1.9),10,6);orb('patch',(s*6,15.2,132),(1.9,1,1.9),10,6)
assign('22 • Belt','Hips')
loft('leather',[(103.4,0,-.4,18,13.4),(104.2,0,-.4,18.9,14.6),(108.4,0,-.4,18.9,14.8),(109.2,0,-.4,18,13.8)],26,.92)
orb('patch',(0,-15.4,106.3),(4.3,1.4,3.1),16,8);orb('crew',(0,-16.5,106.3),(2.4,.8,1.7),12,6)
''')
job.before("# Construct", '''bone('GunHand',(-34.6,-5,94.5),(-34.6,-15,94.5),'Hand.R')
bone('GunHolster',(-23.5,-1,100.5),(-23.5,-1,90.5),'Hips')
''')
swap("O.object.mode_set(mode='OBJECT')\nrig.show_in_front=False","arm.edit_bones['GunHand'].align_roll(V((0,0,1)))\narm.edit_bones['GunHolster'].align_roll(V((0,-1,0)))\nO.object.mode_set(mode='OBJECT')\nrig.show_in_front=False")
anims.add(job, anims.ROBBER)
job.physique(torso=(1.3, 1.24), neck=1.32, upper=1.72, fore=1.7, hand=1.42, leg=1.16, scale=1.04)
job.run("robber_heavy")
