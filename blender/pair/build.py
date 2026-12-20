"""JUST ANOTHER HERO • Character atelier. Run from repo root with Blender 4.3."""
import bpy as b, bmesh, sys, math, random, os
from math import sin,cos,pi,sqrt,atan2,radians
from mathutils.bvhtree import BVHTree
from mathutils import Vector as V,Matrix
from collections import defaultdict
from pathlib import Path
O=b.ops
args=sys.argv[sys.argv.index('--')+1:]
model=args[0]
A=model=='ArmoredHero'
C=model=='Civilian'
P=not A and not C
out=Path.cwd()
O.wm.read_factory_settings(use_empty=True)
b.context.preferences.filepaths.save_version=0
scene=b.context.scene
rng=random.Random(63)
# Coordinates in cm, origin between soles. Front faces -Y.
colors={
 'ink':('05050e','Suit'),'seal':('0e0d19','Suit'),'dark':('181622','Suit'),
 'cloth':('292637','Fabric'),'fold':('363247','Fabric'),'tape':('191824','Fabric'),
 'body':('222132','Suit'),'mask':('211f30','Suit'),'blade':('29283d','Armor'),
 'slate':('39394e','Armor'),'iron':('545469','Metal'),'gun':('737285','Metal'),
 'steel':('a7a7bc','Metal'),'silver':('d8d9eb','Metal'),'milk':('f7f5fc','Paint'),
 'navy':('1a305b','Fabric'),'blue':('0043ff','Energy'),'arc':('009dff','Energy'),
 'ice':('73edff','Energy'),'core':('f2ffff','Energy'),'hair':('211723','Fabric'),
 'skin':('9e573d','Skin'),'skin2':('813c2a','Skin'),'lip':('73332a','Skin'),
 'pierce':('e1ac62','Metal'),'tan':('eacda9','Fabric'),'indigo':('385596','Fabric'),
 'denim':('323551','Fabric'),'glide':('1952dc','Glass'),'heel':('223776','Armor')}
mats={}
for id,(hexv,kind) in colors.items():
 mat=b.data.materials.new(id.capitalize()+'_'+kind)
 mat.use_nodes=True
 mat.diffuse_color=tuple((v/255)**2.2 for v in bytes.fromhex(hexv))+(1,)
 bs=mat.node_tree.nodes['Principled BSDF']
 bs.inputs['Base Color'].default_value=mat.diffuse_color
 bs.inputs['Roughness'].default_value=.33 if kind in ('Armor','Metal') else .64
 if kind=='Metal':bs.inputs['Metallic'].default_value=.35
 if kind=='Energy':
  bs.inputs['Emission Color'].default_value=mat.diffuse_color
  bs.inputs['Emission Strength'].default_value=2.0
 mats[id]=mat
bones={}
def bone(k,a,z,parent=None):bones[k]=(V(a)*.01,V(z)*.01,parent)
for n,i,j,p in [('Hips',96,110,None),('Spine',110,125,'Hips'),('Spine1',125,140,'Spine'),('Spine2',140,155,'Spine1'),('Neck',155,164,'Spine2'),('Head',164,183,'Neck')]:
 bone(n,(0,0,i),(0,0,j),p)
if A:bone('Helmet',(0,0,158),(0,0,184),'Head')
def side(s):return '.L' if s>0 else '.R'
for s in [-1,1]:
 def limb(n,h,t,parent):
  bone(n+side(s),(s*h[0],*h[1:]),(s*t[0],*t[1:]),parent+('' if parent in ('Spine2','Hips') else side(s)))
 limb('Shoulder',(5,0,151),(22,0,147),'Spine2')
 limb('UpperArm',(22,0,147),(31,1,120),'Shoulder')
 limb('ForeArm',(31,1,120),(35,-4,97),'UpperArm')
 limb('Hand',(35,-4,97),(35,-5,87),'ForeArm')
 limb('UpLeg',(9,0,100),(15,-1,62),'Hips')
 limb('Leg',(15,-1,62),(21,1,15),'UpLeg')
 limb('Foot',(21,1,15),(21,-10,5),'Leg')
 limb('Toes',(21,-10,5),(21,-20,5),'Foot')
 if A:
  limb('Wing',(8,14,146),(23,16,153),'Spine2')
  for i in range(4):limb('WingBlade'+str(i+1),(19,17,149-i*2),(75-i*10,19,166-i*11),'Wing')
 for index in range(5):
  x=34.6+(index-1.5)*2.12 if index<4 else 31.5
  prev='Hand'
  for j in range(3):
   name=['Index','Middle','Ring','Little','Thumb'][index]+str(j+1)
   z=89-j*2 if index<4 else 93-j*2
   limb(name,(x,-7+j,z),(x,-6+j,z-2),prev)
   prev=name
# Store editable shells in named meshes. Shared weights at the cuffs and seals.
support=[]
batch=defaultdict(lambda:[[],[],[],[],[]])
def assign(name,binding):
 global group,bind
 group,bind=name,binding
def soft(lower,upper,z,span):
 def weights(v):
  t=min(1,max(0,(v[2]-z)/span+.5))
  t=t*t*(3-2*t)
  return {lower:1-t,upper:t}
 return weights
def geo(mat,v,f,smooth=True):
 vs,fs,ids,shading,weights=batch[group]
 base=len(vs)
 vs.extend([tuple(d*.01 for d in x) for x in v])
 fs.extend([tuple(base+i for i in face) for face in f])
 ids.extend([mat]*len(f))
 shading.extend([smooth]*len(f))
 weights.extend([bind(x) if callable(bind) else {bind:1} for x in v])
def skin(mat,rings,smooth=True):
 n=len(rings[0]);k=len(rings)
 f=[tuple(reversed(range(n))),tuple(range((k-1)*n,k*n))]
 for j in range(k-1):
  for i in range(n):
   a=j*n+i;d=j*n+(i+1)%n
   f.append((a,d,d+n,a+n))
 geo(mat,[p for r in rings for p in r],f,smooth)
def curve(rows,steps):
 if not steps:return rows
 ar=[V(row) if len(row)<=4 else row for row in rows]
 result=[]
 for i in range(len(rows)-1):
  for j in range(steps):
   t=j/steps
   result.append(tuple(v+0.5*t*((w-u)+t*(2*u-5*v+4*w-x+t*(-u+3*v-3*w+x))) for u,v,w,x in zip(ar[max(i-1,0)],ar[i],ar[i+1],ar[min(i+2,len(ar)-1)])))
 return result+[rows[-1]]
def powr(x,p):return math.copysign(abs(x)**p,x)
def loft(mat,rows,n=20,p=.91,steps=0,fx=None,flat=False):
 rings=[]
 for j,(z,x,y,w,d) in enumerate(curve(rows,steps)):
  ring=[]
  for i in range(n):
   a=2*pi*i/n
   xx,yy=x+w*powr(sin(a),p),y-d*powr(cos(a),p)
   ring.append(fx(xx,yy,z,a,j) if fx else (xx,yy,z))
  rings.append(ring)
 skin(mat,rings,not flat)
 if group[:2] in ('04','05','14','08','10','16','17','07','03','09') and mat not in ('ice','arc','core','blue'):
  support.append((group[:2],rings))
def orb(mat,center,radii,n=12,k=8,tilt=0):
 x,y,z=center;w,d,h=radii
 rows=[]
 for i in range(k+1):
  a=(i/k-.5)*3.02
  rows.append((z+h*sin(a),x+tilt*sin(a),y,w*cos(a),d*cos(a)))
 loft(mat,rows,n,1)
def pipe(mat,path,r=.23,n=7,steps=0):
 rings=[]
 path=curve(path,steps)
 base=V((0,1,0))
 for i,pt in enumerate(path):
  axis=(V(path[min(len(path)-1,i+1)][:3])-V(path[max(i-1,0)][:3])).normalized()
  if abs(axis.dot(base))>.98:base=axis.orthogonal().normalized()
  a=axis.cross(base).normalized();base=a.cross(axis).normalized()
  rad=pt[3] if len(pt)==4 else r
  rings.append([V(pt[:3])+rad*(cos(j*2*pi/n)*base+sin(j*2*pi/n)*a) for j in range(n)])
 skin(mat,rings)
def plate(mat,pts,depth=(0,1,0),rim=.08,faceted=False):
 cen=sum((V(p) for p in pts),V())/len(pts)
 d=V(depth)
 layers=[(1,0),(1,1)] if rim==0 else [(1-rim,0),(1,.17),(1,.82),(1-rim,1)]
 rings=[[cen+(V(p)-cen)*f+t*d for p in pts] for f,t in layers]
 skin(mat,rings,not faceted)
def surface(filter):
 vs=[];fs=[]
 for code,rings in support:
  if code not in filter:continue
  n=len(rings[0]);base=len(vs)
  vs.extend([p for ring in rings for p in ring])
  for i in range(len(rings)-1):
   for j in range(n):
    a=base+n*i+j;c=base+n*i+(j+1)%n
    fs.append([a,c,c+n,a+n])
 return BVHTree.FromPolygons(vs,fs)
def band(mat,path,width,axis=(0,1,0),depth=.28):
 # ribbon following an arbitrary curved surface
 n=V(axis).normalized()
 rings=[]
 for i,pt in enumerate(path):
  direction=V(path[min(i+1,len(path)-1)][:3])-V(path[max(i-1,0)][:3])
  v=direction.cross(n).normalized()*(pt[3] if len(pt)>3 else width)*.5
  a=V(pt[:3])
  rings.append([a-v,a+v,a+v+n*depth,a-v+n*depth])
 if group[:2] in ('06','08','10') and 'Propulsion' not in group:
  targets={'06':['04','05'],'08':['08'],'10':['10'],'14':['14'],'15':['14'],'16':['16','14'],'17':['17'],'05':['05','04'],'04':['04']}
  sv=surface(targets[group[:2]])
  layers={'ink':0,'blue':.09,'arc':.18,'core':.27}
  wrapped=[]
  for first,last in zip(rings,rings[1:]):
   count=max(1,math.ceil((first[0]-last[0]).length/.95))
   for j in range(count):
    wrapped.append([u.lerp(v,j/count) for u,v in zip(first,last)])
  wrapped.append(rings[-1])
  for ring in wrapped:
   for j in (0,1):
    a=ring[j]
    hit,_,_,_=sv.ray_cast(a-n*8,n,16)
    if hit is not None:
     # Limit inwards motion at breaks between garment sections.
     if group[:2]=='06':
      x=abs(a.x);z=a.z
      if n.y==1:
       h=max(0,1-abs(z-130)/10)
       ring[j]=a+n*min(h*1.17,max(0,(hit-a).dot(n)-.68))
      else: ring[j]=a+n*min(1.36,max(0,(hit-a).dot(n)-.78))
      ring[3-j]=ring[j]+n*.51
     else:
      ring[j]=a+n*min(1.4,(hit-a).dot(n)-.27-layers.get(mat,0))
      ring[3-j]=ring[j]+n*.45
  rings=wrapped
 # Recess the back of the dark mounting strip into the garment, including
 # at the folds. The lit surface remains a thin, independent inlay.
 if mat=='ink':
  for ring in rings:
   for j in (0,1):
    ring[3-j]=ring[j]+n*(4.2 if group[:2] in ('06','14','16') else 2.4)
 skin(mat,rings,False)
def energy(path,scale=1,axis=(0,1,0)):
 for mat,w,h in [('ink',1.7,.02),('blue',1.64,.12),('arc',1.12,.22),('core',.51,.32)]:
  band(mat,[(*tuple(V(pt[:3])-V(axis)*h),pt[3]*scale*w) for pt in path],1,axis,.14)
def mir(pts,s):return [(s*x,*rest) for x,*rest in pts]
def lr(rows,s):return [(z,s*x,y,w,d) for z,x,y,w,d in rows]
def local(s):
 def L(mat,rows,*args,**kwargs):loft(mat,lr(rows,s),*args,**kwargs)
 def F(mat,pts,*args,**kwargs):plate(mat,mir(pts,s),*args,**kwargs)
 def T(mat,pts,*args,**kwargs):pipe(mat,mir(pts,s),*args,**kwargs)
 def E(pts,*args,**kwargs):energy(mir(pts,s),*args,**kwargs)
 return L,F,T,E
# mask, curls and face
def curls(small=False):
 assign('01 • Coils','Head')
 R=.715 if small else 1.06
 for ring,count,rx,ry,z,r in [(0,13,9.65,9.15,179.2,2.75),(1,10,7.35,6.8,182.1,3.15),(2,6,4,3.2,184,3.0),(3,1,0,0,184.9,2.7)]:
  for i in range(count):
   a=(i/count)*2*pi+ring*.35+rng.uniform(-.08,.08)
   x=rx*sin(a)*R;y=-ry*cos(a)*R
   zz=177+(z-178)*R+1.36*cos(a)+rng.uniform(-1.21,1.21)-(2.6 if small else 0)
   size=r*R*rng.uniform(.84,1.13)
   # rolled clusters with curled ends around the temple
   path=[]
   for j in range(8):
    u=j/7
    t=u*4.8-.6
    f=sin(t)*size*.6
    g=(u-.5)*1.95*size
    path.append((x+f*cos(a)+sin(a)*g,y+f*sin(a)-cos(a)*g,zz-cos(t)*size*.69,size*(.44+.41*sin(u*pi))))
   pipe('hair' if i%4 else 'dark',path,n=9)
   if not ring and cos(a)<.69:
    orb('hair',(x*.91,y*.94,zz-3),(size*.95,size*.99,size*1.15),10,6)
 for j in range(11):
  a=1.3+3.68*j/10
  x,y=sin(a)*9.05,-cos(a)*9.14
  q=.88 if small else 1
  orb('hair',(x*q,y*q,172.77+1.7*cos(a)),(2.24*q,2.13*q,3.3*q),10,6,sin(a)*.51)
  if 1<j<9:orb('hair',(x*q*.92,y*q*.96,168.7+1.26*cos(a)),(1.97*q,1.67*q,2.75*q),10,6)
 orb('hair',(0,.4,176.6 if small else 178.6),(10*R,10*R,6.4*R),18,9)
def face():
 assign('02 • Face','Head')
 loft('skin',[(158.6,0,-5,3.27,4.2),(159.6,0,-4,5.85,6.5),(163,0,-1,8.15,9.7),(168,0,-.1,8.9,10.1),(173,0,.2,9.2,10.1),(179,0,0,8.5,9),(182,0,0,5,6)],24,.88,2)
 for s in [-1,1]:
  L,F,T,E=local(s)
  orb('skin',(s*9,0,167),(1.6,1.8,3),12,7,s*.3)
  orb('skin2',(s*9.8,-1.05,167),(1,1,1.8))
  orb('silver',(s*9.7,-1.75,164.9),(.53,.52,.55))
  F('ink',[(1.45,-10.25,169.2),(3,-9.97,170.5),(5,-9,170.65),(7.5,-6.8,169.9),(6,-8.6,168.7),(3.7,-9.9,168.6)],(0,1.9,0))
  F('milk',[(2,-10.38,169.35),(3.3,-10.04,170),(5,-9.1,170.22),(6.5,-8,169.8),(5.4,-9,169.1),(3.5,-10,168.95)],(0,1,0))
  orb('ink',(s*4,-9.93,169.62),(.94,.47,.76))
  orb('milk',(s*3.8,-10.34,169.94),(.19,.11,.2),8,4)
  F('hair',[(1.1,-10.28,172.25),(1.4,-10.25,171.12),(5.65,-8.95,172.35),(7.6,-6.8,172),(5.5,-9.05,173.4)],(0,1.8,0))
  T('skin2',[(2.2,-10.4,168.6,.045),(4.5,-9.65,168,.13),(6.4,-8,168.5,.04)])
 loft('skin',[(164.7,0,-10.35,1.3,.78),(165.6,0,-10.5,1.95,1.9),(166.8,0,-10.2,1.27,1.55),(170,0,-9.55,.62,.7)],14,.86)
 for s in [-1,1]:orb('lip',(s*1.15,-11.62,165.12),(.6,.25,.25),10,5)
 pipe('lip',[(-3.1,-10.15,163.3,.08),(-1,-10.8,163.25,.31),(1,-10.83,163.13,.29),(3,-10.1,163,.08)],steps=2)
 pipe('ink',[(-3.2,-10.27,163.3,.07),(-1.6,-11,163.23,.15),(1,-11.15,163.12,.16),(3.3,-10.36,163.42,.05)],steps=2)
 pipe('skin2',[(-1.65,-10.75,161.96,.06),(0,-10.72,161.8,.22),(1.54,-10.6,161.84,.06)])
 curls(A)
 if A:
  # The same coiled hair compresses to fit the enclosed helmet.
  assign('01 • Coils', 'Hair')
  bone('Hair',(0,0,171),(0,0,180),'Head')
  batch[group][4][:]=[{'Hair':1} for _ in batch[group][4]]

if not P:face()
if P:
 assign('02 • Cowl','Head')
 loft('mask',[(158.2,0,-6,2.6,4),(159.3,0,-4.7,4.6,6.4),(164,0,-2,7.85,9.6),(170,0,0,10.15,11.3),(176,0,.25,10.65,10.7),(180.9,0,.4,9,9.4),(183,0,0,5,5)],24,.96,2)
 for s in [-1,1]:
  L,F,T,E=local(s)
  F('seal',[(2,-10.5,158.5),(6,-8.6,165),(10,-4,170.2),(8,-3,163),(4,-5,158.8)],(0,2,0))
  T('blade',[(2,-11.1,159.3,.09),(6.1,-9.1,165,.24),(9.65,-4,170,.11)])
  # swept lenses with independently fitted curved blue surrounds
  eye=[(1.25,169.75),(1.95,171),(4,172.9),(6.6,174.35),(8.15,175.12),(7.72,172.35),(6.4,170.27),(4.9,169.57),(2.6,169.41)]
  for mat,f,h in [('ink',1.26,.12),('blue',1.18,.32),('arc',1.04,.49),('core',.9,.63)]:
   pts=[]
   for u,v in eye:
    x=4.6+(u-4.6)*f
    z=171.6+(v-171.6)*f
    pts.append((x,-11.43*sqrt(max(.12,1-(x/10.65)**2))-h,z))
   F(mat,pts,(0,.84,0),.05)
 curls()
if A:
 assign('02 • Retracting shell','Helmet')
 loft('blade',[(156.3,0,-5.7,3,6.6),(158.6,0,-3.3,6.55,9.1),(164.3,0,-.8,9.9,12.1),(171,0,0,11.48,13.1),(177,0,.34,11.44,12.3),(181,0,.42,10.15,11.1),(184.4,0,.5,6,7),(185.6,0,.5,1.65,2)],24,.94,2)
 for s in [-1,1]:
  L,F,T,E=local(s)
  F('seal',[(0,-13.5,169),(6,-12,172.5),(10,-7.7,175.6),(9.45,-8,166.3),(4,-11.45,158.2),(0,-12.7,155.8)],(0,2,0),.12)
  F('dark',[(0,-13.7,167),(8.8,-9.55,171.5),(5.7,-11.7,162.6),(0,-13.6,156.4)],(0,2.5,0))
  # angular illuminated mask
  for col,o,y in [('ink',.8,0),('blue',.7,.25),('arc',.17,.53),('core',-.31,.78)]:
   F(col,[(0,-14.05-y,168.85+o),(4.7,-12.93-y,171+o),(9.75+o*.2,-8.3-y,174.45+o),(8.83,-9.77-y,171.15-o),(5.8,-12.03-y,168.33-o),(2.13+o,-14-y,165.85-o),(0,-14.14-y,161.05-2*o)],(0,.85,0),.025)
  T('ink',[(0,-13.31,170.55,.18),(4.85,-12,172.82,.22),(8.6,-9,175.4,.23),(10.65,-5,178,.15)],steps=2)
  T('ink',[(4.7,-12,172.7,.21),(4.9,-11.46,177,.18),(5.8,-9.35,181.8,.22),(5.3,-4.8,184.2,.18),(4.4,1,184.6,.16),(5,8,182.5,.21),(6,11,178,.19)],steps=2)
  F('body',[(1.8,-12.13,156.3),(4.95,-12.3,162.9),(9.8,-8,168.4),(11.1,-5,163.4),(6,-6.9,157.4)],(0,3,0),.13)
  T('ink',[(3.7,-12,157,.22),(6.7,-11,163.2,.33),(10.6,-6,167.2,.37)])
  T('silver',[(6.6,-9.22,182,.035),(8.8,-7.9,180,.22),(10.5,-6.3,178.3,.14)])
  E([(6.6,-10,181.4,.3),(8.6,-9,179.85,1.25),(10.3,-6.75,177,.77)],.9)
  for x,r,col in [(10.55,1.48,'ink'),(11.12,1.3,'iron'),(11.47,1.18,'dark')]:
   orb(col,(s*x,.6,168),(r,(r+2.2)*1.4,(r+3.6)*1.25),16,10)
  T('iron',[(11.7,-3,169,.14),(12.66,-1,165,.26),(12,2.2,162,.08)])
  T('ink',[(10,6,173,.27),(7,10.5,169,.27),(4,12.4,166.6,.25),(0,12.8,165.7,.25)])
  T('arc',[(10.3,6,172.5,.07),(7.1,10.7,168.7,.26),(3.85,12.3,166,.12)])
 pipe('ink',[(0,-13.55,169.7,.13),(0,-13,175.48,.13),(0,-11.2,180,.14),(0,-6.6,184.7,.13),(0,1,185.7,.12)],steps=2)
assign('03 • Neck','Neck')
loft('skin' if C else 'seal',[(147,0,.8,8,7),(152,0,0,6.8,7),(158,0,0,6,6.9),(166,0,-.5,6.5,6.6)],18)
assign('04 • Core',soft('Spine','Spine1',126,16))
if C:
 loft('indigo',[(108,0,-1,17,11),(111,0,-1,18,11.4),(117,0,-1,17.7,11.2),(136,0,0,19,12),(148,0,0,20,11),(153,0,0,11,9)],22,.86)
else:
 loft('seal',[(106,0,0,13,9),(118,0,0,11.8,8.85),(125,0,0,12.6,9.55),(132,0,0,16.4,11),(140,0,0,19.2,11.9)],24,.82,2)
for i in range(3 if not C else 0):
 z=114+i*6.85;w=5.25+i*1.33;y=-9.6-.88*i
 assign('04 • Core','Spine1' if i>1 else 'Spine')
 plate('blade' if A else 'body',[(-w,y,z+4.85),(-w*.64,y-.33,z+7.1),(0,y-.63,z+7),(w*.64,y-.33,z+7.1),(w,y,z+4.85),(w*.76,y,z+.21),(0,y-.93,z-.2),(-w*.76,y,z+.21)],(0,3,0),.17)
 for s in [-1,1]:
  L,F,T,E=local(s)
  F('body',[(w*.92,y+.24,z+.45),(w+.35,y+.5,z+5),(12+i*2,-5,z+9.4),(11+2*i,-5.3,z+3.4)],(0,4,0),.16)
  if A:E([(w+.64,y+.18,z+1,.21),(w+1,y+.39,z+4.5,.89),(w+1.54,y+.5,z+6.8,.4)])
assign('05 • Mantle','Spine2')
loft('dark' if not C else 'navy',[(130,0,.4,15,10.15),(136,0,0,18.7,11.8),(143,0,0,21.45,12),(148,0,.5,21.4,10.8),(151,0,.4,17.2,9.5),(154,0,.3,10.4,8)],24,.9,2)
for s in [-1,1]:
 L,F,T,E=local(s)
 if not C:
  # curved pectoral fan with a dipped center and swept lateral seam
  L('blade' if A else 'body',[(135.6,7.35,-8.5,6.68,3.55),(137,8.35,-8.7,8.34,4.56),(142,9.4,-8.6,9.52,5.17),(147.65,9.6,-7.7,9.85,4.1),(151,8.8,-5.8,8.56,3.7),(152.6,8.8,-3,5,3.2)],20,.74,2,fx=lambda x,y,z,a,j:(x,y,z+max(0,abs(x)-10)*.29-max(0,5-abs(x))*.12))
  T('ink',[(0,-12.8,135.7,.23),(6,-13.2,135.78,.4),(11,-13.1,136.2,.46),(17,-11.8,139.1,.36),(20,-9.3,143,.22)],steps=2)
  T('seal',[(4,-8.9,152,.33),(10,-10.2,151.1,.27),(16,-9.1,150,.28),(19,-8.5,147.1,.32)],steps=2)
  # back yoke
  F('body',[(0,12.44,145),(10,10.85,151),(20,7.7,148),(16,9,139),(11,10.7,133),(0,12.4,136)],(0,-5,0),.14)
  T('seal',[(0,12.6,134,.36),(9,11.8,132,.4),(16,9.6,137.8,.32)])
 if A:
  F('iron',[(10,-10,151),(13,-9,154),(18,-8.3,153),(23,-5,149),(19,-9,147.35)],(0,5,0),.17)
  T('ink',[(13,-11,151,.28),(16,-12.2,148,.44),(18.5,-11,145.6,.32)])
  E([(0,-12.76,144.6,.8),(4.6,-13,146.7,1.13),(11.45,-12.74,148.26,.45)],1.25)
  for j in range(2):
   z=133-j*3.45
   E([(7.8,-11.7,z-2,1.02),(11.5,-10.46,z-.44,1.84),(15.55,-7.19,z+1.47,1.55)],1.2)
  F('seal',[(8,-11.1,130.1),(18,-7,134),(18,-6.6,131),(12,-8,127)],(0,2,0))
  T('gun',[(11,-9.55,123.7,.06),(13,-8.7,126,.51),(16.6,-5,128.7,.24)])
if A:
 energy([(0,-13.08,145.5,1.5),(0,-13.68,143,.98),(0,-13.65,139.6,.07)])
 assign('06 • Propulsion','Spine2')
 loft('seal',[(118,0,10.4,3,2),(128,0,12.2,6,3.7),(141,0,13.15,12.5,5.33),(148,0,12,10.34,5),(151,0,9,7,4)],14,.68)
 for s in [-1,1]:
  L,F,T,E=local(s)
  F('slate',[(2,18,148),(9,17.35,151),(13.3,15,144),(12,16,140),(5,18.6,134)],(0,-4,0),.18)
  F('iron',[(5,18.9,146),(8,18.15,149),(12,16.95,144),(7.6,18.27,140)],(0,-2,0))
  E([(6.58,19.05,144.9,1.47),(8.87,18.6,142.3,2.2),(8.53,18.5,140.7,.4)],1.5,(0,-1,0))
  F('blade',[(2.8,13,123),(9.5,10.5,129.5),(10.5,8,134),(3.36,17.5,133)],(0,-4,0))
  T('gun',[(5.64,17.9,135,.19),(4.6,16.68,130,.55),(2,13.5,119,.13)])
 plate('slate',[(-4,18.55,147),(4,18.55,147),(2.95,18.55,134),(0,16.45,122),(-2.95,18.55,134)],(0,-3,0),.1)
 for z,h,w in [(145,138,3),(136,130,2.2),(129,124,1.2)]:
  energy([(0,19.17-(145-z)*.095,z,w),(0,19.12-(145-h)*.095,h,w*.65)],1,(0,-1,0))
if P:
 # asymmetrical lightning inlay built from interlocking strokes
 assign('06 • Voltage','Spine2')
 def flash(path,axis=(0,1,0)):
  for mat,expand,offset in [('ink',1.6,0),('blue',1.63,.13),('arc',1.17,.27),('core',.69,.43)]:
   for segment in path:
    band(mat,[(*tuple(V(p[:3])-V(axis)*offset),p[3]*expand) for p in segment],1,axis,.18)
 flash([[(8.5,-12.84,149.3,.34),(10.07,-13.45,146.92,2.4),(4.4,-14.3,139.6,.13)],
        [(4.4,-14.32,139.6,.2),(9,-14.22,142.9,2.15),(16.2,-13.29,145.33,2.1),(18.25,-12.4,145.71,.04)],
        [(17.4,-12.94,145.36,1.74),(14.65,-13.89,141.28,2.27),(9.2,-14.14,133.75,1.85),(1.18,-11.09,120.4,.12)]])
 flash([[(-.15,14.12,149,.2),(1.2,14.18,147.6,2.5),(-6.7,14.05,138,.71)],
        [(-6.7,14.14,138,.72),(-1,14.24,141.4,2.5),(7,14.35,144,.65)],
        [(6.57,14.4,144,1.66),(1.74,14.4,136,2.5),(-6.4,11.1,121.2,.06)]],(0,-1,0))
# crescent collar cut away under the chin
assign('07 • Collar','Spine2')
if not C:
 def collar(mat,r1,r2,rad):
  rr=[]
  for i in range(39):
   f=i/38;a=.23+f*(2*pi-.46)
   k=sin(pi*f)**.33
   def co(h,d):
    return ((10+(6 if P else 4)*h+d)*sin(a),-(9+h*2+d)*cos(a)+h*2,149.8+h*(3.25+(6 if P else 3)*k)+1.75*k)
   rr.append([co(r1,rad-.56),co(r1,rad+.46),co(r2,rad+.46),co(r2,rad-.56)])
  skin(mat,rr)
 collar('seal',0,1,0)
 collar('blade',.05,.89,.44)
 collar('iron' if A else 'arc',.91,1,.14)
 collar('silver' if A else 'ice',.965,1,.31)
 for s in [-1,1]:
  L,F,T,E=local(s)
  F('slate' if A else 'body',[(2,-9,149),(9,-9.35,150.7),(14,-5.66,153.2),(14.94,-2.32,157.4),(7,-8.91,155.5)],(0,1,0),.11)
  if P:E([(3,-9.8,150,.13),(8,-10,153.5,1.26),(14.58,-4.7,157.8,.06)])
if C:
 assign('07 • Varsity','Spine2')
 loft('navy',[(146,0,4,11,9),(151,0,5,16,13),(157,0,5,14,12),(159,0,5,12,10)],20,.91,2)
 loft('indigo',[(151,0,0,12,10),(156,0,0,11,9),(158,0,1,9,8.7)],20,.91,2)
 for s in [-1,1]:
  L,F,T,E=local(s)
  T('milk',[(3,-10.35,153,.24),(4.1,-12.5,145,.36),(4,-12.84,137,.34)],steps=3)
  L('denim',[(106,13,0,6,9),(109,13,0,6.8,12),(118,13,0,7.5,12.7),(134,14,0,8.25,13.4),(143,14,.43,9,14),(150,13,1,9.4,11),(154,11,0,5,7)],20,.74,2)
  T('silver',[(7,-11,108,.23),(6,-12,120,.24),(5,-13,141,.26),(5,-9,153,.28)],steps=2)
  T('navy',[(12,-12,122,1.7),(12,-13.6,139,2.02),(13,-10,150.1,1.8),(13,0,154,2.34),(12,10,151,2.24),(10,12,123,1.52)],n=10,steps=4)
  F('gun',[(9.7,-15.22,132),(14.3,-15.2,132),(14.3,-15.44,135.6),(9.8,-15.31,135.6)],(0,2,0))
  F('navy',[(10.2,-15.7,132.52),(13.8,-15.7,132.52),(13.8,-15.7,135),(10.2,-15.7,135)],(0,2,0))
  T('milk',[(8,-13,115,.41),(18,-11,123,.49)])
 loft('milk',[(105,0,0,17.62,11.6),(109,0,0,18.7,12),(112,0,0,17.6,11.2)])
 loft('navy',[(110,0,14,12,6),(114,0,15,15,7),(139,0,15,15,7),(149,0,14,9,5)],20,.6,2)
 loft('denim',[(113,0,21,11,2),(129,0,21,11,3),(132,0,20,8,3)],16,.62)
# shoulder shells and arms
for s in (-1,1):
 L,F,T,E=local(s)
 def arm(n,bn):assign(n+side(s),bn+side(s))
 arm('08 • Upper arm','UpperArm')
 if C:
  L('denim',[(117,31,1,6.7,7.4),(121,30,1,8,8.4),(125,30,1,7.5,8),(134,27,0,8.5,9),(143,23,0,9.3,10),(149,21,1,8.4,9.8),(152,19,1,4.8,6)],18,.89,2)
 else:
  L('dark',[(118,31,1,4.2,4.8),(123,30,1,5.35,6.5),(129,28.2,0,6.69,7.68),(138,24.5,0,5.5,6),(146,22,0,5.4,6.8)],18,.98,2)
  L('body',[(123,30.45,-3.6,2.35,2.41),(126,29.3,-3.7,4.75,3.17),(133,26.2,-2.96,5.9,4.41),(137,25,-2.2,4.3,3.05)],16,.9,2)
  L('body',[(134,25,0,5.3,8.22),(137,24.2,0,7.4,9.3),(144,22.1,.1,7.98,9.56),(149,20.65,0,6.95,7.99),(152,19.25,0,3.2,4.3)],20,.94,2,fx=lambda x,y,z,a,i:(x,y,z-abs(x*.26)+5.9))
  T('ink',[(18,-9.5,141,.15),(22.2,-9.8,139,.35),(28,-7.8,136,.44),(31.3,-2,133.6,.22)],steps=2)
  E([(24,-6.89,133,.09),(30.9,-6.5,136.8,1.04),(29,-7.91,130,1.48),(33,-5.3,125,.06)],1)
  E([(26,6.86,131,.22),(30,6.39,134,1.45),(31,7.01,129,1.19),(34,5.8,126,.22)],.84,(0,-1,0))
 if A:
  L('seal',[(132.8,27.5,.1,6.3,7.5),(135,27.25,.1,7.9,10.3),(140,25,0,9.6,11.47),(146.5,23.3,0,9.3,11.1),(151.7,21,0,6.44,8.1),(154.3,19,0,3,3.88)],16,.79,2)
  for d in [-1,1]:
   def pa(col,pts):F(col,[(x,d*y,z) for x,y,z in pts],(0,-d*4,0),.105,True)
   pa('blade',[(18,9,148),(24,11.7,149),(32,9,143),(34.7,6,136),(29,10,134),(20,11.5,138)])
   pa('gun',[(17,8.6,152),(22,9,153.1),(28,10.85,150),(33,8.35,144),(34.75,6.94,138),(31,10.58,136),(26.4,12.35,142),(18.9,11,146)])
   pa('steel',[(19.3,9.6,152.9),(23.3,11.12,152.41),(28.73,11.52,149.4),(26.15,12.52,146.53),(20.1,11.6,149)])
   pa('silver',[(27.21,12.4,146),(29.44,11.88,148.25),(33,9.32,144),(34.9,7.73,138.05),(31.63,10.55,137.4)])
   pa('slate',[(17.89,10.4,146.8),(24.63,12.52,144.54),(29.6,11.54,137.63),(25.55,12.61,138.26),(19,11.6,140.4)])
   T('ink',[(18.5,d*11,147,.14),(26.5,d*12.7,145,.26),(31.22,d*11.2,136.55,.25)])
  L('slate',[(138,32,.1,2.76,6.45),(143,30,.1,4.48,7.4),(149,26,.1,4.65,6.2),(152,23,0,2.6,4)],12,.81)
  T('steel',[(35,0,139,.48),(35,-1,143,.64),(30,-1,149,.69),(24,0,153,.51)],steps=2)
 assign('09 • Elbow'+side(s),soft('ForeArm'+side(s),'UpperArm'+side(s),120,9))
 L('seal' if not C else 'denim',[(114,32,0,4.7,4.7),(119,31,1,5.12,5.86),(124,30.8,1,4.86,5.6)],16,1,2)
 arm('10 • Vambrace','ForeArm')
 if C:
  L('denim',[(97,35,-4,4.67,5),(102,35,-3,6.3,6.3),(108,34,-1,7.2,7.25),(112,33,-.4,7.7,8.1),(115,32,0,7,7.8),(118,31,0,8.8,8.1),(122,31,0,7.8,8)],16,.89,2,fx=lambda x,y,z,a,i:(x,y,z+1.2*sin(i*.66+a)))
  L('tape',[(96,35,-4,4.7,5),(101,35,-3,5.31,5.43)])
 else:
  L('body',[(96,35,-4,3.3,3.73),(101,34.6,-3.55,3.92,4.31),(107,34,-2,5.48,5.3),(113,33,-.1,6.51,6.43),(118,31.2,.55,5.51,5.27),(121,30,.34,3.3,3.84)],18,.92,2)
  T('ink',[(31.7,-6,117,.13),(35,-6.7,110,.34),(35,-7.66,104,.4),(36,-8.02,97.92,.17)],steps=2)
  E([(34,-5.41,120.25,.09),(37.66,-5.03,112.36,1.26),(36.34,-7.53,108,1.36),(36.64,-8,100,.09)],1.05)
  T('arc',[(38,3.55,112,.12),(36,4.44,109,.47),(35,2.9,103,.05)])
  if A:
   L('blade',[(99,34.6,-3.51,4.5,4.78),(106,34,-2,6.64,6.7),(113,33.3,0,7.85,7.49),(118,32,0,5.76,6.1),(121,32.5,.22,3.31,3.18)],12,.8)
   F('iron',[(28,-6,114),(30,-6.25,120.8),(35,-6.65,122),(40,-5.6,115),(36.34,-8.53,110.8),(32.3,-8.95,113)],(0,4,0))
   F('steel',[(30.6,-7.13,117),(33.7,-7.6,121),(38.68,-6.55,115),(35.62,-8.85,110),(31.88,-9.11,113)],(0,2,0),.14,True)
   F('gun',[(28.3,-5.88,112.32),(31,-8.3,113),(35.17,-9,108.47),(34.7,-8.83,99),(31.65,-7.6,99.5)],(0,4,0))
   F('seal',[(35.88,-9.24,109.4),(40,-6,114.5),(40.34,-6,108.5),(37.85,-7.4,99.52),(35,-9.12,99.6)],(0,3,0))
   E([(38.9,-7.8,112,.23),(37.14,-9.7,108,1.73),(36.65,-9.48,101.56,1.12)])
   F('iron',[(26,5.6,116),(33,8.14,119),(40,5,112),(36,6.45,106),(30,5.72,109)],(0,-4,0))
   T('silver',[(40,1,107,.12),(41.5,-1,113,.62),(37,-1,120,.45)],steps=2)
  L('ink',[(94.7,35,-4,4.78,4.9),(95.5,35,-4,5.05,5.4),(98.6,35,-4,5.14,5.53),(99.5,35,-4,4.51,5)],16,.84)
  L('iron' if A else 'blade',[(96,35,-4,5.13,5.48),(98,35,-4,5.16,5.5)],16,.86)
  F('gun',[(32.8,-9,96),(32.9,-9,98),(35.1,-9.56,98.13),(35.11,-9.57,96)],(0,1,0))
 arm('11 • Palm','Hand')
 hand='skin' if C else 'dark'
 L(hand,[(87.42,35,-4.61,4.1,3.24),(89,35,-5,4.83,3.65),(93,35,-4.7,4.14,4),(97,35,-4,3.21,3.4)],16,.84,2)
 if not C:
  F('blade',[(31.02,-7.2,90),(32.5,-8.5,94.6),(37.9,-8.64,94),(39.2,-7,89),(37.65,-8,87.2),(32.1,-8.61,87.8)],(0,2,0))
  E([(36.6,-8.96,94,1.04),(36.98,-9.16,90.7,1.38)],.88)
  E([(34,-9.17,93,.13),(34,-9.18,89.6,.98)],.72)
 for j in range(4):
  x=35.08+(j-1.5)*2.19
  y=-7.22+abs(j-1.5)*.4
  z=89.41+abs(j-1)*.48
  for k in range(3):
   arm('12 • Fingers',['Index','Middle','Ring','Little'][j]+str(k+1))
   u=1.07-.085*k
   pts=[(x,y,z),(x+.05,y-.4,z-2.8),(x-.22,y+1.15,z-4.8),(x-.56,y+3.23,z-4.52)]
   a,v=pts[k:k+2]
   T('skin' if C or (P and k==2) else ('body' if k==0 else 'seal'),[(*a,u*.72),(*tuple(V(a).lerp(V(v),.22)),u),(*tuple(V(a).lerp(V(v),.81)),u),(*v,u*.73)],n=9)
   if k==0 and not C:T('iron' if A else 'blade',[(x,y-1.1,z-.6,.69),(x,y-1.23,z-1.57,.79)],n=7)
 for j in range(3):
  arm('12 • Fingers','Thumb'+str(j+1))
  a,v=[(32.5,-5.6,92.56),(30.5,-7.2,90.72),(30.45,-8.6,88.37),(32,-8.82,86.75)][j:j+2]
  T(hand if not (P and j==2) else 'skin',[(*a,1.24),(*tuple(V(a).lerp(V(v),.5)),1.44),(*v,1.01)],n=10)
# waist
assign('13 • Harness','Hips')
loft('dark' if A else 'cloth',[(93.5,0,0,10.1,7.5),(98,0,0,14.92,10.27),(106,0,0,15.4,10.65),(114,0,0,13,9.7),(117,0,0,12,8.61)],22,.85,2)
loft('ink',[(110.2,0,0,14.5,10.6),(111.12,0,0,15,11),(116.63,0,0,14.76,10.85),(117.1,0,0,14,10.33)],24,.84)
loft('iron' if A else 'blade',[(111.2,0,0,15.22,11.25),(116.11,0,0,15.02,11.03)],24,.84)
for s in [-1,1]:
 L,F,T,E=local(s)
 for x,y in [(4.83,-10.7),(12.6,-6.8)]:
  F('seal',[(x-1.1,y-.5,110),(x+1.32,y,110),(x+1.23,y,117.13),(x-1.05,y-.55,117.04)],(0,2.4,0))
  T('gun',[(x-.63,y-.67,111,.12),(x-.67,y-.7,116.15,.12)])
 F('iron',[(6.85,10.64,111),(10.6,8.87,110.7),(10.6,8.87,116.1),(6.85,10.6,116.3)],(0,-2,0))
if not C:
 for col,w,z,d in [('ink',4.8,4.1,-11.64),('silver',4.36,3.37,-12.08),('gun' if A else 'dark',3.74,2.74,-12.46)]:
  plate(col,[(-w,d,114+z),(-w*.77,d,114-z),(w*.79,d,114-z),(w,d,114+z)],(0,1.62,0),.12)
if A:
 plate('blade',[(-7,-10.5,109),(0,-12.36,108),(7,-10.5,109),(5,-11.13,99),(0,-10,94),(-5,-11.13,99)],(0,4.3,0),.17,True)
for s in (-1,1):
 L,F,T,E=local(s)
 def leg(n,bn):assign(n+side(s),bn+side(s))
 if not A:
  # asymmetrical pleats and stacked fabric above gathered ankle
  def trousers(x,y,z,a,j):
   rumple=min(1,max(0,(73-z)/31))
   w=.48*sin(a*5+z*.16)+.39*cos(3*a-z*.08)
   z+=rumple*(2.95*sin(a+j*1.43*s)+1.8*sin(2*a+.2*j))+.64*sin(a*2+z)
   return x+w*sin(a),y-w*cos(a),z
  assign('14 • Cargo'+side(s),soft('Leg'+side(s),'UpLeg'+side(s),62,20))
  L('cloth',[(28.7,21,1,6.25,6.37),(31,21,1,9,9.2),(34.4,20,0,11.86,11.26),(39.8,20,.6,9.5,10.6),(46.4,19.3,.4,14.96,12.15),(51.5,19,0,13,12.2),(59.5,17.4,-.75,12.4,12.1),(71,15.87,.11,11.71,11.61),(85,12.6,.2,11.54,11.6),(96,10.3,.2,10.5,11.23),(105,8.86,0,8.18,10.1),(112,7.45,0,6.86,8.88)],24,.84,0,trousers)
  leg('15 • Cargo pockets','UpLeg')
  T('dark',[(4,-10,110,.32),(7,-11.1,99,.4),(14,-11.4,88,.35),(18,-11,76,.23)],steps=2)
  T('seal',[(9,-8.1,110,.12),(12,-9.78,102,.34),(19,-7.34,94,.55)])
  F('tape',[(17,-11,87),(25,-7,88),(28.55,-6,69),(18.6,-11.35,68)],(0,11,0),.065,True)
  F('cloth',[(18.06,-11.35,85.43),(25.44,-7.62,86.19),(27.93,-7,70.41),(19.1,-11.68,69.43)],(0,1.9,0),.07)
  F('seal',[(16.92,-11.87,89.3),(26.64,-7,90.4),(27.23,-7.84,83.24),(17.74,-12.14,82.53)],(0,14,0),.12,True)
  F('fold',[(17.6,-12.15,88.68),(26.26,-7.94,89.41),(26.73,-8.31,84.3),(18.11,-12.68,83.18)],(0,2.1,0),.085,True)
  T('iron',[(19,-11.97,88.73,.15),(26.3,-8.4,89.22,.22)])
  if P and s==-1:
   F('tape',[(12.5,-10.21,103),(20,-6,104),(23.5,-7,95),(14.08,-12.1,94)],(0,12,0))
   F('iron',[(12.8,-11.3,102.83),(20.71,-7.75,103.44),(21,-7.1,101.78),(13,-11.55,101.28)],(0,5,0))
   flash([[(-7,-11.64,104,.2),(-14,-12.35,87.87,1.05)],[(-14.1,-12.35,87.4,.71),(-7.73,-11.74,93.8,1.8)],[(-8.55,-11.79,93.7,2.01),(-11.74,-12.5,78.6,1.2),(-13.51,-12.87,68,.03)]])
  if P and s>0:
   for col,h,w,d in [('ink',6,12.3,12.76),('tape',4.71,12.74,13)]:
    L(col,[(80-h*.5,14,0,w,d),(80+h*.5,14,0,w,d)],20,.84,fx=lambda x,y,z,a,j:(x,y,z+.17*(x-14)))
   F('steel',[(14,-13.3,77.3),(21,-12.37,78.4),(21,-12.5,83.76),(14,-13.5,82.73)],(0,2,0))
   F('seal',[(14.7,-13.56,78),(20.2,-12.66,79),(20.11,-12.72,82.88),(14.7,-13.92,82.14)],(0,.9,0))
  leg('16 • Fold','Leg')
  # crisp, tapered diagonal fold shadows
  T('dark',[(8.5,-9.21,65,.12),(16.71,-13.25,55.7,.44),(24.11,-11.4,51,.17)],steps=2)
  F('dark',[(10,-11.6,46),(14,-13.07,48.63),(26,-11.56,59.44),(21,-12.78,52.04)],(0,2,0),.025)
  F('dark',[(14,-10.3,34),(24,-12,42),(30,-7,44.7),(21,-11,36)],(0,2,0),.02)
  if P and s<0:
   flash([[(-15,-13,55,.07),(-27.2,-11.86,39.32,2.14)],[(-27.11,-11.96,39.23,.2),(-20,-13.07,43.69,2.2)],[(-20,-13.07,43.69,2.26),(-19.06,-12.56,32.36,1.25),(-14,-10.78,38.88,.08)]])
  if P and s>0:
   flash([[(14,12.6,52,.05),(24.16,13.11,39.55,1.54)],[(24.47,13.19,39.5,.45),(19.17,13.34,41.1,1.96)],[(19.17,13.34,41,1.67),(21.61,12.38,32,.06)]],(0,-1,0))
  L('tape',[(26,21,1,5.94,6.42),(30.34,21,1,6.8,7.8),(32,21,1,6.47,7)])
  L('seal',[(13,21,1,5.13,5.47),(25,21,1,5.7,6),(29,21,1,6.4,6.6)])
 else:
  leg('14 • Cuisses','UpLeg')
  L('seal',[(61,15,-1,5.8,6.3),(67,14.9,-.8,7.07,8.5),(84,11,0,9.82,10.34),(98,9.23,0,9.8,10.65),(105,8,0,7.8,9.85)],18,.91,2)
  L('body',[(66.7,15,-3,5.51,6.75),(72,14.63,-2.8,7.3,7.82),(87,12.7,-1,9.04,10.28),(97,10.52,0,9.21,10.7),(104,9.45,0,6.35,8.7)],16,.8,2)
  F('blade',[(9,-11.17,97),(15,-10.8,98),(19.58,-8.48,91.27),(17.38,-11.8,78),(13,-11.28,70),(9.5,-11.43,79.42)],(0,3,0),.11,True)
  T('ink',[(10,-11.33,94,.26),(8.33,-11.27,87,.38),(11.42,-11.2,77,.3),(14.5,-10.81,71,.2)])
  F('seal',[(11.2,-10.8,110),(17,-8.3,108.7),(23.1,-6,93.5),(17,-11.78,91.9),(11,-11.66,96.6)],(0,12,0),.085,True)
  F('gun',[(14.45,-10.9,109),(18.5,-8.9,105),(22.7,-7.81,94),(17.42,-12.64,93.24),(12.32,-12.3,98)],(0,4.2,0),.075,True)
  F('steel',[(13.04,-12.6,98.56),(17.51,-12.33,102.7),(21,-10,96),(17.32,-13.04,93.75)],(0,2.55,0),.14,True)
  F('slate',[(13.85,10.48,105),(20.26,8,101),(21.88,7.2,92),(16.76,10.5,91),(11,11,96)],(0,-5,0))
  if s>0:
   for col,h,w,d in [('ink',6,9.39,11.16),('slate',4.65,9.62,11.55)]:
    L(col,[(79-h*.5,13.25,-1,w,d),(79+h*.5,13.25,-1,w,d)],20,.88,fx=lambda x,y,z,a,j:(x,y,z+.37*(x-13.25)))
  else:
   F('ink',[(17,-9.8,86),(22,-7,86),(23,-6.4,73),(17.63,-10,71)],(0,10,0))
   E([(19.44,-9.8,83,1.73),(20,-9.46,73.8,1.56)],1.3)
   E([(20.38,7.3,85,1.31),(20,8.4,75,1.64)],1.45,(0,-1,0))
  leg('15 • Poleyn','Leg')
  orb('ink',(s*15,-1,62),(7.4,8.04,7.72),16,10)
  for u,c in [(0,'iron'),(.32,'seal')]:
   orb(c,(s*(21.68+u),-.55,62),(.93,4.27-u*2,4.86-u*2))
  F('ink',[(6.44,-6.81,62.62),(10.46,-10.3,70.5),(17.65,-11.57,72.23),(23,-6.51,64.2),(19.2,-9.38,51.65),(14.03,-10.85,50.82)],(0,9.2,0),.095,True)
  F('steel',[(7.79,-7,62.36),(11.23,-11.32,69.65),(17.64,-11.98,71.51),(21.95,-7.5,64.1),(18.67,-10.4,53.1),(14.76,-11.3,52.25)],(0,4.4,0),.12,True)
  F('slate',[(11.52,-11.6,62.2),(17.51,-12.16,63.1),(20.51,-9.7,62.1),(17.81,-11.61,54.68),(14.7,-11.96,54.71)],(0,3.8,0),.06,True)
  F('gun',[(11.66,-11.56,69.45),(17,-12.5,70.59),(17.51,-12.44,63.1),(11.4,-12,62.85)],(0,2,0),.09,True)
  leg('16 • Greaves','Leg')
  L('dark',[(14.8,21,1,5,6),(24,20.5,1.25,6.56,7.1),(43,18,1.17,9.1,10.2),(51,17,0,9.45,9.71),(57.5,15.7,-.2,6,7)],18,.85,2)
  F('blade',[(9,-7.36,54),(15.8,-10.12,49.62),(22,-8.35,52),(23.3,-7.44,37.56),(20.32,-7.8,23.33),(16.23,-6.56,24.06)],(0,5.3,0),.09,True)
  F('iron',[(20,-8.17,53.47),(21.55,-7.12,58.67),(26.34,-4.71,53.3),(28,-2.57,44.7),(22.7,-8.29,40.47)],(0,10,0),.14,True)
  F('seal',[(20.6,-8.78,42.5),(26,-6.26,45.8),(26,-5,25),(21,-8.21,22)],(0,4,0))
  E([(22.43,-8.91,40,.18),(23.8,-8.45,36.4,1.48),(24,-7.27,26.2,1.17)],1.25)
  T('steel',[(26.43,-4,52,.13),(27.46,-2.88,47,.51),(27.33,3,45,.38)])
  T('arc',[(26.32,1,40,.1),(26.18,.1,34,.69),(26.51,.8,26,.36)],steps=2)
  F('slate',[(11,7.25,54),(17,10.9,52),(24.4,8.1,55.5),(25,8,44),(18,11.56,37),(13,9.07,42)],(0,-5.64,0),.15)
  E([(18,11.85,41,.21),(18.73,11.54,36.86,1.21),(20.22,9.42,25.58,1.53)],1.1,(0,-1,0))
  T('gun',[(10.13,-7.75,55,.09),(14.54,-10.76,49.4,.63),(18.81,-10.5,49.8,.58),(22,-8.78,54,.1)])
 # Swept heel, toe spring, raised tongue and split sole
 leg('17 • Sabatons' if A else '17 • High tops','Foot')
 def shoe(x,y,z,a,i):return (x-s*min(0,y+1)*.145,y,z+max(0,-y-18)*.135)
 def boot(mat,rows,n=20,p=.69,steps=0):L(mat,rows,n,p,steps,fx=shoe)
 boot('ink',[(.06,21,-6,8.83,15.27),(.56,21,-6,9.38,15.71),(2.1,21,-6,9.53,15.77),(3,21,-6,9.14,15.55)])
 boot('iron' if A else 'silver',[(1.84,21,-6,9.52,15.81),(3.96,21,-6,9.63,15.64),(5.26,21,-6,9.29,15.35)])
 boot('dark' if not C else 'navy',[(4.37,21,-6,9.27,15.4),(7.27,21,-6,8.97,14.88),(9.84,21,-4.12,8.42,13.04),(13.81,21,-1,7.7,10.1),(17.1,21,.21,7.24,8.57),(23.43,21,.8,6.87,7.99)],20,.82,2)
 boot('ink',[(17,21,.13,7.76,8.98),(19,21,0,8.3,9),(23,21,1,7.5,8.59),(24,21,1,6.95,7.7)])
 if A:
  boot('iron',[(14,21,-.66,8.87,10.07),(16.72,21,-.4,9.19,10.85),(23,20.85,.41,7.72,9.4),(24.25,20.44,.53,7.11,8.8)],12,.77)
  F('steel',[(14.71,-9.87,16.02),(19.52,-10.13,24.3),(25.65,-9.08,24),(29.18,-6.8,16.77),(25,-11.92,14.45),(19,-11.98,13.7)],(0,4,0),.12,True)
  F('gun',[(15.7,-10.91,16),(19.61,-10.66,23.85),(22.4,-12.44,15.65),(19.03,-12.25,14.33)],(0,2,0),.06,True)
  E([(18,-19,6,.22),(19.33,-17.42,9.75,1.54),(19.5,-12.22,13.2,1.41)],1.2)
  E([(20,-12.59,12.87,.78),(26,-12,12.87,1.06)])
  F('steel',[(14.74,-19.41,2.34),(17.33,-21.76,6.83),(26.57,-22,6.93),(32.49,-19.17,3),(28.37,-22,2.7),(24.55,-22.65,4.33),(20.72,-22.6,4.33),(18.41,-22.43,2.25)],(0,4,0),.055,True)
  T('arc',[(16.2,-15,8,.43),(17.2,-16.87,10.2,.79),(18.6,-14.47,12.41,.76)])
  T('arc',[(30.11,2.3,5,.34),(30.79,-4,6.73,.81),(30.33,-11,9.6,.47)])
  T('arc',[(23.54,-18.65,9.44,.4),(26.2,-18.56,8.46,.73),(30,-15,6.25,.81)])
  T('silver',[(29.27,-14,5,.26),(30.28,-11,4,.56),(30.12,-3.7,3,.24)])
  T('blue',[(17.68,-21.32,4.8,.16),(23.21,-22.06,5.3,.47),(28.26,-21.7,4.61,.16)])
  E([(17,9.65,7,1.53),(22,10.1,8.66,2.1),(26,8.66,7,1.6)],1,(0,-1,0))
 else:
  boot('body' if P else 'milk',[(15.62,21,.1,7.84,9.56),(17.7,21,0,8.12,9.66),(20.1,21,0,8.55,10),(21.17,21,.3,8.21,9.47)])
  F('heel' if P else 'indigo',[(16,-9,16),(26.86,-9.78,16),(26.84,-9.43,21),(16.64,-9,21)],(0,3,0))
  for j in range(4):
   y=-17.8+j*2.34;z=9.14+j*1.74
   T('silver' if C else 'blade',[(17.41,y+.97,z-.36,.45),(23,y-.43,z+.17,.52),(28.1,y+1,z-.65,.4)],steps=3)
  T('milk' if C else 'arc',[(18.21,-10.22,18.27,.44),(22,-10.64,18.31,.58),(26.44,-10.15,18.22,.41)],steps=2)
  T('silver' if C else 'ice',[(17,-19.67,6.85,.24),(22.13,-20.9,7.65,.57),(29.8,-18.18,6.64,.41)],steps=2)
  T('milk' if C else 'arc',[(14.46,-5.75,8.44,.13),(14.1,-4.61,11.32,.77),(15.66,-11.9,7,.61)])
  T('milk' if C else 'arc',[(28.86,3,12,.31),(30.22,-4,7.15,.86),(30,-8.18,9.61,.72),(29.91,-10.4,7.76,.41)])
  T('milk' if C else 'blue',[(16.32,9,12,.42),(20.6,9.4,13,.74),(25.82,8.47,12.37,.36)],steps=2)
if A:
 for s in (-1,1):
  L,F,T,E=local(s)
  assign('18 • Hinge'+side(s),'Wing'+side(s))
  F('seal',[(7,16,142),(13,16,151),(31,16,157),(45,16,156),(28,16,148),(13,16,140)],(0,6,0),.13,True)
  F('gun',[(9,15.6,146),(15,15.6,151),(40,15.6,157),(28,15.6,153)],(0,6.75,0),.06,True)
  F('blade',[(12,15,145),(23,15,153),(50,15,157),(30,15,151),(19,15,145)],(0,8,0))
  for i in range(4):
   assign('19 • Pinion '+str(i)+side(s),'WingBlade'+str(i+1)+side(s))
   u=89-i*10;z=169-i*11.8;v=149-i*2.5;y=17.44+i*.43
   F('heel',[(15,y,v),(u,y,z),(u-9,y,z-6.8),(19,y,v-5)],(0,1.4,0),.07,True)
   F('blue',[(16,y-.25,v),(u,y-.25,z),(u-11,y-.25,z-5.8),(21,y-.25,v-4.13)],(0,1.95,0),.03,True)
   for f in [-.55,1.96]:
    T('arc',[(20,y+f,v,.34),(u-7,y+f,z-1.42,.63),(u,y+f,z,.08)],n=6)
    T('ice',[(22,y+f,v,.14),(u-7,y+f,z-1.13,.43),(u,y+f,z,.09)],n=6)
# Construct, preserve named parts in source and bind
arm=b.data.armatures.new('Hero_Skeleton')
rig=b.data.objects.new(model,arm)
scene.collection.objects.link(rig)
b.context.view_layer.objects.active=rig
rig.select_set(True)
O.object.mode_set(mode='EDIT')
for name,(h,t,parent) in bones.items():
 j=arm.edit_bones.new(name);j.head=h;j.tail=t
 if parent:j.parent=arm.edit_bones[parent]
O.object.mode_set(mode='OBJECT')
rig.show_in_front=False
arm.display_type='STICK'
meshes=[]
for group,(verts,faces,ids,smooth,weights) in batch.items():
 obj=b.data.objects.new(group,b.data.meshes.new(group))
 scene.collection.objects.link(obj)
 me=obj.data;me.from_pydata(verts,[],faces)
 me.update()
 names=list(dict.fromkeys(ids))
 for name in names:me.materials.append(mats[name])
 for poly,id,flag in zip(me.polygons,ids,smooth):
  poly.material_index=names.index(id)
  poly.use_smooth=flag
 bm=bmesh.new();bm.from_mesh(me)
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 for edge in bm.edges:
  if edge.calc_face_angle(0)>1.01:edge.smooth=False
 bm.to_mesh(me);bm.free()
 for i,weight in enumerate(weights):
  for bone_name,w in weight.items():
   assert bone_name in bones
   if w>.000001:
    vg=obj.vertex_groups.get(bone_name) or obj.vertex_groups.new(name=bone_name)
    vg.add([i],w,'REPLACE')
 obj.modifiers.new('Bind','ARMATURE').object=rig
 obj.parent=rig;meshes.append(obj)
# Local pose keys expressed in the axes of the shared rest rig
rig.animation_data_create()
scene.render.fps=24;scene.frame_start=1;scene.frame_end=73
def key(j,f,x=0,y=0,z=0,k=1):
 q=rig.pose.bones[j]
 r=q.bone.matrix_local.to_3x3()
 q.rotation_quaternion=(r.inverted()@Matrix.Rotation(radians(x),3,'X')@Matrix.Rotation(radians(y),3,'Y')@Matrix.Rotation(radians(z),3,'Z')@r).to_quaternion()
 q.scale=(k,k,k);q.keyframe_insert('rotation_quaternion',frame=f);q.keyframe_insert('scale',frame=f)
def mechanical(f,open=0,retract=0):
 if not A:return
 key('Helmet',f,k=1-.999*retract)
 key('Hair',f,k=.92+.3*retract)
 for s in [-1,1]:
  key('Wing'+side(s),f,y=s*75*(1-open),k=.001+.999*open)
  for i in range(4):key('WingBlade'+str(i+1)+side(s),f,y=s*(2-i)*12*(1-open))
def action(name):
 a=b.data.actions.new(name)
 a.use_fake_user=True
 rig.animation_data.action=a
 return a
idle=action('Idle')
for i in range(5):
 f=1+i*18;v=sin(i*pi/2)
 mechanical(f)
 key('Spine2',f,x=-1.3*v)
 key('Head',f,x=1*v,z=-2*v)
 for s in [-1,1]:
  key('UpperArm'+side(s),f,x=-2*v,y=-s*1.14*v)
  key('ForeArm'+side(s),f,x=-3-2*v)
  key('Foot'+side(s),f,z=13*s)
  key('Hand'+side(s),f,z=-13*s)
if A:
 deploy=action('Wings')
 for f,o in [(1,0),(6,.16),(14,1),(25,1)]:mechanical(f,o)
 retract=action('Unseal')
 for f,o in [(1,0),(6,.12),(16,1),(25,1)]:mechanical(f,0,o)
rig.animation_data.action=idle;scene.frame_set(1)
b.context.view_layer.update()
if 'export' in args:
 # packed atlas per hero
 O.object.select_all(action='DESELECT')
 for obj in meshes:obj.select_set(True)
 b.context.view_layer.objects.active=meshes[0]
 O.object.mode_set(mode='EDIT');O.mesh.select_all(action='SELECT')
 O.uv.smart_project(angle_limit=1.1,island_margin=.00026,scale_to_bounds=True)
 O.object.mode_set(mode='OBJECT')
 # Combine temporary duplicates for a material-batched GLB
 O.object.duplicate()
 export_obj=b.context.view_layer.objects.active
 O.object.join()
 me=export_obj.data
 bm=bmesh.new();bm.from_mesh(me)
 print('AUDIT',model,len(me.vertices),len(me.polygons),len(me.loop_triangles),'triangles',len(bones),'bones',sum(not e.is_manifold for e in bm.edges),'open edges',sum(f.calc_area()<1e-12 for f in bm.faces),'tiny faces',sum(abs(1-sum(g.weight for g in v.groups))>.00001 for v in me.vertices),'invalid weights',flush=True)
 bm.free()
 export_obj.name=model+' • Skin'
 rig.select_set(True)
 O.export_scene.gltf(filepath=str(out/'game/assets/heroes'/f'{model}.glb'),export_format='GLB',use_selection=True,export_animation_mode='ACTIONS',export_force_sampling=True,export_anim_slide_to_zero=True)
 import runpy
 runpy.run_path(str(out/'blender/pair/initial_pose.py'))['set_idle'](out/'game/assets/heroes'/f'{model}.glb')
 b.data.objects.remove(export_obj,do_unlink=True)
 b.context.view_layer.objects.active=rig
# Studio cel material. Three discrete diffuse bands, ink grazing edges and two kickers.
for name,(hexcode,kind) in colors.items():
 mat=mats[name]
 if kind=='Energy':
  bs=mat.node_tree.nodes['Principled BSDF']
  bs.inputs['Emission Strength'].default_value=2.42 if name=='core' else 1.08
  continue
 tree=mat.node_tree
 def node(typename,x,y):
  a=tree.nodes.new('ShaderNode'+typename);a.location=(x,y);return a
 def link(src,dst):
  if hasattr(src,'is_output'):tree.links.new(src,dst)
  else:dst.default_value=src
 def dot(a,v,x,y):
  d=node('VectorMath',x,y);d.operation='DOT_PRODUCT'
  link(a,d.inputs[0]);link(v,d.inputs[1])
  return d.outputs[1]
 def mathop(op,a,v,x,y):
  d=node('Math',x,y);d.operation=op
  link(a,d.inputs[0]);link(v,d.inputs[1]);return d.outputs[0]
 geo=node('NewGeometry',-1750,750)
 normal=geo.outputs['Normal'];view=geo.outputs['Incoming']
 rgb=mat.diffuse_color[:3]
 r=node('ValToRGB',-1030,1170)
 ramp=r.color_ramp;ramp.interpolation='CONSTANT';ramp.elements.remove(ramp.elements[1])
 for j,(at,scale,add) in enumerate([(0,.31,.00041),(.09,.72,.0014),(.48,1.15,.0027),(.84,1.61,.008),(.971,1.76,.019)]):
  if name in ('ink','seal'):add*=.14
  e=ramp.elements.new(at) if j else ramp.elements[0]
  e.color=tuple(k*scale+add for k in rgb)+(1,)
 keylight=dot(normal,(-.61,-.43,.68),-1340,1260)
 filllight=dot(normal,(.44,.48,.48),-1340,1020)
 link(mathop('MAXIMUM',keylight,filllight,-1150,1320),r.inputs[0])
 val=r.outputs[0]
 def mix(value,fac,col,x,y):
  m=node('MixRGB',x,y);link(fac,m.inputs[0]);link(value,m.inputs[1]);link(col,m.inputs[2])
  return m.outputs[0]
 facing=dot(normal,view,-1400,740)
 for j,(dir,color) in enumerate([((-.96,.17,.36),(1,.64,.23,1)),((.9,.35,.18),(.05,.55,1,1))]):
  d=dot(normal,dir,-1350,490-j*290)
  test=mathop('GREATER_THAN',d,.27,-1080,470-j*260)
  val=mix(val,mathop('MULTIPLY',test,mathop('LESS_THAN',facing,.28,-1080,720),-840,470-j*260),color,-570+j*218,1000)
 val=mix(val,mathop('LESS_THAN',facing,.14,-580,680),(.0005,.0005,.002,1),-80,900)
 em=node('Emission',170,870)
 link(val,em.inputs[0]);link(em.outputs[0],tree.nodes['Material Output'].inputs[0])
 tree.nodes['Material Output'].location=(410,780)
scene.world=b.data.worlds.new('Blue studio')
scene.world.color=(.041,.079,.19)
# Studio shading in camera space, without geometry on the model.
scene.world.use_nodes=True
nt=scene.world.node_tree
tex=nt.nodes.new('ShaderNodeTexCoord')
dist=nt.nodes.new('ShaderNodeVectorMath');dist.operation='DISTANCE'
dist.inputs[1].default_value=(.54,.38,0)
nt.links.new(tex.outputs['Window'],dist.inputs[0])
falloff=nt.nodes.new('ShaderNodeValToRGB')
falloff.color_ramp.elements[0].color=(.104,.186,.374,1)
falloff.color_ramp.elements[1].color=(.008,.015,.066,1)
falloff.color_ramp.elements[1].position=.85
nt.links.new(dist.outputs[1],falloff.inputs[0])
nt.links.new(falloff.outputs[0],nt.nodes['Background'].inputs[0])
# Post-process energy bloom. Render-only environment, excluded from the GLB.
scene.use_nodes=True
tree=scene.node_tree
glow=tree.nodes.new('CompositorNodeGlare')
glow.glare_type='FOG_GLOW';glow.quality='HIGH';glow.size=6;glow.threshold=1.16;glow.mix=-.13
tree.links.new(tree.nodes.get('Render Layers').outputs['Image'],glow.inputs['Image'])
tree.links.new(glow.outputs[0],tree.nodes.get('Composite').inputs['Image'])
scene.view_settings.view_transform='Standard'
scene.render.engine='CYCLES'
scene.cycles.samples=5 if 'final' in args else 3
scene.cycles.use_denoising=False
scene.cycles.max_bounces=0
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.film_transparent=False
O.object.camera_add()
cam=b.context.object;cam.name='Portrait';scene.camera=cam
cam.data.type='ORTHO'
def view(a,zoom=2.065,z=.94):
 cam.location=(sin(a)*6,-cos(a)*6,z-(.17 if zoom<1 else .23))
 cam.rotation_euler=(V((0,0,z))-cam.location).to_track_quat('-Z','Y').to_euler()
 cam.data.ortho_scale=zoom
view(.29)
def res(w,h):
 scene.render.resolution_x=w;scene.render.resolution_y=h
res(792,1440)
if 'export' in args:
 O.object.select_all(action='DESELECT')
 b.context.view_layer.objects.active=rig
 O.wm.save_as_mainfile(filepath=str(out/'blender/pair'/f'{model}.blend'),compress=True)
for tag,angle in [('front',0),('three',.42),('side',pi*.5),('back',pi),('face',.29),('wings',pi-.38),('open',.33)]:
 if tag not in args or (not A and tag in ['wings','open']):continue
 sz=1320 if 'final' in args else 810
 view(angle);res(int(sz*.55),sz)
 if tag in ['face','open']:
  view(angle,.619,1.617);res(int(sz*.85),int(sz*.85))
 if tag=='wings':
  rig.animation_data.action=deploy;scene.frame_set(25);res(sz,sz)
 if tag=='open':
  rig.animation_data.action=retract;scene.frame_set(25)
 scene.render.filepath=str(out/'docs/art/turns'/f'{model}_{tag}.png')
 O.render.render(write_still=True)
