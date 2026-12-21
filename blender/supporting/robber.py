"""Street robbers: three outfits on the approved Civilian body (shared rig, weights, hands, face).
Run from repo root:
  blender -b -t 4 --python blender/supporting/robber.py -- Olive export front three side back face
Variants: Olive (hoodie, beanie, bandana), Bomber (burgundy bomber, cap), Track (navy track jacket, ski mask).
Reads the locked blender/pair/build.py as text and applies asserted edits; never writes it.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch

variant = sys.argv.pop(sys.argv.index('--') + 1)
job = Patch("Robber" + variant)
swap = job.swap
swap("C=model=='Civilian'", "C=True")

# Civilian roles: denim = jacket shell + sleeves, navy = hood/collar + flaps, indigo = layer under,
# cloth/fold/tape/seal/dark = trousers, shoe = sneakers (split off navy so tops don't recolour shoes).
base = {"cloth": ("2b2b30", "Fabric"), "fold": ("37373d", "Fabric"), "tape": ("1f1f24", "Fabric"),
        "shoe": ("2a2a2e", "Fabric"), "mask": ("16161a", "Fabric"), "hair": ("1a1412", "Fabric")}
looks = {
    "Olive": {"denim": ("5d6236", "Fabric"), "navy": ("4a4f2a", "Fabric"), "indigo": ("6a6f3e", "Fabric"),
              "skin": ("c8946c", "Skin"), "skin2": ("a8704f", "Skin"), "lip": ("9a5a48", "Skin")},
    "Bomber": {"denim": ("6b1d28", "Fabric"), "navy": ("4a1219", "Fabric"), "indigo": ("8b8b90", "Fabric"),
               "cloth": ("2c3347", "Fabric"), "fold": ("39415a", "Fabric"), "shoe": ("e6e3dc", "Fabric"),
               "skin": ("7c4a33", "Skin"), "skin2": ("5f3424", "Skin"), "lip": ("5a2e24", "Skin")},
    "Track": {"denim": ("1f2c52", "Fabric"), "navy": ("172040", "Fabric"), "indigo": ("1a1a1e", "Fabric"),
              "cloth": ("1d1d22", "Fabric"), "fold": ("2a2a30", "Fabric"),
              "skin": ("e0b896", "Skin"), "skin2": ("c18f6e", "Skin"), "lip": ("b07662", "Skin")},
}[variant]
job.palette({**base, **looks})
swap("boot('dark' if not C else 'navy',", "boot('dark' if not C else 'shoe',")

# No earrings; headwear replaces the coils.
swap("  orb('silver',(s*9.7,-1.75,164.9),(.53,.52,.55))\n", "")
swap(" curls(A)\n", " headwear()\n")
gear = '''def headwear():
 v=VARIANT
 assign('01 • Headwear','Head')
 # short fade under any hat: the side/back ring of the coils, scaled down
 for j in range(11):
  a=1.3+3.68*j/10
  orb('hair',(sin(a)*8.75,-cos(a)*8.85,171.2+1.5*cos(a)),(1.9,1.8,2.6),10,6,sin(a)*.5)
 back=lambda x,y,z:(x,y,z-3.6*max(0,y)/11*max(0,(176-z)/3))
 if v in('Olive','Track'):
  # knit beanie with folded cuff, dropped at the nape
  loft('mask',[(173.9,0,.45,9.95,11.05),(177,0,.4,9.85,10.85),(180,0,.35,9.15,9.95),(183,0,.3,7.3,7.9),(185.2,0,.3,4.2,4.6),(186.2,0,.3,1.1,1.2)],22,.9,2,fx=lambda x,y,z,a,j:back(x,y,z))
  loft('mask',[(173.5,0,.5,10.3,11.4),(176.4,0,.45,10.25,11.3)],22,.9,fx=lambda x,y,z,a,j:back(x,y,z))
  for k in range(14):
   a=2*pi*k/14
   pipe('seal',[(9.9*sin(a)*1.02,.4-10.9*cos(a)*1.02,176.6,.18),(8.6*sin(a),.35-9.4*cos(a),181.5,.16)])
 if v in('Olive','Track'):
  # lower-face cover over the nose bridge, knotted behind
  c='denim' if v=='Olive' else 'mask'
  loft(c,[(156.8,0,-4.8,4.6,5.8),(158.8,0,-3.8,7.2,7.9),(162.5,0,-1.3,9.25,10.85),(165.3,0,-1,9.55,12.55),(167.4,0,-.3,9.55,11.75)],22,.9,2)
  orb(c,(0,10.6,164.8),(1.6,1.2,1.4))
  for s in[-1,1]:pipe(c,[(s*.6,10.8,164.5,.7),(s*1.6,11.6,161,.55),(s*1.9,11.4,158.2,.25)])
 if v=='Bomber':
  # six-panel cap with a curved brim
  loft('mask',[(173.6,0,.6,10.05,11.15),(177,0,.5,9.9,10.9),(180.5,0,.4,8.9,9.6),(183,0,.4,6.6,7.1),(184.6,0,.4,2.4,2.6)],22,.9,2,fx=lambda x,y,z,a,j:back(x,y,z))
  for k in range(6):
   a=2*pi*k/6
   pipe('seal',[(10.05*sin(a),.6-11.15*cos(a),173.8,.12),(6.6*sin(a),.4-7.1*cos(a),183,.12),(0,.4,184.7,.12)],steps=2)
  orb('mask',(0,.4,184.8),(1,1,.6))
  brim=[(-9.2,-6.5),(-8.6,-11.8),(-5.6,-15.6),(0,-17),(5.6,-15.6),(8.6,-11.8),(9.2,-6.5),(0,-10.6)]
  plate('mask',[(x,y,174.4-.9*max(0,-y-9)/8+.35*abs(x)/9) for x,y in brim],(0,0,.55),.1)
def face():'''
swap("def face():", gear.replace("VARIANT", repr(variant)))

if variant == "Track":
    # white racing stripes down each sleeve and shoulder
    job.before("# Construct", '''for s in[-1,1]:
 assign('08 • Track stripe'+side(s),soft('UpperArm'+side(s),'Shoulder'+side(s),146,10))
 pipe('milk',[(s*10,1,155,.32),(s*17,1,156.3,.34),(s*24.3,.6,153,.36),(s*30.8,.6,145.3,.36),(s*36.2,.8,134,.36),(s*38.3,1,124,.34),(s*40.2,1,117.5,.32)],steps=2)
 assign('09 • Track stripe low'+side(s),soft('ForeArm'+side(s),'UpperArm'+side(s),120,9))
 pipe('milk',[(s*40.6,1,115,.32),(s*41.9,0,108,.32),(s*41.9,-.3,102,.3),(s*40.3,-.5,97.5,.28)],steps=2)
''')
import anims
# Pistol is a separate prop (game/assets/supporting/Pistol.glb). The rig carries two attach bones:
# GunHand (in the right fist) and GunHolster (right hip). Parent the prop to either with a BoneAttachment3D.
job.palette({"leather": ("2a1c15", "Fabric")})
job.before("# Construct", '''bone('GunHand',(-34.6,-5,94.5),(-34.6,-15,94.5),'Hand.R')
bone('GunHolster',(-23.5,-1,100.5),(-23.5,-1,90.5),'Hips')
assign('22 • Holster','Hips')
plate('leather',[(-25.4,-5.3,99.6),(-25.4,.9,99.6),(-25.4,.9,88.2),(-25.4,-1.4,84.4),(-25.4,-5.3,85.4)],(3.8,0,0),.12)
plate('leather',[(-22.6,-3.6,98.6),(-22.6,-.4,98.6),(-21.4,-.4,106.4),(-21.4,-3.6,106.4)],(1.2,0,0),.1)
''')
# Bone axes for the prop: Y along the barrel, Z out of the slide top.
swap("O.object.mode_set(mode='OBJECT')\nrig.show_in_front=False","arm.edit_bones['GunHand'].align_roll(V((0,0,1)))\narm.edit_bones['GunHolster'].align_roll(V((0,-1,0)))\nO.object.mode_set(mode='OBJECT')\nrig.show_in_front=False")
anims.add(job, anims.ROBBER)
job.run("robber_" + variant)
