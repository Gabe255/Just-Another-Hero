"""Wardrobe: street people whose clothes have their own cut, on the shared rig, hands and face.
Run from repo root:
  blender -b -t 4 --python blender/supporting/outfits.py -- Suit export front three back
Outfits: Suit Dress Puffer Sport Overalls Crop Tourist (crowd), Boss Punk (street crews), Jordan (keeps the curls and earrings).
Reads the locked blender/pair/build.py as text and applies asserted edits; never writes it.
Garment names match the other street people (denim = top, navy = trim, indigo = under, cloth = bottoms), so the game recolours them the same way.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "blender/supporting"))
from pair_patch import Patch
import anims, kit

v = sys.argv.pop(sys.argv.index('--') + 1)
crook = v in ("Boss", "Punk")
fem = v in ("Dress", "Crop")
job = Patch(("Robber" if crook else "Ped") + v)
swap = job.swap
swap("C=model=='Civilian'", "C=True")
F = lambda h: (h, "Fabric")
S = lambda a, b, c: {"skin": (a, "Skin"), "skin2": (b, "Skin"), "lip": (c, "Skin")}
looks = {
    "Suit": dict(denim=F("33415f"), navy=F("26314a"), indigo=F("f2f0ea"), crew=F("c9493f"), cloth=F("2c3852"), fold=F("222c42"), shoe=F("3a2219"), hair=F("1a1412"), **S("8d5a3b", "6e4229", "6a3a2c")),
    "Dress": dict(denim=F("e0564c"), navy=F("fbf4e2"), indigo=F("e0564c"), crew=F("fbf4e2"), cloth=F("e0564c"), fold=F("b8433b"), shoe=F("fbf4e2"), hair=F("2b1a12"), **S("c68a5e", "a66f47", "b04a44")),
    "Puffer": dict(denim=F("e0a33a"), navy=F("2c2f3a"), indigo=F("2c2f3a"), crew=F("2c2f3a"), cloth=F("38425e"), fold=F("2a3248"), shoe=F("6b4a2c"), hair=F("120c0a"), **S("e8b48c", "c98f68", "b0705a")),
    "Sport": dict(denim=F("2f7fa3"), navy=F("ffffff"), indigo=F("2f7fa3"), crew=F("ffffff"), cloth=F("1f2433"), fold=F("161a26"), shoe=F("d8434a"), hair=F("0e0a08"), **S("5a3424", "432419", "40221a")),
    "Overalls": dict(denim=F("e6c04a"), navy=F("d9d3c4"), indigo=F("e6c04a"), crew=F("d9d3c4"), cloth=F("3d5a86"), fold=F("2e4568"), shoe=F("5a3a22"), hair=F("5a3a1e"), **S("d8a882", "bb8865", "a8665a")),
    "Crop": dict(denim=F("8a4fa8"), navy=F("f4e4c1"), indigo=F("1c1c22"), crew=F("f4e4c1"), cloth=F("5d7fb0"), fold=F("48658f"), shoe=F("f4f4f8"), hair=F("1a1412"), **S("a8704f", "8a5639", "a04a48")),
    "Tourist": dict(denim=F("2ba7a5"), navy=F("ffd23c"), indigo=F("fbf4e2"), crew=F("ff7a5c"), cloth=F("d9c7a0"), fold=F("bba880"), shoe=F("7a5230"), hair=F("5a3a1e"), **S("e8c4a8", "cfa588", "b8807a")),
    "Jordan": dict(denim=F("1d2747"), navy=F("e8742f"), indigo=F("f7f4ec"), crew=F("f4ead2"), cloth=F("93abc9"), fold=F("748cab"), shoe=F("f7f7fa"), hair=F("0e0a08"), **S("7a4c34", "5f3926", "5c3026")),
    "Boss": dict(denim=F("d8434a"), navy=F("2a1018"), indigo=F("17141a"), crew=F("ffd23c"), cloth=F("d8434a"), fold=F("a8323a"), shoe=F("f4f0e6"), hair=F("120c0a"), **S("8d5a3b", "6e4229", "6a3a2c")),
    "Punk": dict(denim=F("17141a"), navy=F("d8434a"), indigo=F("b9bcc6"), crew=F("d8434a"), cloth=F("2b2f45"), fold=F("1c2031"), shoe=F("17141a"), hair=F("1a1412"), **S("e8c4a8", "cfa588", "b8807a")),
}[v]
job.palette({"brow": looks["hair"], "tape": F("f4f1e8"), "patch": ("ffd23c", "Paint"), "sole": F("e8742f" if v == "Jordan" else "f4f4f8"), "leather": F("17141a"), **looks})
if v != "Jordan": swap("  orb('silver',(s*9.7,-1.75,164.9),(.53,.52,.55))\n", "")
swap("  F('hair',[(1.1,-10.28,172.25)", "  F('brow',[(1.1,-10.28,172.25)") # brows stay on when the game swaps the hair
if v != "Jordan": swap(" curls(A)\n", " crop()\n")
swap("def face():", '''def crop():
 assign('01 • Hair','Head')
 for j in range(11):
  a=1.3+3.68*j/10
  orb('hair',(sin(a)*8.75,-cos(a)*8.85,171.2+1.5*cos(a)),(1.9,1.8,2.6),10,6,sin(a)*.5)
 back=lambda x,y,z:(x,y,z-3.6*max(0,y)/11*max(0,(176-z)/3))
 loft('hair',[(172.8,0,.5,9.75,10.85),(176.5,0,.45,9.75,10.8),(180,0,.4,9.05,9.85),(182.8,0,.35,7.1,7.7),(184.6,0,.3,3.6,3.9),(185.3,0,.3,.8,.9)],22,.9,2,fx=lambda x,y,z,a,j:back(x,y,z))
def face():''')

TOOLS = kit.HELPERS + '''
def ease(t):
 t=max(0,min(1,t));return t*t*(3-2*t)
def chain(stops): # weights along the height: [(z, bone), ...] from the bottom up
 def w(p):
  z=p[2]
  if z<=stops[0][0]:return {stops[0][1]:1}
  for (z0,b0),(z1,b1) in zip(stops,stops[1:]):
   if z<=z1:
    t=ease((z-z0)/(z1-z0));return {b0:1-t,b1:t} if b0!=b1 else {b0:1}
  return {stops[-1][1]:1}
 return w
TRUNK=chain([(104,'Hips'),(114,'Spine'),(131,'Spine1'),(144,'Spine2')])
def armw(s):return chain([(114,'ForeArm'+side(s)),(125,'UpperArm'+side(s)),(149,'UpperArm'+side(s)),(155,'Shoulder'+side(s))])
def legw(s):return chain([(54,'Leg'+side(s)),(70,'UpLeg'+side(s)),(97,'UpLeg'+side(s)),(108,'Hips')])
def trunk(name,mat,rows,p=.88):
 assign(name,TRUNK);loft(mat,rows,26,p,2)
def open_coat(name,mat,rows,thick=.8,p=.88):
 assign(name,TRUNK);cloth(mat,rows,thick,34,p)
ARM=[(97,35,-4,3.1,3.4),(103,34.7,-3,4.2,4.4),(110,33.5,-1,5,5.2),(119,31,.6,4.4,4.8),(128,28.5,0,5.4,5.9),(137,25,0,6.1,6.8),(146,21.6,0,6.6,7.5),(151,19,.3,4.8,6.2),(153,17.5,.3,2.4,3.4)]
def arms(mat,puff=1.0,cut=0,name='08 • Sleeve',rows=ARM,p=.93,cuff=None):
 for s in(-1,1):
  L,F,T,E=local(s);assign(name+side(s),armw(s))
  got=[r for r in rows if r[0]>cut]
  if cut:
   up=next(r for r in rows if r[0]>cut);lo=[r for r in rows if r[0]<=cut][-1];t=(cut-lo[0])/(up[0]-lo[0])
   got=[tuple(a+(b_-a)*t for a,b_ in zip(lo,up))]+got
  L(mat,[(z,x,y,w*puff,d*puff) for z,x,y,w,d in got],18,p,2)
  if cuff:
   z,x,y,w,d=got[0];L(cuff,[(z-.9,x,y,w*puff*.96,d*puff*.96),(z-.6,x,y,w*puff*1.07,d*puff*1.07),(z+1.6,x-.3,y+.2,w*puff*1.07,d*puff*1.07),(z+1.9,x-.3,y+.2,w*puff*.98,d*puff*.98)],18,p)
LEG=[(12,21,.7,4.3,4.8),(24,20.6,1.3,5.9,6.7),(36,19.2,1.4,6.7,7.6),(50,17,.2,6.1,6.7),(61,15.1,-.8,6.4,7.1),(74,13.6,-.2,8,8.7),(90,10.6,0,9.6,10.3),(102,8.6,0,8.7,10)]
def legs(mat,rows=LEG,name='14 • Legs',p=.9,crease=None,fx=None):
 for s in(-1,1):
  L,F,T,E=local(s);assign(name+side(s),legw(s));L(mat,rows,20,p,2,fx=fx)
  if crease:T(crease,[(x+.4,y-d-.05,z,.26) for z,x,y,w,d in rows[:-1]],steps=2)
def hips(mat,top=112,wide=1.0):
 assign('13 • Hips','Hips')
 loft(mat,[(89,0,0,7*wide,7.4),(92.5,0,0,15*wide,10.4),(99,0,0,17*wide,11.5),(107,0,0,15.8*wide,11),(top,0,0,14.6*wide,10.5)],24,.88,2)
def belt(mat,buckle,z=110,w=15.6,d=11.2):
 assign('13 • Belt','Hips');loft(mat,[(z-2.4,0,0,w-.5,d-.4),(z-2.1,0,0,w,d),(z+1.3,0,0,w-.2,d-.1),(z+1.6,0,0,w-.7,d-.6)],26,.88)
 plate(buckle,[(-2.4,-d-.2,z+1.4),(2.4,-d-.2,z+1.4),(2.4,-d-.2,z-2.2),(-2.4,-d-.2,z-2.2)],(0,.9,0),.14)
def shoes(kind,mat='shoe',sole='sole',laces=5):
 for s in(-1,1):
  L,F,T,E=local(s);assign('17 • Shoes'+side(s),'Foot'+side(s))
  def toe(x,y,z,a,i):return (x-s*min(0,y+1)*.145,y,z+max(0,-y-18)*.135)
  def B(m,rows,n=20,p=.74,steps=0):L(m,rows,n,p,steps,fx=toe)
  if kind=='dress': # low, narrow, polished, with a real heel
   B('ink',[(.1,21,-6,7,14.4),(1.7,21,-6,7.4,14.9),(2.4,21,-6,7,14.5)])
   B(mat,[(1.9,21,-6,7.2,14.6),(4.6,21,-6,7.1,14),(7,21,-4.4,6.7,12),(9.6,21,-1,6.2,8.6),(12.4,21,.4,5.6,6.8)],20,.86,2)
   F('leather',[(17.6,-14.2,6.9),(24.4,-14.2,6.9),(25.4,-10.4,8.6),(16.6,-10.4,8.6)],(0,1.2,-.6),.1)
  if kind=='sneaker':
   B(sole,[(.06,21,-6,8.4,15.1),(.6,21,-6,9,15.6),(3.4,21,-6,8.9,15.4),(4,21,-6,8.4,14.9)])
   B(mat,[(3.4,21,-6,8.6,15),(6.6,21,-5.8,8.2,14.2),(9.4,21,-3.4,7.6,11.8),(12.4,21,-.4,6.7,8.4),(14.6,21,.6,6.1,6.9)],20,.84,2)
   for j in range(3):T(sole,[(17.6,-16+j*2.7,8.6+j*1.5,.42),(21.6,-16.8+j*2.7,9.5+j*1.6,.5),(26,-15.6+j*2.7,8.6+j*1.5,.42)],steps=2)
   T(sole,[(29,1,6,.3),(29.6,-4,8,.8),(28.6,-9,7,.5)],steps=2)
  if kind=='boot':
   B('ink',[(.06,21,-6,8.8,15.3),(.6,21,-6,9.4,15.8),(3.8,21,-6,9.3,15.6),(4.4,21,-6,8.8,15)],20,.7)
   B(mat,[(3.8,21,-6,8.9,15.2),(7.6,21,-5.6,8.7,14.6),(10.8,21,-3,8.1,12),(14,21,-.2,7.5,9.4),(20,21,.8,7.3,8.3),(27,20.6,1,7.9,8.9)],20,.84,2)
   if laces:L('tape',[(26.2,20.6,1,7.9,8.9),(27,20.6,1,8.4,9.4),(29,20.5,1,8.3,9.3),(29.6,20.5,1,7.4,8.4)],20,.86)
   for j in range(laces):T('tape',[(18,-12.6+j*1.05-(j<1)*2,11.4+j*2.7,.34),(24,-12.6+j*1.05-(j<1)*2,11.4+j*2.7,.34)])
  if kind=='flat':
   B('ink',[(.06,21,-6,6.9,14.2),(.6,21,-6,7.3,14.6),(1.6,21,-6,7,14.2)])
   B(mat,[(1.3,21,-6,7,14.3),(3.6,21,-6,6.9,13.8),(5.6,21,-5.2,6.4,12.8)],20,.84,2)
   B('skin',[(3,21,-4.6,6.1,12),(6.4,21,-3.8,5.9,10.6),(9,21,-.8,5.2,7.4),(13,21,.6,4.5,5.2)],18,.88,2)
  if kind=='sandal':
   B('leather',[(.06,21,-6,7.6,14.8),(.6,21,-6,8,15.2),(2.4,21,-6,7.7,14.8)])
   B('skin',[(2.2,21,-6,6.7,13.8),(4.6,21,-5.6,6.4,12.8),(7.4,21,-3.2,5.9,10),(10,21,-.4,5.1,6.8),(13,21,.6,4.5,5.2)],18,.86,2)
   T(mat,[(14.4,-10,4,1),(18,-11.6,8,1.25),(24,-11.6,8,1.25),(28,-10,4,1)],steps=3);T(mat,[(14.8,-2.6,4,.9),(17,-4,10,1.1),(25,-4,10,1.1),(27.6,-2.6,4,.9)],steps=3)
def socks(z,mat='tape',stripe=None):
 for s in(-1,1):
  L,F,T,E=local(s);assign('16 • Socks'+side(s),'Leg'+side(s))
  L(mat,[(10,21,.6,4.9,5.4),(24,20.6,1.2,6.4,7.1),(z-1,19.6,1.4,7,7.9),(z,19.6,1.4,6.4,7.3)],18,.9,2)
  if stripe:
   for q in(z-3.4,z-6.4):L(stripe,[(q-.8,19.9,1.35,7,7.9),(q-.6,19.9,1.35,7.3,8.2),(q+.6,19.8,1.4,7.35,8.25),(q+.8,19.8,1.4,7,7.9)],18,.9)
BODY=[(100,0,0,16.6,11.2),(108,0,0,15.2,10.7),(118,0,0,15.3,10.6),(130,0,-.2,18,11.5),(140,0,0,20.6,12),(147,0,.4,20.4,10.9),(151,0,.4,16,9.3),(154,0,.3,9.8,7.8),(155,0,.3,7.8,7)]
FEM=[(100,0,0,17.4,11.4),(106,0,0,15.4,10.4),(114,0,0,13.4,9.4),(122,0,-.1,14.6,10),(131,0,-1,17.4,12),(137,0,-1.1,18.6,12.4),(144,0,0,19.6,11),(149,0,.4,17,9.4),(152.6,0,.3,10.6,7.6),(154,0,.3,7.6,6.8)]
def grow(rows,k,d=None):return [(z,x,y,w*k,h*(d or k)) for z,x,y,w,h in rows]
def cut(rows,lo=0,hi=999):
 rows=curve(rows,4);return [r for r in rows if lo<=r[0]<=hi]
'''

BUILD = {
"Suit": '''
trunk('04 • Shirt','indigo',BODY)
assign('07 • Collar','Spine2')
for s in(-1,1):
 L,F,T,E=local(s);F('indigo',[(.4,-9.2,153.4),(5.4,-9.4,151),(7.6,-6.2,155.4),(4.6,-7.4,158)],(0,1.1,0),.08)
loft('indigo',[(152,0,.4,8.4,7.8),(157.6,0,.2,7.6,7.4)],22,.92)
assign('07 • Tie',TRUNK)
plate('crew',[(-1.7,-9.9,154),(1.7,-9.9,154),(1.2,-10.8,150.6),(-1.2,-10.8,150.6)],(0,1.4,0),.1)
plate('crew',[(-1.1,-11,150.8),(1.1,-11,150.8),(2.1,-13.3,139),(2.7,-12.9,126),(0,-12.5,121),(-2.7,-12.9,126),(-2.1,-13.3,139)],(0,1,0),.07)
open_coat('07 • Blazer','denim',[(87,.4,19.4,13.6,12,348),(98,.2,18.4,13,6,354),(110,0,16.8,12.2,3,357),(121,0,17,12.2,5,355),(133,0,20,13.4,15,345),(142,0,22,13.4,23,337),(148,.4,21,11.8,30,330),(152.4,.5,15.4,10,40,320),(155.6,.7,10.2,8.8,54,306)])
assign('07 • Lapels',TRUNK)
for s in(-1,1):
 L,F,T,E=local(s)
 F('navy',[(1.4,-12.8,123),(4.6,-13.5,131),(10.8,-12.9,142),(9.2,-12.6,143.6),(11.4,-11.6,146.4),(8.6,-9.4,153),(6.8,-10,152),(4.6,-12.6,140)],(0,1,0),.05)
 F('navy',[(8,-13.4,107),(15.4,-10.6,107.6),(15.6,-10.6,104.6),(8.2,-13.4,104)],(0,1,0),.1)
 orb('leather',(s*1.9,-12.8,118),(.85,.6,.85),10,6)
plate('indigo',[(9.8,-13.6,137.6),(14.4,-12.2,138.6),(14.2,-12.3,135.6),(9.8,-13.5,135)],(0,1,0),.1)
arms('denim',1.2,0)
arms('indigo',1.12,96.2,'10 • Cuff',[(96,35,-4,3.4,3.7),(98.6,35,-3.9,3.6,3.9),(99,35,-3.9,3,3.3)])
hips('cloth')
legs('cloth',[(7.4,21,-1.4,7,8.6),(20,20.9,.6,7.2,8.1),(40,19,.7,8,8.8),(60,15.4,-.6,8.7,9.4),(78,13,0,9.8,10.3),(96,9.6,0,10,11),(106,8,0,8,10.4)],crease='fold')
shoes('dress')
''',
"Boss": '''
trunk('04 • Shirt','indigo',BODY)
loft('indigo',[(152,0,.4,8.8,8.2),(158,0,.2,7.9,7.7)],22,.92)
assign('07 • Tie',TRUNK)
plate('crew',[(-2,-10.2,154),(2,-10.2,154),(1.5,-11.4,149.6),(-1.5,-11.4,149.6)],(0,1.4,0),.1)
plate('crew',[(-1.5,-11.5,150),(1.5,-11.5,150),(2.6,-13.4,139),(3.3,-13.2,128),(-3.3,-13.2,128),(-2.6,-13.4,139)],(0,1,0),.07)
# double-breasted, wide in the shoulder, nipped at the waist, long in the skirt
open_coat('07 • Jacket','denim',[(76,.6,24,16.4,10,350),(90,.4,20.4,14.6,4,356),(108,0,17,12.8,1.5,358.5),(120,0,17.8,13,2,358),(133,0,21.6,14.4,13,347),(142,0,24.6,14.4,21,339),(149,.4,24.4,12.8,29,331),(153.4,.6,17.4,10.8,40,320),(156.4,.8,10.8,9.4,54,306)],1.0)
assign('07 • Lapels',TRUNK)
for s in(-1,1):
 L,F,T,E=local(s)
 F('navy',[(.6,-13.6,122),(5.4,-14.6,131),(15,-13.4,143),(12.4,-13.6,144.6),(14.6,-12,149.4),(9.2,-9.6,154.6),(7,-10.6,152.6),(4.4,-13.6,139)],(0,1.1,0),.05)
 for z in(104,112,120):orb('crew',(s*5.4,-13.6-(z>118)*.4,z),(1.2,.7,1.2),10,6)
 F('navy',[(8.6,-14.6,101),(17,-11.6,102),(17.2,-11.6,98.6),(8.8,-14.6,97.6)],(0,1.1,0),.1)
 # chalk stripes
 for a in(34,52,70,98,122,146,166):
  k=radians(a);T('tape',[(W*powr(sin(k),.88),c-D*powr(cos(k),.88),z,.17) for z,c,W,D in((78,.6,24.1,16.5),(90,.4,20.5,14.7),(108,0,17.1,12.9),(120,0,17.9,13.1),(133,0,21.7,14.5),(142,0,24.7,14.5))],n=4,steps=2)
plate('tape',[(10.6,-14.8,139),(12.2,-14.6,142.4),(13.6,-14,139.6),(15.4,-13.4,141.6),(15.2,-13.4,137.6),(10.6,-14.8,136.6)],(0,1,0),.1)
arms('denim',1.36,0)
arms('indigo',1.24,96.2,'10 • Cuff',[(96,35,-4,3.4,3.7),(98.6,35,-3.9,3.6,3.9),(99,35,-3.9,3,3.3)])
assign('10 • Ring','HandR'.replace('R','.R'))
for x in(-33,-35.2):orb('patch',(x,-8.6,88.4),(1.2,1.2,1),10,6)
hips('cloth')
legs('cloth',[(7,21,-1.6,8,9.8),(20,20.9,.4,8.4,9.4),(40,19,.7,9,9.8),(60,15.4,-.6,9.6,10.2),(78,13,0,10.4,10.9),(96,9.6,0,10.4,11.2),(106,8,0,8,10.4)],crease='fold')
shoes('dress')
for s in(-1,1): # spats: two-tone shoes
 L,F,T,E=local(s);assign('17 • Toe cap'+side(s),'Foot'+side(s))
 loft('leather',[(1.8,s*23.3,-16.2,5.4,5.6),(4.4,s*23.3,-16.2,5.2,5.4),(6.6,s*23,-14.8,4,4.4)],16,.88,2)
''',
"Dress": '''
trunk('04 • Skin','skin',cut(FEM,138))
trunk('04 • Bodice','denim',grow(cut(FEM,104,146.4),1.03,1.04))
assign('05 • Neckline','Spine2')
loft('navy',[(145,0,.1,19.9,11.6),(145.6,0,.1,20.6,12.2),(147,0,.3,20.2,11.6),(147.5,0,.3,18.8,10.6)],26,.88)
for s in(-1,1):
 L,F,T,E=local(s);T('denim',[(11,-10.6,146,1.5),(12.6,-6,151.4,1.6),(12.6,1,152.6,1.6),(11.6,8,149.6,1.6),(10.6,10,145,1.5)],n=8,steps=3)
assign('13 • Sash','Hips')
def sash(p):return {'Spine':.6,'Hips':.4}
assign('13 • Sash',sash)
loft('navy',[(108.6,0,0,14.6,10.4),(109.2,0,0,15.4,11),(114.6,0,0,14.4,10.4),(115.2,0,0,13.6,9.8)],26,.88)
for q in((-3.6,10.4,114,3.4,2.4),(3.6,10.4,114,3.4,2.4)):orb('navy',(q[0],q[1]+1,q[2]),(q[3],1.3,q[4]),12,6)
def flare(p):
 front=ease(.5-p[1]/22) # the front falls over the lap when they sit, the back stays put
 k=ease((106-p[2])/22)*(.3+.68*front)
 r=ease(p[0]/16*.5+.5)
 return {'Hips':1-k,'UpLeg.L':k*r,'UpLeg.R':k*(1-r)}
assign('14 • Skirt',flare)
fold_=lambda x,y,z,a,j:(x*(1+.055*sin(a*9)*max(0,(106-z)/44)),y*(1+.07*sin(a*9)*max(0,(106-z)/44)),z)
loft('denim',[(60,0,0,33,25.6),(61,0,0,33.6,26),(72,0,0,30,22.4),(86,0,0,24.6,17),(98,0,0,19.2,12.8),(110,0,0,14.8,10.6)],54,.96,2,fx=fold_)
pipe('navy',[(*fold_(33.4*powr(sin(2*pi*i/54),.96),-25.8*powr(cos(2*pi*i/54),.96),60.6,2*pi*i/54,0),1.5) for i in range(55)],n=6)
for j in range(16): # polka dots
 for q,(z,w,d) in enumerate(((70,30.9,23.3),(80,27.1,19.5),(91,22.5,15.2))):
  a=2*pi*(j+.5*(q%2))/16;k=1+.055*sin(a*9)*max(0,(106-z)/44)
  orb('navy',(w*k*powr(sin(a),.96),-d*(1+.07*sin(a*9)*max(0,(106-z)/44))*powr(cos(a),.96),z),(1.15,1.15,1.15),7,4)
arms('skin',1.0)
arms('denim',1.3,139,'08 • Cap sleeve',cuff='navy')
hips('denim',108,.94)
legs('skin',cut(LEG,0,76))
legs('fold',[(66,14.6,-.6,7.6,8.4),(66.6,14.5,-.6,8.2,9),(80,12.6,-.1,9,9.8),(94,10,0,9.6,10.6),(106,8,0,8,10)],'15 • Slip shorts')
assign('10 • Bangle','ForeArm.L');loft('patch',[(98.6,35,-3.9,3.9,4.2),(99,35,-3.9,4.4,4.7),(100.4,34.9,-3.7,4.4,4.7),(100.8,34.9,-3.7,3.9,4.2)],18,.95)
shoes('flat')
''',
"Puffer": '''
trunk('04 • Knit','indigo',BODY)
q=[]
for i in range(7): # quilted tubes
 z0=101+i*7.2;w,d=[(20,14.6),(20,14.8),(20.6,15.2),(22.2,15.8),(23.8,16),(24.2,15.2),(20.4,13)][i]
 q+=[(z0,0,-.2,w-2.5,d-2.5),(z0+1.5,0,-.2,w-.5,d-.5),(z0+3.6,0,-.2,w,d),(z0+5.7,0,-.2,w-.5,d-.5)]
q+=[(151.4,0,0,17.4,11.4),(152.6,0,0,15.4,11),(155,0,.2,11.4,10)]
assign('07 • Puffer',TRUNK);loft('denim',q,28,.88)
assign('07 • Zip',TRUNK);pipe('navy',[(0,-15,101,.7),(0,-15.7,116,.7),(0,-16.6,130,.7),(0,-15.7,143,.7),(0,-12,152,.7)],n=6,steps=3)
assign('07 • High collar','Spine2')
for i,(z,w,d) in enumerate(((151.6,12.4,11.4),(156,11.6,10.9))):loft('denim',[(z-.4,0,.4,w-1.6,d-1.6),(z+.9,0,.4,w-.3,d-.3),(z+2.4,0,.4,w,d),(z+3.9,0,.4,w-.3,d-.3),(z+4.8,0,.4,w-1.6,d-1.6)],24,.92)
rows=[]
for i in range(7):
 z0=98.4+i*7.6;t=(z0-97)/56
 x=35-1.2*t if t<.2 else 34.8-(t-.2)*21;y=-3.8+min(1,t*2.4)*4
 w=6.7+3.4*t;d=7.1+4.1*t
 for a_,k in((0,.74),(1.5,.96),(3.8,1.0),(6.1,.96)):
  xx=x-(a_/7.6)*(.17 if t<.2 else 2.85);rows.append((z0+a_,xx,y,w*k,d*k))
for s in(-1,1):
 L,F,T,E=local(s);assign('08 • Sleeve'+side(s),armw(s));L('denim',rows,18,.92)
 L('navy',[(96.4,35,-4,4.4,4.7),(97,35,-4,5,5.3),(99.4,35,-3.8,5,5.3),(100,35,-3.8,4.3,4.6)],16,.92)
 assign('07 • Pocket'+side(s),TRUNK);T('navy',[(9.4,-14.6,119,.5),(14.4,-12.2,109,.5)],steps=2)
hips('cloth')
legs('cloth',[(16,21,.8,5.6,6.2),(26,20.6,1.3,6.6,7.3),(38,19.2,1.4,7.3,8.1),(52,16.8,.1,6.9,7.6),(61,15.1,-.8,7.2,7.9),(76,13.4,-.1,8.8,9.4),(92,10.2,0,10,10.8),(106,8,0,8,10.4)])
shoes('boot')
''',
"Sport": '''
trunk('04 • Skin','skin',cut(BODY,128))
rows=grow(cut(BODY,98,148.6),1.06,1.07)
trunk('04 • Jersey','denim',rows)
assign('05 • Straps','Spine2')
for s in(-1,1):
 L,F,T,E=local(s)
 T('denim',[(12,-10.4,146,2.6),(12.4,-6,150.4,2.4),(12.2,1,151.8,2.4),(11.6,7,150,2.5),(11,10,145,2.6)],n=8,steps=3)
 assign('04 • Side stripe'+side(s),TRUNK)
 T('navy',[(17.4,-.2,100,1.1),(16.1,0,110,1.1),(16.6,0,120,1.1),(19.3,0,132,1.1),(21.6,.2,141,1.1)],n=7,steps=2)
 assign('05 • Straps','Spine2')
assign('04 • Number',TRUNK) # 07
for z,w in((139,1),):pass
def digit(x,y,sg,d,segs):
 for a,b_ in segs:pipe('navy',[(x+sg*a[0]*2.6,y,130+a[1]*4.2,.75),(x+sg*b_[0]*2.6,y,130+b_[1]*4.2,.75)],n=6)
zero=[((-1,1),(1,1)),((1,1),(1,-1)),((1,-1),(-1,-1)),((-1,-1),(-1,1))];seven=[((-1,1),(1,1)),((1,1),(-.2,-1))]
digit(-4.4,-13,1,0,zero);digit(4.4,-13,1,0,seven);digit(4.4,12.2,-1,0,zero);digit(-4.4,12.2,-1,0,seven)
arms('skin',1.08)
assign('10 • Wristband','ForeArm.R');loft('navy',[(98.6,-35,-3.9,4,4.3),(99,-35,-3.9,4.5,4.8),(103.6,-34.8,-3,5,5.3),(104,-34.8,-3,4.4,4.7)],18,.95)
hips('cloth',108,1.04)
legs('skin',cut(LEG,0,80))
legs('cloth',[(63,16.4,-.6,11.4,11.4),(63.6,16.3,-.6,12,12),(76,13.8,-.2,11.8,11.8),(90,11.2,0,11.2,11.6),(100,9.4,0,10,11),(107,8,0,8,10.4)],'15 • Shorts')
for s in(-1,1):
 L,F,T,E=local(s);assign('15 • Shorts stripe'+side(s),'UpLeg'+side(s));T('navy',[(27.8,-.6,64,.8),(25.6,-.2,76,.8),(22.4,0,90,.8),(18.4,0,103,.8)],n=6,steps=2)
socks(33,'tape','navy')
shoes('sneaker')
''',
"Overalls": '''
trunk('04 • Tee','denim',grow(cut(BODY,112),1.04,1.04))
assign('05 • Crew neck','Spine2');loft('navy',[(152.4,0,.4,10.4,8.8),(153,0,.4,11,9.4),(155.4,0,.2,9,8),(155.8,0,.2,8,7.2)],24,.9)
arms('skin',1.04)
arms('denim',1.32,131,cuff='navy')
hips('cloth',114,1.05)
trunk('13 • Waist','cloth',[(103,0,0,17.6,12),(110,0,0,16.8,11.8),(117,0,0,16.7,11.6),(118,0,0,16,11)])
assign('07 • Bib',TRUNK)
def wrap(x,z,o=0):
 r=[(110,16.8,11.8),(118,15.9,11.1),(130,18.8,12),(140,21.4,12.5)]
 for (z0,w0,d0),(z1,w1,d1) in zip(r,r[1:]):
  if z<=z1 or z1==140:
   t=(z-z0)/(z1-z0);w=w0+(w1-w0)*t;d=d0+(d1-d0)*t;break
 return -d*max(0,1-abs(x/w)**2.4)**(1/2.4)-.9-o
geo('cloth',[(x,wrap(x,z)+o,z) for o in(0,1.4) for z in(115,121,127,133,139) for x in(-10.4,-7,-3.5,0,3.5,7,10.4)],
 [(r*7+c,r*7+c+1,r*7+c+8,r*7+c+7) for r in range(4) for c in range(6)]+[(35+r*7+c,35+r*7+c+7,35+r*7+c+8,35+r*7+c+1) for r in range(4) for c in range(6)]
 +[(28+c,29+c,64+c,63+c) for c in range(6)]+[(r*7,r*7+7,42+r*7,35+r*7) for r in range(4)]+[(r*7+6,41+r*7,48+r*7,r*7+13) for r in range(4)])
pipe('fold',[(-10.4,wrap(10.4,115),115,.4),(-10.4,wrap(10.4,139),139,.4),(0,wrap(0,139),139,.4),(10.4,wrap(10.4,139),139,.4),(10.4,wrap(10.4,115),115,.4)],n=6)
geo('fold',[(x,wrap(x,z,.5),z) for z in(123,133) for x in(-5,0,5)],[(0,1,4,3),(1,2,5,4)])
for s in(-1,1):
 L,F,T,E=local(s)
 T('cloth',[(8.6,wrap(8.6,138,.3),138,1.5),(10,-11.8,146,1.6),(11,-6,152.8,1.7),(10.4,2,155,1.7),(7,9,151,1.7),(0,13.2,138,1.6),(-6,13,118,1.5)],n=8,steps=3)
 orb('patch',(s*8.6,wrap(8.6,137,.9),137),(1.7,.9,1.7),12,6)
 assign('15 • Pocket'+side(s),'UpLeg'+side(s));F('fold',[(14.8,-10.4,92),(21,-7.6,93),(21.6,-7.4,80),(15.4,-10.6,79)],(0,1.4,0),.06)
 assign('07 • Bib',TRUNK)
legs('cloth',[(15,21,.4,8.6,9.4),(30,20.4,1,9.4,10),(46,18.4,.8,9.8,10.4),(62,15.2,-.6,10.2,10.8),(80,12.8,0,11,11.4),(96,9.8,0,10.6,11.4),(106,8,0,8.4,10.6)])
for s in(-1,1):
 L,F,T,E=local(s);assign('16 • Turn-up'+side(s),'Leg'+side(s));L('fold',[(13,21,.3,8.4,9.2),(13.4,21,.3,9.6,10.4),(20,20.8,.6,9.8,10.5),(20.5,20.8,.6,8.6,9.4)],20,.9)
shoes('boot',laces=0)
''',
"Crop": '''
trunk('04 • Skin','skin',cut(FEM,110,150))
trunk('04 • Tank','indigo',grow(cut(FEM,121,147),1.03,1.03))
open_coat('07 • Cropped jacket','denim',[(119.6,.2,18.8,13.6,20,340),(121,.2,19.8,14.6,20,340),(131,.1,21,15.2,24,336),(139,.1,22,15,28,332),(146,.4,21.6,13,34,326),(151,.5,16.6,10.8,42,318),(154.6,.7,10.8,9.2,54,306)],1.2)
open_coat('07 • Rib','navy',[(118,.2,18.6,13.4,20,340),(118.6,.2,19.4,14.2,20,340),(121.6,.2,19.6,14.4,20,340),(122.2,.2,18.8,13.6,20,340)],1.0)
assign('07 • Collar','Spine2')
cloth('navy',[(151.4,.6,12.6,10.6,46,314),(154,.7,12.4,10.4,48,312),(158,1.2,11,9.6,56,304)],1.4,24)
assign('07 • Star',TRUNK)
star=[(8.6*0+(5.2 if i%2==0 else 2.1)*sin(pi*i/5),15.9-(.2 if i%2 else 0),137+(5.2 if i%2==0 else 2.1)*cos(pi*i/5)) for i in range(10)]
plate('navy',star,(0,-1.6,0),.05)
arms('denim',1.42,0,cuff='navy')
hips('cloth',115,1.02)
belt('leather','patch',112.4,14.9,10.8)
legs('cloth',[(3.4,21,-2.4,12,13.4),(6,21,-2.2,12.2,13.6),(20,20.8,-.2,11,11.8),(40,19,.6,9.6,10.2),(60,15.4,-.6,9,9.6),(78,13,0,9.9,10.4),(94,10,0,10.4,11.1),(106,8,0,8.2,10.4)])
for s in(-1,1):
 L,F,T,E=local(s);assign('16 • Seam'+side(s),legw(s));T('fold',[(33,-2,5,.4),(31.6,-.4,20,.4),(28.6,.6,40,.4),(24.4,-.6,60,.4),(22.9,0,78,.4),(20.2,0,94,.4)],n=5,steps=2)
 assign('02 • Hoops','Head');pipe('patch',[(s*10.1+0*k,-1+2*sin(k*pi/5),162.6+2*cos(k*pi/5),.26) for k in range(11)],n=5)
shoes('sneaker')
''',
"Tourist": '''
trunk('04 • Tee','indigo',BODY)
rows=[(92,.2,20.4,14.4,16,344),(104,0,19,13.6,14,346),(118,0,18.6,13.4,13,347),(132,0,20.8,14,15,345),(141,0,22.6,14,19,341),(148,.4,21.4,12,27,333),(152.4,.5,15.6,10,38,322),(155,.7,10.4,8.8,50,310)]
open_coat('07 • Camp shirt','denim',rows,.8)
assign('07 • Camp collar','Spine2')
for s in(-1,1):
 L,F,T,E=local(s);F('denim',[(5.6,-10.2,153),(9.4,-6.6,156.2),(14.6,-9.4,150.6),(12.4,-12.6,145.8),(7,-12.6,147.6)],(0,1.1,0),.06)
assign('07 • Print',TRUNK) # hibiscus and leaves
import random
R_=random.Random(5)
for i in range(30):
 z=95+(i%6)*9.6+R_.random()*5;a=radians(28+(i//6)*61+(i%2)*30+R_.random()*16);j=next(k for k in range(len(rows)-1) if rows[k][0]<=z<=rows[k+1][0]);t=(z-rows[j][0])/(rows[j+1][0]-rows[j][0])
 c,W,D=[rows[j][n]+(rows[j+1][n]-rows[j][n])*t for n in(1,2,3)]
 p=V((W*powr(sin(a),.9),c-D*powr(cos(a),.9),z));q_=V((sin(a),-cos(a),0));u=V((0,0,1)).cross(q_).normalized();up=V((0,0,1))
 r=2.5+R_.random()*.9;t0=R_.random()*6
 if i%3:geo('crew' if i%3==1 else 'navy',[tuple(p+q_*.55)]+[tuple(p+q_*.25+(u*cos(t0+pi*m/5)+up*sin(t0+pi*m/5))*(r if m%2==0 else r*.52)) for m in range(10)],[(0,1+m,1+(m+1)%10) for m in range(10)],False)
 else:geo('fold',[tuple(p+q_*.3+(u*cos(t0)+up*sin(t0))*k+(up*cos(t0)-u*sin(t0))*h) for k,h in((-3.4,0),(-1,1.1),(2,.8),(3.8,0),(2,-.8),(-1,-1.1))],[(0,1,2,3,4,5)],False)
arms('skin',1.02)
arms('denim',1.4,127,cuff='navy')
hips('cloth',112,1.03)
belt('leather','patch',110,16.2,11.5)
legs('skin',cut(LEG,0,76))
legs('cloth',[(58,16.4,-.7,10.2,10.6),(58.6,16.3,-.7,10.8,11.2),(74,14,-.2,11,11.3),(90,11,0,10.9,11.4),(100,9.4,0,10,11),(107,8,0,8,10.4)],'15 • Shorts')
for s in(-1,1):
 L,F,T,E=local(s);assign('15 • Turn-up'+side(s),'UpLeg'+side(s));L('fold',[(57,16.5,-.7,10.2,10.6),(57.4,16.5,-.7,11.4,11.8),(61.4,15.9,-.6,11.4,11.8),(61.9,15.9,-.6,10.4,10.8)],20,.9)
# camera on a strap
assign('20 • Camera','Spine2')
pipe('leather',[(-5,-13.6,127,.45),(-8.6,-13,140,.45),(-8.4,-7.4,153,.45),(0,8.6,155.4,.45),(8.4,-7.4,153,.45),(8.6,-13,140,.45),(5,-13.6,127,.45)],n=6,steps=4)
plate('ink',[(-5.6,-16.6,129.6),(5.6,-16.6,129.6),(5.6,-16.6,122.6),(-5.6,-16.6,122.6)],(0,3.6,0),.08)
orb('leather',(0,-17.6,125.8),(3,2.6,3),14,8);orb('milk',(0,-19.8,125.8),(1.7,.6,1.7),12,6);plate('patch',[(2.8,-17,129),(4.8,-17,129),(4.8,-17,127.4),(2.8,-17,127.4)],(0,.8,0),.1)
shoes('sandal')
''',
"Jordan": '''
trunk('04 • Tee','indigo',grow(cut(BODY,96),1.03,1.03))
trunk('04 • Tee hem','indigo',[(93,0,0,17.6,12.4),(94,0,0,18,12.8),(102,0,0,17.6,12.4),(108,0,0,16.4,11.6)])
assign('05 • Tee collar','Spine2');loft('indigo',[(152.4,0,.4,10.2,8.6),(153,0,.4,10.8,9.2),(155.2,0,.2,8.8,7.8),(155.6,0,.2,7.8,7)],24,.9)
# boxy varsity jacket, worn open
open_coat('07 • Varsity','denim',[(101,.2,20,14.4,15,345),(104,.2,21.4,15.6,15,345),(116,0,20.6,15,14,346),(130,0,22,15.4,15,345),(141,0,23.6,15,19,341),(148,.4,22,12.8,28,332),(152.6,.5,16,10.6,38,322),(155.4,.7,10.8,9.2,50,310)],1.1)
open_coat('07 • Rib','navy',[(97.4,.2,19.2,13.8,16,344),(98,.2,20,14.6,16,344),(102,.2,20.6,15,16,344),(102.6,.2,19.8,14.2,16,344)],1.0)
open_coat('07 • Rib line','crew',[(99.4,.2,20.5,15.1,16,344),(100.8,.2,20.7,15.3,16,344)],1.0)
assign('07 • Collar','Spine2');cloth('navy',[(152.6,.6,12.2,10.4,42,318),(156,.9,11.8,10.2,46,314),(159,1.3,10.6,9.4,52,308)],1.4,26)
assign('07 • Snaps',TRUNK)
for z,x,y in((108,7.4,-15.2),(117,7.2,-15),(126,7.6,-15.2),(135,8.6,-15)):orb('crew',(x,y,z),(.95,.6,.95),10,6)
for s in(-1,1):
 L,F,T,E=local(s);T('crew',[(10.4,-14.8,117,.55),(15.8,-12.2,108,.55)],steps=2)
def bolt(x,y,z,k,w=1):return [(x+a*k*w,y,z+b_*k) for a,b_ in((.5,2),(-1.3,-.4),(-.1,-.4),(-.6,-2.2),(1.3,.5),(.1,.5),(1.2,2))]
plate('crew',bolt(13,-13.7,139,2.05),(-.9,2.4,0),.05);plate('navy',bolt(13,-14.3,139,1.4),(-.9,2.4,0),.05)
assign('07 • Back bolt',TRUNK);plate('crew',bolt(0,15.7,131,6.6,1.15),(0,-1.4,0),.03);plate('navy',bolt(0,16.2,131,5.2,1.15),(0,-1.4,0),.03)
arms('crew',1.42,0,cuff='navy')
for s in(-1,1): # stripes on the cuff
 L,F,T,E=local(s);assign('10 • Cuff stripe'+side(s),armw(s));L('denim',[(101.6,34.8,-3.3,5.6,5.9),(102,34.8,-3.3,6.2,6.5),(103.2,34.7,-3,6.4,6.7),(103.6,34.7,-3,5.8,6)],18,.95)
assign('07 • Chain','Spine2')
for i in range(25):
 a=radians(-74+148*i/24);orb('patch',(10.6*sin(a),-4.6-8*cos(a)-(1.2 if abs(a)<.5 else 0),152.2-12.4*cos(a)**2+1.2*abs(sin(a))),(.72,.72,.72),7,5)
plate('patch',bolt(0,-14.4,137.4,1.15),(0,1.2,0),.06)
hips('cloth',112,1.03)
legs('cloth',[(5,21,-1.2,10,11.6),(7,21,-1,10.6,12.2),(11,21,-.4,10.2,11.4),(15,20.9,0,10.8,11.8),(20,20.8,.4,10,10.8),(38,19.2,.8,10.6,11.2),(60,15.4,-.6,10.6,11.2),(80,12.6,0,11.2,11.8),(96,9.8,0,10.8,11.6),(106,8,0,8.4,10.6)],crease='fold')
for s in(-1,1): # stacked denim over the shoe
 L,F,T,E=local(s);assign('16 • Stacks'+side(s),'Leg'+side(s))
 for z,w in((13,10.7),(22,10.2)):T('fold',[(21-w,-3,z+1,.3),(18,-11.2,z-.6,.6),(25,-11,z+.8,.55),(21+w,-2,z,.2)],steps=3)
shoes('sneaker')
''',
"Punk": '''
trunk('04 • Skin','skin',cut(BODY,128))
trunk('04 • Torn tee','indigo',grow(cut(BODY,109,149),1.03,1.03))
open_coat('07 • Cut-off vest','denim',[(106,.2,18.4,13,30,330),(112,.1,17.6,12.6,28,332),(124,0,18.6,13,25,335),(134,0,21.2,14,26,334),(142,0,22.4,13.8,30,330),(148,.4,20.8,12,36,324),(152.4,.5,15,10,44,316),(156,.7,10.6,9,56,304)],1.0)
assign('07 • Popped collar','Spine2');cloth('navy',[(152,.6,12,10,50,310),(157,1,12.6,10.8,52,308),(161.4,1.8,12.4,11,60,300)],1.0,24)
assign('07 • Spikes','Spine2')
for s in(-1,1):
 L,F,T,E=local(s)
 for j in range(6):
  a=radians(-62+j*25);c=V((s*(18.8+2*cos(a)),9.2*sin(a),149.6-abs(sin(a))*3));d_=V((s*.55,sin(a)*.35,1)).normalized()
  pipe('silver',[(*c,1.15),(*(c+d_*2),.8),(*(c+d_*5),.05)],n=7)
 T('silver',[(7.6,-14.4,140,.5),(10,-14.2,128,.5),(9.4,-13.2,114,.5)],n=6,steps=2)
 assign('10 • Studded cuff'+side(s),'ForeArm'+side(s));L('leather',[(97.6,35,-4,4,4.3),(98,35,-4,4.6,4.9),(105,34.6,-2.6,5.4,5.6),(105.5,34.6,-2.6,4.6,4.8)],18,.95)
 for j in range(7):
  a=2*pi*j/7;orb('silver',(s*34.8+5.3*sin(a),-3.2-5.5*cos(a),101.6),(.7,.7,.7),7,4)
 assign('07 • Spikes','Spine2')
assign('07 • Slash',TRUNK)
for p_ in([(-9,13.6,146),(-3,14.6,139),(-6,14.6,135),(4,14,124)],[(9,13.6,146),(3,14.6,139),(6,14.6,135),(-4,14,124)]):pipe('navy',[(*q_,r_) for q_,r_ in zip(p_,(.3,1.5,1.5,.3))],n=6)
arms('skin',1.06)
hips('cloth',110)
belt('leather','silver',108.6,16.2,11.5)
assign('13 • Chain','UpLeg.L');pipe('silver',[(10,-11.4,107,.5),(18,-11.4,96,.55),(23,-4,95,.55),(18.6,8,106,.5)],n=6,steps=5)
legs('cloth',[(18,21,.8,5.2,5.8),(26,20.6,1.3,6.3,7),(38,19.2,1.4,7,7.9),(52,16.8,.1,6.5,7.2),(61,15.1,-.8,6.8,7.5),(76,13.4,-.1,8.4,9.1),(92,10.2,0,9.8,10.6),(106,8,0,8,10.4)])
for s in(-1,1): # ripped knees
 L,F,T,E=local(s);assign('16 • Rips'+side(s),soft('Leg'+side(s),'UpLeg'+side(s),62,10))
 for z,w in((66,3.2),(62.6,4.2),(59,3)):F('skin',[(15.4-w,-8.9,z),(15.4,-9.4,z+.9),(15.4+w,-8.9,z+.1),(15.4,-9.4,z-.8)],(0,1.4,0),.05)
shoes('boot')
''',
}[v]

start = job.src.index("assign('04 • Core'")
palm = job.src[job.src.index(" arm('11 • Palm','Hand')"):job.src.index("# waist")]
job.src = (job.src[:start] + TOOLS + BUILD + "for s in (-1,1):\n L,F,T,E=local(s)\n def arm(n,bn):assign(n+side(s),bn+side(s))\n" + palm
           + job.src[job.src.index("# Construct"):])
if fem:
    job.before("# Construct", '''F_=batch['02 • Face'][0]
for i,(x,y,z) in enumerate(F_):F_[i]=(x*(1-.09*ease((1.67-z)/.08)),y,z)
assign('02 • Lashes','Head')
for s in(-1,1):
 pipe('ink',[(s*3.2,-10.5,170.5,.16),(s*5.6,-9.2,170.9,.3),(s*7.6,-7.2,170.3,.3),(s*9,-6.2,171.4,.04)],n=6,steps=2)
pipe('lip',[(-2.7,-10.5,163.3,.1),(-1,-11.2,163.5,.42),(0,-11.4,163.3,.4),(1,-11.2,163.5,.42),(2.7,-10.5,163.3,.1)],n=7,steps=2)
''')
if crook:
    job.before("# Construct", "bone('GunHand',(-34.6,-5,94.5),(-34.6,-15,94.5),'Hand.R')\nbone('GunHolster',(-23.5,-1,100.5),(-23.5,-1,90.5),'Hips')\n")
    swap("O.object.mode_set(mode='OBJECT')\nrig.show_in_front=False", "arm.edit_bones['GunHand'].align_roll(V((0,0,1)))\narm.edit_bones['GunHolster'].align_roll(V((0,-1,0)))\nO.object.mode_set(mode='OBJECT')\nrig.show_in_front=False")
anims.add(job, anims.ROBBER if crook else anims.PEDESTRIAN)
size = {"Dress": dict(torso=(.88, .9), neck=.82, upper=.8, fore=.82, hand=.88, leg=.86, scale=.955),
        "Crop": dict(torso=(.88, .9), neck=.82, upper=.86, fore=.86, hand=.88, leg=.9, scale=.965),
        "Tourist": dict(torso=(1.1, 1.24), neck=1.12, upper=1.06, leg=1.0, scale=.97),
        "Sport": dict(torso=(1.0, .96), upper=1.12, fore=1.08, leg=1.04, scale=1.03),
        "Jordan": dict(torso=(.98, .98), upper=.98, leg=1.0, scale=.99),
        "Boss": dict(torso=(1.16, 1.14), neck=1.2, upper=1.1, hand=1.12, leg=1.04, scale=1.05),
        "Punk": dict(torso=(.95, .9), neck=.94, upper=1.02, leg=.96, scale=1.02)}.get(v)
if size:
    job.physique(**size)
job.run("outfit_" + v)
