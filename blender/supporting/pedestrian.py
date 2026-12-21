"""Street pedestrians: five ordinary residents on the approved Civilian body (shared rig, weights, hands, face).
Run from repo root:
  blender -b -t 4 --python blender/supporting/pedestrian.py -- Commuter export front three side back face
Variants: Commuter, Elder (heavier, flat cap), Jogger, Student (cap), Kid (child proportions).
Reads the locked blender/pair/build.py as text and applies asserted edits; never writes it.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims

variant = sys.argv.pop(sys.argv.index('--') + 1)
job = Patch("Ped" + variant)
swap = job.swap
swap("C=model=='Civilian'", "C=True")

F = lambda h: (h, "Fabric")
S = lambda a, b, c: {"skin": (a, "Skin"), "skin2": (b, "Skin"), "lip": (c, "Skin")}
# denim = jacket, navy = hood/collar, indigo = under layer, cloth/fold/tape = trousers, shoe, hair, cap.
looks = {
    "Commuter": dict(denim=F("6b6f78"), navy=F("4a4e57"), indigo=F("d8d4c8"), cloth=F("8a7a5c"), fold=F("9a8a6a"),
                     tape=F("6e6248"), shoe=F("4a3426"), hair=F("1a1412"), **S("8d5a3b", "6e4229", "6a3a2c")),
    "Elder": dict(denim=F("7a5a3c"), navy=F("5e4630"), indigo=F("9aa2a8"), cloth=F("3c3f46"), fold=F("4a4d55"),
                  tape=F("2e3036"), shoe=F("2a201a"), hair=F("bdbcb6"), cap=F("5a5246"), **S("e8c4a8", "cfa588", "b8807a")),
    "Jogger": dict(denim=F("1e8c86"), navy=F("156660"), indigo=F("f0efe8"), cloth=F("1c1c20"), fold=F("26262b"),
                   tape=F("141417"), shoe=F("f0f0f0"), hair=F("120e0c"), **S("5a3424", "432419", "40221a")),
    "Student": dict(denim=F("e0a82e"), navy=F("b8841c"), indigo=F("2a2a30"), cloth=F("3d5a86"), fold=F("4a6a98"),
                    tape=F("2e4568"), shoe=F("d84a3a"), hair=F("3a2618"), cap=F("2c3a5c"), **S("d8a882", "bb8865", "a8665a")),
    "Kid": dict(denim=F("c8382e"), navy=F("9e2820"), indigo=F("e8e4da"), cloth=F("3d5a86"), fold=F("4a6a98"),
                tape=F("2e4568"), shoe=F("f2f2f2"), hair=F("1a1412"), **S("a8704f", "8a5639", "7a4436")),
}[variant]
job.palette(looks)
swap("boot('dark' if not C else 'navy',", "boot('dark' if not C else 'shoe',")
swap("  orb('silver',(s*9.7,-1.75,164.9),(.53,.52,.55))\n", "")
if variant in ("Jogger", "Kid", "Elder"):  # plain trousers: drop the cargo pocket flaps and button
    _src = job.src.split("\n")
    _i = next(i for i, l in enumerate(_src) if "Cargo pockets'" in l)
    for _l in _src[_i + 3:_i + 8]:
        swap(_l + "\n", "")

if variant != "Kid":  # the kid keeps the Civilian coils
    swap(" curls(A)\n", " headwear()\n")
    gear = '''def headwear():
 v=VARIANT
 assign('01 • Hair','Head')
 for j in range(11):
  a=1.3+3.68*j/10
  orb('hair',(sin(a)*8.75,-cos(a)*8.85,171.2+1.5*cos(a)),(1.9,1.8,2.6),10,6,sin(a)*.5)
 back=lambda x,y,z:(x,y,z-3.6*max(0,y)/11*max(0,(176-z)/3))
 # short crop over the scalp (hats sit on the fade instead)
 if v not in('Student','Elder'):loft('hair',[(172.8,0,.5,9.75,10.85),(176.5,0,.45,9.75,10.8),(180,0,.4,9.05,9.85),(182.8,0,.35,7.1,7.7),(184.6,0,.3,3.6,3.9),(185.3,0,.3,.8,.9)],22,.9,2,fx=lambda x,y,z,a,j:back(x,y,z))
 if v=='Student':
  loft('cap',[(173.6,0,.6,10.05,11.15),(177,0,.5,9.9,10.9),(180.5,0,.4,8.9,9.6),(183,0,.4,6.6,7.1),(184.6,0,.4,2.4,2.6)],22,.9,2,fx=lambda x,y,z,a,j:back(x,y,z))
  orb('cap',(0,.4,184.8),(1,1,.6))
  brim=[(-9.2,-6.5),(-8.6,-11.8),(-5.6,-15.6),(0,-17),(5.6,-15.6),(8.6,-11.8),(9.2,-6.5),(0,-10.6)]
  plate('cap',[(x,y,174.4-.9*max(0,-y-9)/8+.35*abs(x)/9) for x,y in brim],(0,0,.55),.1)
 if v=='Elder':
  # flat cap: low crown pulled forward over a short peak
  loft('cap',[(175,0,.4,10.2,11.3),(177.6,0,-.6,10.5,11.9),(179.6,0,-1.4,9.9,11.8),(181,0,-1.6,7.6,9.4),(181.6,0,-1.6,3,3.6)],22,.9,2)
  brim=[(-8.6,-7.5),(-7.6,-12),(-4,-14.4),(0,-15),(4,-14.4),(7.6,-12),(8.6,-7.5),(0,-10)]
  plate('cap',[(x,y,175.6-.5*max(0,-y-9)/6) for x,y in brim],(0,0,.5),.1)
def face():'''
    swap("def face():", gear.replace("VARIANT", repr(variant)))

shape = {
    # heavier, slightly shorter build: belly and torso width
    "Elder": '''def shape(p):
 x,y,z=p
 k=ease((z-.92)/.1)*ease((1.34-z)/.14)
 x*=1+.09*k
 if y<0:y*=1+.3*k
 return (x*.99,y,z*.96)''',
    # child: head enlarged about the neck, whole body scaled down (~1.15 m)
    "Kid": '''def shape(p):
 x,y,z=p
 k=ease((z-1.46)/.06);s=1+.24*k
 x,y,z=x*s,y*s,1.49+(z-1.49)*s
 return (x*.66,y*.66,z*.62)''',
    # runner: leaner trunk and legs
    "Jogger": '''def shape(p):
 x,y,z=p
 kl=ease((1.0-z)/.12)*ease((z-.25)/.05)
 c=.105 if x>0 else -.105
 k=ease((1.56-z)/.08)
 x*=1-.06*k
 return (c+(x-c)*(1-.12*kl),y*(1-.08*kl),z)''',
}.get(variant)
if shape:
    job.before("# Construct", "def ease(t):\n t=max(0,min(1,t));return t*t*(3-2*t)\n" + shape + '''
for vs,*_ in batch.values():vs[:]=[shape(v) for v in vs]
for k_,(h,t,par) in list(bones.items()):bones[k_]=(V(shape(h)),V(shape(t)),par)
''')
anims.add(job, anims.PEDESTRIAN)
if variant == "Kid":  # kids are never hurt and never fight: no Hit, Punch or Kick clips on the child rig
    job.before(anims.ANCHOR, "for _n in ('Hit','Punch','Kick'):b.data.actions.remove(b.data.actions[_n])\n")
job.run("ped_" + variant)
