import bpy as b, math as m, os, sys
from mathutils import Vector
from math import sin,cos,pi
O=b.ops
b.context.preferences.filepaths.save_version=0
O.wm.read_factory_settings(use_empty=True)
S=b.context.scene
root=os.getcwd()+'/'
palette=['090c19','171c30','303851','626b88','abb4cd','e1e6fc','003cec','009dff','afffff','412536','965035','ca8054','130f1d']
mats=[]
for i,h in enumerate(palette):
 c=tuple((v/255)**2.2 for v in bytes.fromhex(h))+(1,)
 a=b.data.materials.new(['Seal','Carbon','Graphite','Titanium','Alloy','Edge','Indigo','Arc','Plasma','Umber','Skin','Warm','Hair'][i])
 a.diffuse_color=c
 a.use_nodes=True
 p=a.node_tree.nodes.get('Principled BSDF')
 p.inputs['Base Color'].default_value=c
 p.inputs['Roughness'].default_value=.42
 if 6<=i<=8:
  p.inputs['Emission Color'].default_value=c
  p.inputs['Emission Strength'].default_value=1.4
 mats.append(a)
bones={}
def bone(name,start,end,parent=None):
 global B
 B=name
 bones[B]=(start,end,parent)
parts=[]
def mesh(name,v,f,col,w=.35):
 data=b.data.meshes.new(name)
 data.from_pydata([Vector(x)*.01 for x in v],[],f)
 data.update()
 ob=b.data.objects.new(name,data)
 S.collection.objects.link(ob)
 data.materials.append(mats[col])
 g=ob.vertex_groups.new(name=B)
 g.add(list(range(len(v))),1,'REPLACE')
 if w:
  mod=ob.modifiers.new('Chamfer','BEVEL')
  mod.width=w*.01
  mod.segments=2
  mod.limit_method='ANGLE'
  mod.angle_limit=.49
 parts.append(ob)
 return ob
def solid(name,rings,col,w):
 n=len(rings[0]); k=len(rings)
 f=[list(reversed(range(n))),list(range((k-1)*n,k*n))]
 for j in range(k-1):
  for i in range(n):
   a=j*n+i;d=j*n+(i+1)%n
   f.append([a,d,d+n,a+n])
 return mesh(name,sum(rings,[]),f,col,w)
def loft(name,c,rows,n=12,w=.38,p=.78):
 def q(x):return m.copysign(abs(x)**p,x)
 return solid(name,[[(x+u*q(sin(2*pi*(i+.5)/n)),y-v*q(cos(2*pi*(i+.5)/n)),z) for i in range(n)] for z,x,y,u,v in rows],c,w)
def panel(name,c,pts,d=1,w=.24):
 return solid(name,[pts,[(x,y+d,z) for x,y,z in pts]],c,w)
def strip(c,a,d,r=.65,name='Channel'):
 x,y,z=a;u,v,t=d
 L=Vector((u-x,t-z)).normalized()
 h,k=-r*L.y,r*L.x
 panel(name,c,[(x-h,y,z-k),(u-h,v,t-k),(u+h,v,t+k),(x+h,y,z+k)],.58,.09)
bone('Hips',(0,0,94),(0,0,108))
loft('Pelvic cradle',1,[(89,0,0,10,8),(97,0,0,17,11),(106,0,0,15,10)])
panel('Fauld',2,[(-8,-11,104),(8,-11,104),(4,-10,91),(0,-9,89),(-4,-10,91)])
loft('Belt',0,[(103,0,0,16,11),(109,0,0,16,11)])
panel('Clasp',4,[(-5,-12,109),(5,-12,109),(3,-12,102),(-3,-12,102)],2,.6)
bone('Spine',(0,0,102),(0,0,122),'Hips')
loft('Flex',0,[(106,0,0,14,9),(119,0,0,16,10),(128,0,0,20,12)])
for i in range(3):
 z=108+i*7;u=6+i*1.5;y=-10-i
 panel('Abdominal lamella',2,[(-u,y,z+7),(0,y-1,z+8),(u,y,z+7),(u-2,y,z+1),(0,y-1,z),(-u+2,y,z+1)],3,.45)
bone('Chest',(0,0,122),(0,0,148),'Spine')
loft('Thorax',1,[(121,0,0,17,10),(133,0,0,23,13),(144,0,0,24,11),(150,0,0,13,9)])
loft('Flight pack',2,[(117,0,11,4,3),(138,0,13,12,6),(147,0,11,9,4)])
panel('Power spine',0,[(-5,19,144),(5,19,144),(2,16,122),(0,15,119),(-2,16,122)],-4)
strip(7,(0,19.4,142),(0,16,124),1.6)
loft('Gorget',2,[(146,0,1,12,10),(151,0,2,15,11),(154,0,3,16,11)],12)
loft('Rim',4,[(153,0,3,16,11),(154.4,0,3,16,11)])
bone('Neck',(0,0,148),(0,0,159),'Chest')
loft('Neck seal',0,[(149,0,0,8,7),(160,0,0,6,6)])
bone('Head',(0,0,159),(0,0,180),'Neck')
loft('Face',10,[(154,0,-4,3,4),(157,0,-2,6,7),(163,0,-1,8,8),(171,0,0,8,8),(176,0,0,6,6)],16)
for i in range(16):
 a=i*pi/8
 x,y=7.7*sin(a),7.7*cos(a)
 z=172+cos(a*5)*1.3
 loft('Coil',12,[(z-2,x,y,1.3,1.4),(z,x,y,2.1,2.2),(z+2,x,y,2,2),(z+4,x*.8,y*.8,1.7,1.8)],8,.24)
loft('Curls',12,[(169,0,1,8,8),(175,0,1,9,9),(178,0,1,6,6)])
loft('Nose',11,[(161,0,-9,1.6,1),(162,0,-9,1.4,1.5),(165,0,-8,.8,.8)],8,.1)
strip(9,(-2,-9.2,159),(2,-9.2,159),.26)
for s in [-1,1]:
 strip(5,(s*1.7,-9.1,164),(s*5,-8.4,164.5),.55)
 strip(0,(s*3,-9.4,163.6),(s*3,-9.4,164.8),.6)
 strip(12,(s*1.4,-9.2,165.4),(s*5.6,-8.3,166.5),.5)
 for i in range(6):
  x=s*(i*.73+1);z=173+i%3
  loft('Twist',12,[(z-2,x,-7,1,1),(z,x,-7,2,2),(z+2,x,-6,1,1)],8,.2)
bone('Helmet',(0,0,154),(0,0,177),'Head')
loft('Cowl',1,[(152,0,-5,3,6),(156,0,-2,7.6,10),(164,0,0,10.6,12),(174,0,0,10.6,11.6),(179,0,0,8.7,9.7),(182,0,1,4,5)],16)
panel('Crown',2,[(-7,-9.8,178),(0,-9.9,181),(7,-9.8,178),(5,-11.9,170),(0,-12.6,167),(-5,-11.9,170)],3)
for s,side in [(-1,'.R'),(1,'.L')]:
 def P(c,pts,d=2,w=.3,name='Plate'):panel(name,c,[(s*x,y,z) for x,y,z in pts],d,w)
 def L(name,c,rows,n=12,w=.4):loft(name,c,[(z,s*x,y,u,v) for z,x,y,u,v in rows],n,w)
 def T(c,a,d,r=.7):strip(c,(s*a[0],*a[1:]),(s*d[0],*d[1:]),r)
 B='Helmet'
 P(0,[(0,-13,168),(9,-8.6,173),(8,-10,164),(4,-12,158),(0,-13,153)],3)
 P(6,[(0,-13.5,166),(9,-9,171),(7,-11,164),(3,-13,161),(0,-13.4,155)],1)
 P(7,[(0,-13.8,165.6),(8.7,-9.6,170),(6.7,-11.5,165),(2,-13.5,162),(0,-13.7,157)],1)
 P(8,[(0,-14,165),(8,-10.6,169),(6,-12.2,165.7),(1.6,-14,162.5),(0,-14,159.5)],.7,.08)
 P(2,[(2,-11.6,154),(8,-9,163),(10,-5,165),(8,-6,157)],3)
 L('Audio',0,[(159,9,0,1,3),(164,10,0,1.8,5),(170,9,0,1,3)])
 T(7,(6,-10.5,178),(9,-8.5,174),.38)
 B='Chest'
 P(2,[(0,-15,136),(0,-14,144),(10,-13,148),(22,-9,143),(19,-12,134),(11,-15,132)],5,.65,'Breastplate')
 if s==1:T(7,(0,-15.6,144),(0,-15.6,140),.52)
 T(7,(1,-14.8,144),(10,-13.7,146),.67)
 T(8,(2,-15,144),(8,-14.3,145.4),.23)
 P(3,[(9,-12,149),(15,-10,152),(23,-7,148),(20,-10,145)],4)
 for j in range(2):
  z=130-j*4
  T(6,(10,-13,z),(20,-10,z+4),1.65)
  T(8,(11,-13.4,z),(19,-10.8,z+3.3),.69)
 P(3,[(5,19,144),(11,17,145),(14,16,140),(8,19,132)],-5)
 T(7,(7,19.5,141),(10,19,138),1)
 B='Spine'
 T(7,(10,-9.4,111),(14,-9.8,122),.8)
 B='Hips'
 P(3,[(7,-11,108),(15,-8,109),(17,-7,104),(10,-11,103)],4)
 P(4,[(14,-9,103),(19,-6,101),(22,-6,89),(15,-10,87),(11,-11,92)],5,.55)
 def joint(name,x,y,z,u,v,t,parent):bone(name+side,(s*x,y,z),(s*u,v,t),parent)
 joint('Clavicle',6,0,145,24,0,141,'Chest')
 joint('UpperArm',24,0,141,33,0,117,'Clavicle'+side)
 L('Bicep',1,[(114,33,0,5,5),(126,29,0,7,7),(137,25,0,7.4,8),(143,24,0,6,6)])
 L('Pauldron',2,[(133,27,0,8,9),(140,26,0,10,11),(147,24,0,8,9),(150,22,0,4,6)])
 P(4,[(19,-7,149),(25,-9,150),(33,-8,145),(36,-6,135),(33,-8,134),(29,-11,141)],7,.6)
 P(1,[(20,-10,144),(26,-11,145),(32,-10,140),(31,-10,135),(21,-10,137)],5)
 T(7,(27,-8,125),(32,-7,132),1)
 joint('Forearm',33,0,117,38,-5,94,'UpperArm'+side)
 L('Elbow',0,[(111,34,0,5,5),(117,33,0,6,6),(121,32,0,5,5)])
 L('Gauntlet',2,[(94,38,-5,4,5),(101,37,-4,5,6),(111,35,-2,8,8),(117,34,0,6,6)])
 P(4,[(31,-9,112),(36,-10,118),(42,-7,111),(40,-10,105),(37,-11,108),(36,-11,97),(33,-10,102)],5,.45)
 P(0,[(37,-11,107),(42,-8,111),(41,-10,99),(38,-11,97)],3)
 T(7,(38,-11.6,106),(40,-11,100),1)
 L('Cuff',0,[(92,38,-5,5,5),(96,38,-5,5.5,5.5)])
 L('Cuff rim',3,[(94,38,-5,5.6,5.6),(95,38,-5,5.6,5.6)])
 joint('Hand',38,-5,94,39,-6,83,'Forearm'+side)
 L('Glove',1,[(84,39,-6,5,5),(90,38,-5,5,5),(94,38,-5,4,4)])
 for j in range(4):
  x=35.6+j*2.25
  L('Digit',0,[(81+j%2,x,-6,1,2),(83,x,-8,1.18,3),(87,x,-9,1.17,2),(89,x,-8,1,1)],8,.2)
  T(7,(x,-10.7,87),(x,-10.3,90),.4)
 L('Thumb',1,[(84,33,-9,1.4,2),(88,33,-7,2,3),(91,35,-6,1.8,2)],8)
 joint('Thigh',10,0,96,15,-1,54,'Hips')
 L('Cuisses',1,[(53,15,-1,7,7),(64,14,0,9,9),(83,12,0,10,11),(96,10,0,8,9)])
 P(2,[(7,-10,85),(15,-11,89),(21,-7,81),(20,-9,66),(13,-10,61),(9,-10,70)],5,.6)
 P(0,[(8,-11,78),(22,-8,73),(22,-8,69),(8,-11,74)],3)
 T(7,(20,-9,71),(20,-9,64),1)
 joint('Shin',15,-1,54,18,0,14,'Thigh'+side)
 L('Knee',0,[(47,16,0,6,7),(54,15,-1,8,8),(60,15,0,7,7)])
 L('Greave',2,[(13,18,0,6,7),(25,18,0,6,7),(42,17,1,9,10),(49,16,0,9,9),(53,15,0,7,7)])
 P(4,[(8,-8,55),(12,-10,62),(19,-10,61),(23,-8,54),(18,-10,45),(13,-11,46)],6,.6)
 P(2,[(12,-11,61),(18,-11,60),(19,-11,55),(15,-12,48),(11,-11,55)],3)
 P(1,[(10,-8,48),(16,-11,43),(24,-7,48),(21,-7,22),(14,-8,22)],4,.6)
 T(7,(21,-9,40),(19,-9,26),1)
 T(8,(21,-9.4,39),(19,-9.4,29),.35)
 L('Ankle armor',4,[(12,18,-2,9,10),(17,18,-2,9,10),(23,18,0,6.8,8)])
 P(2,[(12,-10,15),(18,-13,21),(24,-10,15),(20,-12,12),(16,-12,12)],3)
 joint('Foot',18,0,14,18,-15,5,'Shin'+side)
 L('Outsole',0,[(0,18,-6,9,16),(3,18,-6,9.6,16.5),(5,18,-6,9,16)],12)
 L('Sabatons',1,[(4,18,-6,9,16),(8,18,-6,9,15),(13,18,-2,7,10),(16,18,0,6,7)])
 L('Toe guard',4,[(3,18,-15,9,7.5),(6,18,-15,9,7),(9,18,-14,7,5)],12)
 T(7,(13,-18,9),(23,-18,9),.65)
 T(7,(14,-13,12),(22,-13,12),.65)
 L('Jet',7,[(3,18,8,5,2),(7,18,8,4,2)])
 def flank(c,x,pts,w=.25):
  solid('Lateral inlay',[[(s*(x-h),y,z) for y,z in pts] for h in (0,1.8)],c,w)
 B='Helmet'
 flank(2,11.6,[(-4,170),(2,172),(5,167),(2,159),(-2,161)])
 flank(0,11.95,[(-3,168),(1,170),(3,166),(1,161)])
 flank(7,12.1,[(-2,168),(0,169),(2,165),(0,166)],.1)
 B='UpperArm'+side
 flank(3,35,[(-6,143),(0,146),(6,142),(8,136),(0,133),(-6,136)])
 flank(1,35.6,[(-4,141),(0,144),(5,141),(6,136),(0,135),(-4,137)])
 flank(7,35.9,[(-4,138),(2,140),(4,139),(-3,137)],.09)
 B='Forearm'+side
 flank(3,42,[(-7,110),(-2,114),(4,111),(1,104),(-5,100)])
 flank(1,42.5,[(-6,109),(-2,112),(2,110),(-4,102)])
 flank(7,42.9,[(-5,109),(0,111),(-1,109),(-5,107)],.08)
 B='Thigh'+side
 flank(2,22,[(-6,86),(2,89),(7,83),(5,69),(-3,64),(-6,74)])
 flank(7,22.6,[(-4,76),(-2,78),(-2,68),(-4,69)])
 B='Shin'+side
 flank(3,25,[(-5,46),(0,51),(7,46),(6,40),(-2,34)])
 flank(1,25.6,[(-4,45),(0,49),(5,45),(4,40),(-1,37)])
 flank(7,26,[(-2,43),(1,46),(1,43),(-2,40)],.1)
 B='Foot'+side
 flank(3,27,[(-17,4),(-12,8),(-4,11),(6,8),(8,4)])
 flank(7,27.4,[(-14,5),(-8,8),(-4,8),(-10,5)],.09)
 B='Helmet'
 P(2,[(0,12,168),(9,8,172),(8,8,161),(2,11,157),(0,12,161)],-3)
 T(7,(1,12.6,163),(7,10,166),.42)
 B='UpperArm'+side
 P(3,[(18,8,145),(25,11,148),(33,9,143),(35,6,136),(29,11,139),(21,10,141)],-5)
 T(7,(24,7,132),(30,7,125),.67)
 B='Forearm'+side
 P(3,[(29,4,112),(36,7,115),(42,4,108),(40,2,99),(35,2,101)],-5)
 T(7,(35,7.5,112),(38,4,103),.7)
 B='Chest'
 P(3,[(4,16,145),(12,17,148),(18,13,142),(15,14,131),(9,18,136)],-6)
 P(1,[(5,18,144),(11,19,145),(15,16,142),(13,17,134),(8,19,136)],-3)
 T(7,(8,19.8,142),(12,19.5,138),1.3)
 T(8,(8,20.1,142),(12,19.8,138),.55)
 for z in [125,129,133]:
  T(3,(5,16,z),(14,11,z+3),1)
 B='Spine'
 for z in [110,114,118]:
  P(2,[(0,12,z),(12,9,z+2),(12,9,z+5),(0,12,z+3)],-5)
 B='Hips'
 P(3,[(2,12,108),(15,8,109),(16,8,104),(4,12,103)],-4)
 B='Thigh'+side
 P(2,[(5,9,92),(13,12,87),(20,8,90),(20,8,72),(14,11,64),(7,9,71)],-6)
 T(3,(5,10,73),(21,9,78),1.5)
 B='Shin'+side
 P(3,[(10,8,48),(16,12,46),(23,9,48),(25,7,40),(19,11,33),(15,10,38)],-6)
 P(1,[(12,11,44),(19,13,42),(20,11,36),(19,8,24),(16,8,25)],-4)
 T(7,(17,13.4,41),(18,9,27),.88)
 B='Foot'+side
 P(3,[(11,7,5),(14,10,12),(22,10,12),(25,7,5),(22,9,7),(14,9,7)],-4)
 joint('Wing',10,16,140,62,16,155,'Chest')
 P(1,[(8,17,137),(14,17,147),(56,17,157),(71,17,156),(49,17,148),(17,17,136)],5,.65)
 P(3,[(12,16,143),(25,16,151),(64,16,157),(47,16,151)],7)
 for j in range(4):
  z=148-j*4;u=88-j*10;v=159-j*12
  P(6,[(16,18,z),(u,18,v),(u-8,18,v-6),(16,18,z-5)],2)
  P(7,[(20,17.6,z),(u,17.6,v),(u-10,17.6,v-4),(20,17.6,z-3)],3)
  T(8,(23,17,z),(u,17,v),.42)
import bmesh
for o in parts:
 bm=bmesh.new()
 bm.from_mesh(o.data)
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 bm.to_mesh(o.data)
 bm.free()
 o.select_set(True)
b.context.view_layer.objects.active=parts[0]
O.object.convert(target='MESH')
O.object.join()
body=b.context.object
body.name='Arc • segmented armor'
def stats():
 d=body.data
 bm=bmesh.new()
 bm.from_mesh(d)
 print('STATS',len(d.vertices),len(d.polygons),len(d.loop_triangles),'nonmanifold',sum(not e.is_manifold for e in bm.edges),'tiny',sum(f.calc_area()<1e-11 for f in bm.faces),'weights',sum(abs(sum(g.weight for g in v.groups)-1)>1e-5 for v in d.vertices),flush=True)
 bm.free()
stats()
O.object.mode_set(mode='EDIT')
O.mesh.select_all(action='SELECT')
O.uv.smart_project(angle_limit=1.15,island_margin=.001)
O.object.mode_set(mode='OBJECT')
arm=b.data.armatures.new('Humanoid')
rig=b.data.objects.new('Armored Hero',arm)
S.collection.objects.link(rig)
b.context.view_layer.objects.active=rig
O.object.mode_set(mode='EDIT')
for name,(a,d,parent) in bones.items():
 j=arm.edit_bones.new(name)
 j.head=Vector(a)*.01;j.tail=Vector(d)*.01
 if parent:j.parent=arm.edit_bones[parent]
O.object.mode_set(mode='OBJECT')
body.parent=rig
body.modifiers.new('Skeleton','ARMATURE').object=rig
S.render.fps=24
S.frame_end=73
def pose(name,frame,angle=0,scale=1):
 p=rig.pose.bones[name]
 p.rotation_mode='XYZ'
 p.rotation_euler=(angle,0,0)
 p.scale=(scale,)*3
 p.keyframe_insert('rotation_euler',frame=frame)
 p.keyframe_insert('scale',frame=frame)
def wing(frame,a):
 for sign,side in [(-1,'.R'),(1,'.L')]:
  p=rig.pose.bones['Wing'+side]
  from mathutils import Matrix
  r=p.bone.matrix_local.to_3x3()
  p.rotation_quaternion=(r.inverted()@Matrix.Rotation(sign*a,3,'Y')@r).to_quaternion()
  p.scale=(max(.001,1-a/1.62),)*3
  p.keyframe_insert('scale',frame=frame)
  p.keyframe_insert('rotation_quaternion',frame=frame)
for i in range(5):
 f=1+18*i
 a=sin(i*pi/2)
 pose('Chest',f,.025*a)
 pose('Head',f,-.021*a)
 for side in ['.R','.L']:
  pose('Forearm'+side,f,.034*a)
 wing(f,1.62)
idle=rig.animation_data.action
idle.name='Idle'
idle.use_fake_user=True
rig.animation_data.action=None
wing(1,1.62)
for f,x in [(1,1),(5,.98),(16,.001),(24,.001)]:pose('Helmet',f,0,x)
helmet=rig.animation_data.action
helmet.name='Retract'
helmet.use_fake_user=True
rig.animation_data.action=None
pose('Helmet',1)
wing(1,1.62);wing(19,0);wing(30,0)
deploy=rig.animation_data.action
deploy.name='Deploy'
deploy.use_fake_user=True
rig.animation_data.action=idle
pose('Helmet',1)
pose('Helmet',73)
S.frame_set(1)
if 'export' in sys.argv:
 O.object.select_all(action='DESELECT')
 rig.select_set(True);body.select_set(True)
 O.export_scene.gltf(filepath=root+'game/assets/ArmoredHero.glb',export_format='GLB',export_animation_mode='ACTIONS',export_force_sampling=True,export_anim_slide_to_zero=True)
# normal-driven comic shading for Blender
for i,a in enumerate(mats):
 if 6<=i<=8:continue
 t=a.node_tree
 def node(typ,x,y): 
  n=t.nodes.new(typ);n.location=(x,y);return n
 geo=node('ShaderNodeNewGeometry',-880,420)
 dot=node('ShaderNodeVectorMath',-660,420)
 dot.operation='DOT_PRODUCT'
 dot.inputs[1].default_value=(-.46,-.52,.71)
 t.links.new(geo.outputs['Normal'],dot.inputs[0])
 ramp=node('ShaderNodeValToRGB',-430,420)
 r=ramp.color_ramp
 r.interpolation='CONSTANT'
 r.elements.remove(r.elements[1])
 for j,(at,mul,add) in enumerate([(0,.28,.001),(.12,.66,.003),(.48,1,.007),(.85,1.25,.025)]):
  e=r.elements.new(at) if j else r.elements[0]
  e.color=tuple(k*mul+add for k in a.diffuse_color[:3])+(1,)
 reflect=node('ShaderNodeMath',-470,750)
 reflect.operation='ABSOLUTE'
 t.links.new(dot.outputs['Value'],reflect.inputs[0])
 t.links.new(reflect.outputs[0],ramp.inputs[0])
 em=node('ShaderNodeEmission',-80,420)
 t.links.new(ramp.outputs[0],em.inputs[0])
 t.links.new(em.outputs[0],t.nodes['Material Output'].inputs[0])
S.world=b.data.worlds.new('Studio')
S.world.color=(.27,.34,.52)
S.render.engine='CYCLES'
S.cycles.samples=8 if 'full' in sys.argv else 3
S.cycles.use_denoising=False
S.view_settings.view_transform='Standard'
S.render.resolution_percentage=100
O.object.camera_add()
cam=b.context.object;S.camera=cam
cam.data.type='ORTHO'
def view(angle,span=2.06):
 cam.location=(6*sin(angle),-6*cos(angle),1.35)
 cam.rotation_euler=(Vector((0,0,.91))-cam.location).to_track_quat('-Z','Y').to_euler()
 cam.data.ortho_scale=span
view(.55)
if 'export' in sys.argv:
 O.wm.save_as_mainfile(filepath=root+'blender/ArmoredHero.blend')
for name,angle in [('front',0),('back',pi),('side',pi/2),('three',.64),('wings',pi-.36),('open',.32)]:
 if name not in sys.argv:continue
 S.render.resolution_x=960 if 'full' in sys.argv else 480
 S.render.resolution_y=S.render.resolution_x
 if name=='wings':
  rig.animation_data.action=deploy;S.frame_set(30)
 if name=='open':
  rig.animation_data.action=idle;S.frame_set(1);b.context.view_layer.update()
  rig.animation_data.action=helmet;S.frame_set(24)
 view(angle)
 S.render.filepath=root+'previews/'+name+'.png'
 O.render.render(write_still=True)
