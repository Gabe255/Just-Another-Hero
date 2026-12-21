"""The Director: blank white featureless head, black suit, white gloves, tall top hat, ink powers.
Built on the approved Civilian body (shared 52-bone rig + two coat-tail chains).
Run from repo root:
  blender -b -t 4 --python blender/supporting/director.py -- export front three side back face
Reads the locked blender/pair/build.py as text and applies asserted edits; never writes it.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch

job = Patch("TheDirector")
swap = job.swap
swap("C=model=='Civilian'", "C=True")

# skin -> porcelain white (head, neck, hands read as gloves); suit and trousers ink black; shirt white.
job.palette({
    "skin": ("f1efe9", "Skin"), "skin2": ("d9d5cc", "Skin"), "lip": ("d9d5cc", "Skin"),
    "denim": ("16161b", "Fabric"), "navy": ("0f0f13", "Fabric"), "indigo": ("eeece6", "Fabric"),
    "cloth": ("17171c", "Fabric"), "fold": ("202026", "Fabric"), "tape": ("0e0e12", "Fabric"),
    "silver": ("16161b", "Fabric"), "hair": ("0b0b0e", "Fabric"),
    "coat": ("121216", "Fabric"), "lining": ("e9e6df", "Fabric"), "band": ("ece9e2", "Fabric"), "polish": ("141418", "Metal"), "satin": ("2e2e37", "Metal"),
})

# No backpack: body, pocket, straps and buckles go.
for line in [
    " loft('navy',[(110,0,14,12,6),(114,0,15,15,7),(139,0,15,15,7),(149,0,14,9,5)],20,.6,2)\n",
    " loft('denim',[(113,0,21,11,2),(129,0,21,11,3),(132,0,20,8,3)],16,.62)\n",
    "  T('navy',[(12,-12,122,1.7),(12,-13.6,139,2.02),(13,-10,150.1,1.8),(13,0,154,2.34),(12,10,151,2.24),(10,12,123,1.52)],n=10,steps=4)\n",
    "  F('gun',[(9.7,-15.22,132),(14.3,-15.2,132),(14.3,-15.44,135.6),(9.8,-15.31,135.6)],(0,2,0))\n",
    "  F('navy',[(10.2,-15.7,132.52),(13.8,-15.7,132.52),(13.8,-15.7,135),(10.2,-15.7,135)],(0,2,0))\n",
    "  T('milk',[(8,-13,115,.41),(18,-11,123,.49)])\n",
]:
    swap(line, "")
# Formal trousers: drop the cargo pocket flaps and button (crease seams stay).
_src=job.src.split("\n")
_i=next(i for i,l in enumerate(_src) if "Cargo pockets'" in l)
for _l in _src[_i+3:_i+8]:
    swap(_l+"\n","")
# No hoodie drawstrings on the shirt.
swap("  T('milk',[(3,-10.35,153,.24),(4.1,-12.5,145,.36),(4,-12.84,137,.34)],steps=3)\n","")
# Hood collar -> open stand collar (rebuilt below with the tails).
swap(" loft('navy',[(146,0,4,11,9),(151,0,5,16,13),(157,0,5,14,12),(159,0,5,12,10)],20,.91,2)\n","")
# Tailored jacket replaces the Civilian zip jacket: side panels and zip trim go, sleeves slim down.
swap("  L('denim',[(106,13,0,6,9),(109,13,0,6.8,12),(118,13,0,7.5,12.7),(134,14,0,8.25,13.4),(143,14,.43,9,14),(150,13,1,9.4,11),(154,11,0,5,7)],20,.74,2)\n","")
swap("  T('silver',[(7,-11,108,.23),(6,-12,120,.24),(5,-13,141,.26),(5,-9,153,.28)],steps=2)\n","")
swap(" loft('milk',[(105,0,0,17.62,11.6),(109,0,0,18.7,12),(112,0,0,17.6,11.2)])"," loft('tape',[(105,0,0,17.62,11.6),(109,0,0,18.4,11.9),(112,0,0,17.6,11.2)])")
swap("(117,31,1,6.7,7.4),(121,30,1,8,8.4),(125,30,1,7.5,8),(134,27,0,8.5,9),(143,23,0,9.3,10),(149,21,1,8.4,9.8),(152,19,1,4.8,6)",
     "(117,31,1,5.9,6.3),(121,30,1,6.5,6.8),(125,30,1,6.5,6.8),(134,27,0,7.1,7.5),(143,23,0,8,8.4),(149,21,1,7.7,8.6),(152,19,1,4.8,6)")
swap("(97,35,-4,4.67,5),(102,35,-3,6.3,6.3),(108,34,-1,7.2,7.25),(112,33,-.4,7.7,8.1),(115,32,0,7,7.8),(118,31,0,8.8,8.1),(122,31,0,7.8,8)],16,.89,2,fx=lambda x,y,z,a,i:(x,y,z+1.2*sin(i*.66+a)))",
     "(97,35,-4,4.4,4.7),(102,35,-3,5.3,5.4),(108,34,-1,5.8,5.9),(112,33,-.4,6.1,6.3),(115,32,0,6,6.4),(118,31,0,6.5,6.5),(122,31,0,6.2,6.4)],16,.89,2)")
swap("  L('tape',[(96,35,-4,4.7,5),(101,35,-3,5.31,5.43)])","  L('indigo',[(95.4,35,-4.1,4.25,4.55),(98.4,35,-3.8,4.6,4.85)])")
# Chest base under the shirt is white too (it showed through the V).
swap("loft('dark' if not C else 'navy',[(130,0,.4,15,10.15)","loft('dark' if not C else 'indigo',[(130,0,.4,15,10.15)")
# Black formal shoes instead of white-soled sneakers.
swap("boot('dark' if not C else 'navy',", "boot('dark' if not C else 'polish',")
swap("'milk' if C else 'arc'", "'tape' if C else 'arc'", 3)
swap("'milk' if C else 'blue'", "'tape' if C else 'blue'")
swap("boot('body' if P else 'milk',", "boot('body' if P else 'ink',")
swap("F('heel' if P else 'indigo',", "F('heel' if P else 'ink',")

# Featureless head + top hat replace the face.
swap("if not P:face()", "if not P:blank()")
swap("def face():", '''def blank():
 assign('02 • Blank head','Head')
 # same skull as the cast, no features: smooth porcelain oval
 loft('skin',[(158.6,0,-4.6,3.4,4.4),(159.8,0,-3.6,6.1,6.8),(163,0,-1,8.3,9.9),(168,0,-.1,9,10.3),(173,0,.2,9.2,10.2),(179,0,0,8.6,9.1),(182,0,0,5.2,6.1),(183.2,0,0,1,1.2)],24,.9,3)
 assign('01 • Top hat','Head')
 lift=lambda x,y,z,a,j:(x,y,z+1.1*sin(a)**2)
 loft('coat',[(176.4,0,.3,15.6,16.8),(176.9,0,.3,16,17.2),(177.6,0,.3,15.6,16.8)],32,.94,1,fx=lift)
 loft('coat',[(176.8,0,.3,9.9,10.9),(178,0,.3,9.8,10.8),(188,0,.3,10.1,11.1),(200,0,.3,10.9,11.9),(201.3,0,.3,10.5,11.5),(201.8,0,.3,8,8.8),(202,0,.3,1.2,1.3)],32,.94,2)
 loft('band',[(177.7,0,.3,10.05,11.05),(181,0,.3,10.1,11.1)],32,.94)
def face():''')

# Black necktie on the white shirt.
job.before("# shoulder shells and arms", '''assign('07 • Tie','Spine2')
plate('tape',[(-1.4,-12.4,151),(1.4,-12.4,151),(1.1,-12.5,148),(-1.1,-12.5,148)],(0,.8,0),.1)
plate('tape',[(-1.1,-12.6,148),(1.1,-12.6,148),(2.5,-12.7,124),(0,-12.8,121.5),(-2.5,-12.7,124)],(0,.6,0),.08)
''')

# Tailcoat tails on their own bones, with ink dripping from the hems.
job.before("# Construct, preserve named parts in source and bind", '''
for s in (-1,1):
 bone('CoatTail1'+side(s),(s*9,10,108),(s*11,13,84),'Hips')
 bone('CoatTail2'+side(s),(s*11,13,84),(s*12,15,60),'CoatTail1'+side(s))
def ease(t):
 t=min(1,max(0,t));return t*t*(3-2*t)
def shell(mat,rows,a0=0,a1=0,thick=.55,n=22,p=.9):
 rings=[];front=[];back=[]
 for row in curve(rows,2):
  z,cy,W,D=row[:4]
  b0,b1=row[4:6] if len(row)>4 else (a0,a1)
  outer=[];inner=[]
  for i in range(n+1):
   a=radians(b0+(b1-b0)*i/n)
   for ring,o in ((outer,0),(inner,thick)):
    ring.append(((W-o)*powr(sin(a),p),cy-(D-o)*powr(cos(a),p),z))
  rings.append(outer+inner[::-1])
  front.append(outer[0]);back.append(outer[-1])
 skin(mat,rings)
 return front,back,[r[:n+1] for r in rings]
def trim(path,r=.3):pipe('lining',[(*p,r) for p in path],n=6)
def coatw(v):
 x,y,z=v
 if z<112:t=ease((z-100)/12);w={'Hips':1-t,'Spine':t}
 elif z<130:t=ease((z-112)/18);w={'Spine':1-t,'Spine1':t}
 else:t=ease((z-130)/14);w={'Spine1':1-t,'Spine2':t}
 k=ease((abs(x)-15)/7)*ease((z-136)/8)
 if k>0:
  w={b:f*(1-k) for b,f in w.items()}
  w['Shoulder'+side(x)]=k
 return w
assign('20 • Tailored jacket',coatw)
J=[(109,0,18.8,13.0,16),(116,0,18.6,13.2,5),(122,0,18.8,13.3,5),(128,-.2,19.6,13.5,13),(136,-.2,21,13.6,25),(143,0,22.8,13.6,31),(148,.4,22.6,12.6,35),(152,.6,19.4,11.4,39),(155,.9,13.6,10,42)]
shell('denim',[(z,c,w,d,o,360-o) for z,c,w,d,o in J],n=40,thick=.5)
def jr(z):
 for (z0,*r0),(z1,*r1) in zip(J,J[1:]):
  if z0<=z<=z1:t=(z-z0)/(z1-z0);return [u+(v-u)*t for u,v in zip(r0,r1)]
assign('20 • Lapels','Spine2')
for s in (-1,1):
 rows=[]
 for z,lw in [(123,.6),(130,8),(138,13),(145.5,17),(148,8),(150,13),(153.5,5)]:
  c,w,d,o=jr(z)
  a0,a1=(o-.5,o+lw) if s>0 else (360-o-lw,360-o+.5)
  rows.append((z,c,w+.38,d+.38,a0,a1))
 shell('satin',rows,thick=.4,n=8)
orb('satin',(0,-13.45,118.8),(.75,.45,.75),10,6)
assign('07 • Coat collar','Spine2')
shell('navy',[(146.5,.4,13.4,12),(150.5,1,12.8,11.4),(155,1.5,11.2,10.4),(158.6,2,10.2,9.6)],52,308,.5,20)
tail=[(62,4,20.2,14.6,150,176),(72,3.4,20.2,14.4,147,176.5),(84,2.5,19.8,14,141,177),(96,1.8,19,13.8,132,177.5),(106,1.3,18.6,13.4,124,178),(113,1.2,18.6,13.3,118,178)]
for s in (-1,1):
 def tailw(v,s=s):
  u=(113-v[2])/51
  if u<.22:a=ease(u/.22);return {'Hips':1-a,'CoatTail1'+side(s):a}
  c=ease((u-.38)/.5);return {'CoatTail1'+side(s):1-c,'CoatTail2'+side(s):c}
 assign('21 • Coat tail'+side(s),tailw)
 f,b_,rings=shell('coat',[r if s>0 else (*r[:4],360-r[5],360-r[4]) for r in tail])
 trim(f);trim(b_);trim(rings[0],.34)
 for k,(x,y,z) in enumerate(rings[0][2:-1:4]):
  L=3.2+1.6*((k*7)%3)
  pipe('ink',[(x,y+.3,z+.4,.62),(x,y+.4,z-L*.5,.42),(x,y+.4,z-L,.2)],n=7,steps=1)
  orb('ink',(x,y+.4,z-L-.5),(.55,.55,.75),8,5)
''')
# Tall lean silhouette (approved direction): narrow torso/arms, slim trouser legs; head and hat untouched.
job.before("# Construct, preserve named parts in source and bind", '''
def lean(p):
 x,y,z=p
 k=ease((1.56-z)/.08)
 x*=1-.12*k;y*=1-.05*k
 kl=ease((1.0-z)/.12)*ease((z-.25)/.05)
 c=.105 if x>0 else -.105
 return (c+(x-c)*(1-.2*kl),y*(1-.14*kl),z)
for vs,*_ in batch.values():vs[:]=[lean(v) for v in vs]
for k_,(h,t,par) in list(bones.items()):bones[k_]=(V(lean(h)),V(lean(t)),par)
''')
import anims
anims.add(job, anims.DIRECTOR)
job.run("director_from_pair")
