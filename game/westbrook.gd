extends Node3D
## Visual shell for First Patrol. Keep traversal collisions in Block.
const INK="16223b"
const CREAM="ffebbd"
const GLASS="284770"
const SIGNS=["ALL CITY RECORDS","RELAY  •  BIKE SHOP","NIGHT OWL BOOKS","SUNRISE DELI","HARBOR COFFEE","UNION PRINT","PARKSIDE MARKET"]
const PAINT=["f36443","16aaac","8357be","ed9b31","cb4951","3075c2","45916e"]
var pieces=[]
var train=Node3D.new()
var lights=[]
var clock=0.0

func detail(x,y,z,w,h,d,color):
 pieces.append([Transform3D(Basis.from_scale(Vector3(w,h,d)),Vector3(x,y,z)),Color(color)])

func batch(parent,foliage=false):
 var node=MultiMeshInstance3D.new()
 parent.add_child(node)
 var mesh=MultiMesh.new()
 mesh.transform_format=MultiMesh.TRANSFORM_3D
 mesh.use_colors=true
 if foliage:
  var crown=SphereMesh.new()
  crown.radial_segments=10
  crown.rings=6
  mesh.mesh=crown
 else:mesh.mesh=BoxMesh.new()
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.roughness=1
 mesh.mesh.material=mat
 mesh.instance_count=pieces.size()
 for i in pieces.size():
  mesh.set_instance_transform(i,pieces[i][0])
  mesh.set_instance_color(i,pieces[i][1])
 node.multimesh=mesh
 pieces.clear()

func signboard(at,yaw,caption,scale_px):
 var label=Label3D.new()
 add_child(label)
 label.position=at
 label.rotation.y=yaw
 label.pixel_size=scale_px
 label.text=caption
 label.font_size=64
 label.outline_size=8
 label.modulate=Color("ffefd0")
 label.visibility_range_end=48
 label.double_sided=false

func frontage(s,i,z,height):
 var name_id=(i+3 if s>0 else i)%7
 var paint=PAINT[name_id]
 detail(s*12.42,1.6,z,.24,3.2,9.6,INK)
 for j in [-1,1]:
  detail(s*12.26,1.42,z+2.62*j,.15,2.14,3.33,GLASS)
  detail(s*12.16,1.98,z+2.62*j,.06,.07,3.35,CREAM)
  detail(s*12.16,1.4,z+2.62*j,.08,2.2,.08,INK)
  detail(s*12.19,1.6,z+4.62*j,.72,3.2,.45,CREAM)
  detail(s*12.22,1.25,z+.42*j,.18,2.48,.76,"466487")
  detail(s*12.09,1.1,z+.19*j,.09,.56,.055,CREAM)
 detail(s*12.07,3.22,z,1.16,.78,9.45,INK)
 signboard(Vector3(s*11.46,3.24,z),-s*PI/2,SIGNS[name_id],.011)
 for j in range(-7,8):
  detail(s*11.79,2.76,z+j*.6,1.75,.22,.599,paint if i%2 or j%2 else CREAM)
 for floor_id in range(1,int((height-.4)/3)):
  var y=3*floor_id+1.75
  for j in range(-2,3):
   var center=z+j*1.83
   detail(s*12.45,y,center,.17,2.12,1.37,INK)
   var glass=[GLASS,"486288","ffc473","203456"][(j*7+floor_id*3+i+20)%4]
   detail(s*12.34,y,center,.08,1.84,1.11,glass)
   detail(s*12.22,y-.98,center,.46,.16,1.49,CREAM)
   detail(s*12.26,y+.25,center,.1,.1,1.28,INK)
   if i%2:
    detail(s*12.26,y,center,.1,1.9,.09,INK)
  if i%3==1:
   detail(s*11.65,y-.84,z,1.8,.12,4.6,INK)
   detail(s*10.79,y+.05,z,.09,.09,4.6,INK)
   for j in range(-5,6):detail(s*10.79,y-.39,z+j*.45,.07,.97,.07,INK)
   for j in 10:detail(s*11.56,y-.84+j*.3,z+(j-5)*.36,.82,.1,.35,INK)
 detail(s*19,height-.38,z,14,.47,9.95,INK)
 detail(s*19,height-.08,z,14.34,.16,9.95,CREAM)
 detail(s*18,height+.61,z,3.4,1.22,2.6,"66738a")
 for j in 5:detail(s*16.28,height+.22+j*.18,z,.1,.09,2.3,INK)
 if i%3==0:
  for j in [-1,1]:
   detail(s*19,height+1.5,z+2*j,.22,3,.22,INK)
  detail(s*19,height+3.3,z,.4,2,5.8,paint)
  signboard(Vector3(s*18.76,height+3.3,z),-s*PI/2,"W B K",.022)

func finish(block):
 for s in [-1,1]:
  for i in range(-8,9):
   detail(s*8.58,.049,i*4,.22,.14,3.94,"b1b6c4")
  for z in [-23,-7,6,21]:
   detail(s*9,2.46,z,.13,4.92,.13,INK)
   detail(s*8.1,4.94,z,1.94,.14,.17,INK)
   detail(s*7.26,4.83,z,.84,.12,.41,CREAM)
   detail(s*9,3.44,z+.45,.07,1.79,.82,"e64a52" if s<0 else "078996")
   detail(s*9,2.91,z+.45,.09,.18,.84,CREAM)
  # A car stops with its front bumper short of the stripes.
  var stop=-3-s*4.35
  detail(s*5,.025,stop+s*2,5,.022,.18,CREAM)
  detail(s*8.76,2.1,stop,.16,4.2,.16,INK)
  detail(s*7.84,4.22,stop,2,.14,.14,INK)
  detail(s*6.98,3.68,stop,.54,1.18,.39,INK)
  for i in 3:
   var lamp=block.box(self,Vector3(s*6.98,4.04-i*.36,stop-s*.21),Vector3(.29,.26,.04),INK)
   lamp.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   lights.append(lamp)
  for z in [-25,-15,5,15,25]:
   detail(s*9.17,.27,z,1.22,.54,2.2,INK)
   detail(s*9.17,1.66,z,.26,2.81,.26,"663833")
 # Station concourse and elevated rail line.
 for s in [-1,1]:
  for i in 4:
   detail(s*(1.22+i*2.65),2.6,-30,2.2,5.2,.3,GLASS)
   detail(s*(1.22+i*2.65),3,-29.8,2.25,.12,.12,INK)
 detail(0,5.98,-29.7,21,1.9,.7,INK)
 detail(0,4.97,-29.35,21,.16,1.44,"ec7846")
 signboard(Vector3(0,6,-29.3),0,"W   /   WESTBROOK  STATION",.019)
 for i in range(-8,9):
  detail(i*1.23,8.28,-30,1.03,2.29,.28,GLASS)
 detail(0,9.52,-32,61,.8,5,INK)
 detail(0,9.55,-29.43,61,.19,.18,"ef9c32")
 for i in range(-4,5):
  for j in [-1,1]:
   var top=18+(i*13+j*7+100)%29
   detail(i*9,top*.5,-51+j*5,8.7,top,8,["506da0","708cba","495d86"][(i+j+6)%3])
   for k in range(12,top,3):
    detail(i*9,k,-46.9+j*5,7,.87,.3,"91b8d4")
 batch(self)
 for s in [-1,1]:
  for z in [-25,-15,5,15,25]:
   for j in 8:
    var a=j*2.4+z
    var width=2.24-.08*j
    detail(s*(9.17+.67*sin(a)),3.1+j*.25,z+cos(a),width,1.76,width,["0e564c","19714e","298454","58aa54"][j/2])
 batch(self,true)
 add_child(train)
 for i in range(-1,2):
  var x=i*10
  detail(x,11.52,0,9.74,2.97,2.6,"dce8ec")
  detail(x,10.42,1.32,9.74,.49,.08,"ed5644")
  detail(x,13.09,0,9.5,.22,2.3,INK)
  for j in range(-3,4):
   detail(x+j*1.3,11.98,1.33,1.05,1.15,.09,GLASS)
 batch(train)
 train.position=Vector3(-12,0,-32)
 advance(0)

func advance(dt):
 clock=fmod(clock+dt,16.0)
 train.position.x=wrapf(-12+clock*8,-64,64)
 var phase=2 if clock<9 else (1 if clock<11 else 0)
 for i in lights.size():
  lights[i].material_override.albedo_color=Color(["ff3425","ffce22","16ff92"][phase] if i%3==phase else "323957")
 return phase==0
