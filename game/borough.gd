extends Node3D
## Shared Blender modules. Only cars move individually. Static placements are grouped by mesh and block.
const KIT=preload("res://assets/city/Borough.glb")
const ENAMEL=preload("res://assets/city/enamel.gdshader")
const MASONRY=preload("res://assets/city/masonry.gdshader")
const BRICKS=["994643","33436a","b05c46","853d4b","286863","dfa86c","895054",
 "176881","813866","427663","b87444","627a9a","993846","454570"]
const STORES=["Vinyl","Gear","Books","Grocer","Bakery","Books","Gear",
 "Books","Arcade","Gear","Grocer","Gear","Diner","Gear"]
const FACES=["ff7441","33bbba","9c69d5","f39c25","13ae92","7160b8","288bcf",
 "f48341","e94183","2bb285","309c59","f69b36","e6433d","39a2ba"]
const SMASH=preload("res://smash.gd")
const RESCUE=preload("res://assets/city/Rescue.glb")
const HEIST=preload("res://assets/city/Heist.glb")
const STREET=preload("res://assets/city/Street.glb")
var loose=[] # every breakable: {id, pose, mesh, j, down}
var library={}
var groups={}
var finishes={}
var windows=[]
var night=-1.0
var power=1.0 # 0 during a blackout
var lamps=[]

# The global lite pass estimates reach from a whole batch. Cap it by the module size afterwards.
func cap_reach(node,reach):
 if is_instance_valid(node):node.visibility_range_end=minf(node.visibility_range_end,reach*.84)

func limit(node,reach):
 node.visibility_range_end=reach
 if preload("res://patrol.gd").lite():cap_reach.call_deferred(node,reach)


func _init():
 var pack=KIT.instantiate()
 for node in pack.find_children("*","MeshInstance3D",true,false):
  library[str(node.name)]=node.mesh
 pack.free()
 for kit in [RESCUE,HEIST,STREET]:
  pack=kit.instantiate()
  for node in pack.find_children("*","MeshInstance3D",true,false):library[str(node.name)]=node.mesh
  pack.free()
 library.merge(SMASH.kit())

func enamel(code="ffffff"):
 if not finishes.has(code):
  var m=ShaderMaterial.new()
  m.shader=ENAMEL
  m.set_shader_parameter("paint",Color(code))
  m.set_shader_parameter("night",maxf(night,0))
  finishes[code]=m
 return finishes[code]

func masonry(node,code,style=0):
 var m=ShaderMaterial.new()
 m.shader=MASONRY
 m.set_shader_parameter("paint",Color(code))
 m.set_shader_parameter("finish",float(style))
 if style>=2:m.set_shader_parameter("ink",preload("res://assets/city/ground_ink.png"))
 node.material_override=m

func place(id,p,yaw=0.0,scale_by=Vector3.ONE,reach=86):
 var cell=Vector2i(floori(p.x/48.),floori(p.z/58.))
 var key="%s_%s_%s"%[id,cell,reach]
 var group=groups.get_or_add(key,{"id":id,"reach":reach,"poses":[]})
 group.poses.append(Transform3D(Basis(Vector3.UP,yaw)*Basis.from_scale(scale_by),p))

func flush():
 for group in groups.values():
  var m=MultiMesh.new()
  m.transform_format=MultiMesh.TRANSFORM_3D
  m.mesh=library[group.id]
  m.instance_count=group.poses.size()
  for j in m.instance_count:
   m.set_instance_transform(j,group.poses[j])
   if group.id in SMASH.LOOSE:loose.append({"id":group.id,"pose":group.poses[j],"mesh":m,"j":j,"down":0.0})
  var batch=MultiMeshInstance3D.new()
  batch.physics_interpolation_mode=PHYSICS_INTERPOLATION_MODE_OFF # breakables are hidden by moving their instance
  batch.name=group.id
  batch.multimesh=m
  batch.material_override=enamel("2c7196" if group.id=="Wagon" else "ffffff")
  if group.id=="Wagon":batch.material_override.set_shader_parameter("mixed",1.0)
  limit(batch,group.reach)
  batch.visibility_range_end_margin=5
  if group.reach<=48:batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(batch)
 groups.clear()

func prop(id):
 var n=MeshInstance3D.new()
 n.mesh=library[id]
 n.material_override=enamel()
 return n

const CAR=preload("res://car.gd")
func vehicle(parent,x,z,paint):
 var car=MeshInstance3D.new()
 car.mesh=library.Cab if paint=="ed9a29" else library.Wagon
 car.material_override=enamel(paint)
 var pivot=CAR.new()
 pivot.skin=car
 pivot.add_child(car)
 parent.add_child(pivot)
 pivot.position=Vector3(x,.53,z)
 car.position=Vector3.DOWN*.53
 car.rotation.y=PI if x<0 else 0.
 limit(car,102)
 return pivot

func lamp(p,tint="ffca86"):
 if preload("res://patrol.gd").lite():return
 var light=OmniLight3D.new()
 light.position=p
 light.omni_range=7.85
 light.omni_attenuation=.82
 light.light_color=Color(tint)
 light.light_energy=night*1.24
 light.visible=night>.01
 light.distance_fade_enabled=true
 light.distance_fade_begin=28.
 light.distance_fade_length=9.
 add_child(light)
 lamps.append(light)

# Light on the ground under every street lamp: flat discs, cheap enough for a phone.
var pools=[]
var pool_mat
func pool(p,size=5.4,tint="ffdd9f",deep=0.0):pools.append([Transform3D(Basis.from_scale(Vector3(size,1,deep if deep else size)),Vector3(p.x,.035,p.z)),Color(tint).srgb_to_linear()])

# Rooms behind glass, see window.gdshader.
var rooms=[]
func room(p,yaw,w,h,paint):rooms.append([Transform3D(Basis(Vector3.UP,yaw)*Basis.from_scale(Vector3(w,h,1)),p),Color(paint)])

func pour():
 var m=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D
 m.use_colors=true
 m.mesh=PlaneMesh.new()
 m.mesh.size=Vector2(2,2)
 m.instance_count=pools.size()
 for i in pools.size():
  m.set_instance_transform(i,pools[i][0])
  m.set_instance_color(i,pools[i][1])
 var n=MultiMeshInstance3D.new()
 n.multimesh=m
 pool_mat=ShaderMaterial.new()
 pool_mat.shader=preload("res://assets/art/shaders/lamp_pool.gdshader")
 n.material_override=pool_mat
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(n)
 var glass=MultiMesh.new()
 glass.transform_format=MultiMesh.TRANSFORM_3D
 glass.use_colors=true
 glass.use_custom_data=true
 glass.mesh=QuadMesh.new()
 glass.instance_count=rooms.size()
 for i in rooms.size():
  glass.set_instance_transform(i,rooms[i][0])
  glass.set_instance_color(i,rooms[i][1])
  glass.set_instance_custom_data(i,Color(fposmod(i*.618,1.0),0,0))
 var panes=MultiMeshInstance3D.new()
 panes.multimesh=glass
 panes.material_override=ShaderMaterial.new()
 panes.material_override.shader=preload("res://assets/city/window.gdshader")
 panes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 windows.append(panes.material_override)
 add_child(panes)

func lighting(time):
 var v=(smoothstep(17.1,20.0,time)+1.0-smoothstep(5.4,7.25,time))*power
 if absf(night-v)<.004:return
 night=v
 for light in lamps:
  light.visible=v>.01
  light.light_energy=v*1.24
 if pool_mat:pool_mat.set_shader_parameter("night",night)
 for m in finishes.values():m.set_shader_parameter("night",night)
 for m in windows:m.set_shader_parameter("night",night)

func shell(block,s,i,z,h):
 var id=i+(7 if s>0 else 0)
 var gap=passage(s,z)
 var split=3.66 if gap else 0.
 var body=block.box(self,Vector3(s*19,(h+split)*.5,z),Vector3(13,h-split,9.8),BRICKS[id],true)
 masonry(body,BRICKS[id],id%3/2)
 if gap:
  # Each half yields 1.45 m to a covered passage. Preserve the original roof slab.
  var base=block.box(self,Vector3(s*19,split*.5,z-gap*.725),Vector3(13,split,8.35),BRICKS[id],true)
  masonry(base,BRICKS[id],id%3/2)

static func passage(s,z):
 var lane=25 if s<0 else -15
 return signi(lane-z) if absf(lane-z)==5 else 0

func dress(d):
 place("Cup",Vector3(-10.74,4.99,6.43),0.,Vector3.ONE,57)
 d.detail(-11.58,5.94,6.43,2.08,.114,.13,"192339")
 for e in [-1,1]:d.detail(-10.74+e*.45,5.74,6.43,.055,.42,.06,"192339")
 for side in [-1,1]:
  place("Barrier",Vector3(10.71,0,10+side*4.76),0,Vector3.ONE*.72,50)
 for z in [-8,8]:
  var height=.8 if z==8 else 1.28
  for e in [-1,1]:
   d.detail(0,height*.5,z+e*.255,3.93,height*.81,.022,"23263b")
   for k in range(-5,6):
    var basis=Basis(Vector3.BACK,-.42)*Basis.from_scale(Vector3(.159,height*.76,.03))
    d.pieces.append([Transform3D(basis,Vector3(.33*k,height*.5,z+e*.27)),Color("ffb238").srgb_to_linear(),"box",.9])
 for s in [-1,1]:
  for i in 7:
   var id=i+(7 if s>0 else 0)
   var h=9+(i*7+3*s+12)%17
   var z=10*i-30
   var yaw=-s*PI/2
   for j in [-1,1]:
    var short=passage(s,z)==j
    place(STORES[id],Vector3(s*12.47,.009,z+j*(2.07 if short else 2.6)),yaw,Vector3(.68 if short else 1.,1.,1.),45)
   place("Chiller",Vector3(s*21.5,h,z+2.6),yaw)
   place("Chiller",Vector3(s*18,h,z),yaw,Vector3(1.55,1.32,1.6))
   for j in (i%3)+1:place("Vent",Vector3(s*23.9,h,z-1.2+j*1.24),0,Vector3.ONE,55)
   if i%3==1:place("Tank",Vector3(s*20,h,z-1.2),yaw,Vector3.ONE,134)
   if i in [2,6]:
    for j in 3:
     var bed=Vector3(s*(14.48+j*1.17),h+.25,z+2.68)
     d.detail(bed.x,bed.y,bed.z,1.07,.5,2.55,"a35a3e")
     for k in 4:d.detail(bed.x,bed.y+.35,bed.z-.84+.56*k,.9,.82,.8,["35885b","91b546","508e44"][(k+j)%3],"sphere")
   # Rear service spine, warehouse windows, rainwater stacks and freight shutters.
   var side=1 if passage(s,z)!=1 else -1
   var door=z+side*1.75
   d.detail(s*25.56,1.52,door,.15,3.04,3.23,"172541")
   for k in 12:d.detail(s*25.66,.15+k*.225,door,.06,.205,2.94,"57728b" if k%3 else "668398")
   d.detail(s*25.76,2.94,door,.46,.16,3.44,FACES[id])
   d.detail(s*25.72,3.33,door,.3,.1,1.5,"ffc473")
   d.detail(s*25.67,h*.5,z-side*3.12,.18,h,.18,"344157","cyl")
   for k in range(1,int((h-.4)/3)):
    for n in [-1,0,1]:
     var y=3*k+1.81
     d.detail(s*25.57,y,z+n*3,.15,1.75,2.18,"172037")
     for q in [-1,1]:
      d.detail(s*25.66,y,z+n*3+q*.51,.04,1.47,.89,"ffc473" if (k+n+i)%5==0 else "486288")
     d.detail(s*25.69,y-.85,z+n*3,.35,.13,2.35,"d5b197")
     d.detail(s*25.71,y+.31,z+n*3,.03,.09,2.16,"172037")
   # Hand-painted sunrise mural above the service door, framed in deep teal.
   if i==3 or i==5:
    var mid=5.94
    var yaw_sign=s*PI/2
    d.detail(s*25.84,mid,z,.09,4.62,8.94,"134354")
    for k in range(-10,11):
     var y=.143*k
     var width=sqrt(2.49-y*y)*2.
     var shade=["ffcc6c","ffac4f","fe7847","e95053"][clampi((10-k)/5,0,3)]
     d.detail(s*25.902,mid+.38+y,z-.71,.052,.131,width,shade)
    for k in 18:
     var b=1.+fposmod(k*1.43+1.8,.83)
     d.detail(s*25.954,mid-2.2+b*.5,z-4.08+k*.48,.05,b,.49,"152c45")
     d.detail(s*25.99,mid-2.61+b,z-4.08+k*.48,.03,.06,.23,"ffc473")
    d.signboard(Vector3(s*26.035,mid-.47,z),yaw_sign,"SUNRISE" if i==3 else "AFTER HOURS",.018,7.1)
   # Parapet highlights, membrane seams, painted rooftop circulation lanes.
   for j in [-1,1]:
    d.detail(s*19,h+.71,z+j*4.82,13.61,.055,.26,"d9d6c3")
    d.detail(s*19,h+.017,z+j*1.85,11.88,.025,.058,"bdad83")
   for j in 4:
    d.detail(s*(13.2+j*.58),h+.019,z+3.88,.27,.024,.8,"f7b134","box",.42)
   d.detail(s*23.65,h+.055,z-3.4,1.1,.11,1.09,"383e52")
   for j in 3:
    d.detail(s*23.6,h+2.85+j*.44,z-3.5,.056,.058,1.3-j*.21,"e3d8bf")
   if i in [0,3,5]:
    for j in 3:
     d.detail(s*19,h+.2,z+2.32+j*.57,1.71,.32,.52,"235679")
     for k in 5:d.detail(s*(18.36+k*.31),h+.374,z+2.32+j*.57,.022,.023,.53,"9ebec8")
  for z in [-19,10,29]:place("Bench",Vector3(s*9.55,0,z),s*PI/2,Vector3.ONE,48)
  for z in [-21.8,7.2,22.2]:place("Bin",Vector3(s*9.2,0,z),0,Vector3.ONE,42)
  for z in [-17.5,12.5,31]:place("Hydrant",Vector3(s*9.0,0,z),0,Vector3.ONE,48)
  for z in [-27.4,-9.2,2.6,17.2,26]:place("Sign",Vector3(s*8.75,0,z),PI if s>0 else 0.0,Vector3.ONE,70)
  for k in 2:place("Newsbox",Vector3(s*9.35,0,-6.6+k*.66+(5.3 if s<0 else 0)),-s*PI/2,Vector3.ONE,48)
  for z in [-25,-15,5,15,25]:
   if (s<0 and z==25) or (s>0 and z==-15):continue
   place("Linden",Vector3(s*9.17,.38,z),z,Vector3.ONE*(.84+fposmod(z*.037,.23)))
   d.detail(s*9.17,.18,z,1.25,.36,2.3,"354253")
   d.detail(s*9.17,.4,z,1.31,.1,2.38,"d5b278")
  var lane=25 if s<0 else -15
  for k in 5:
   d.detail(s*(13.4+k*2.8),3.5,lane,.23,.12,2.72,"ffeece")
   d.detail(s*(13.4+k*2.8),.04,lane,.18,.02,1.89,"ffb449","box",.3)
  for j in [-1,1]:
   d.detail(s*12.25,1.82,lane+j*1.64,.54,3.64,.23,"f4c25e")
  for j in [-1,1]:
   for k in 5:
    d.detail(s*(13.4+2.8*k),2.53,lane+j*1.51,2.75,.19,.043,"+ff9b48")
    d.detail(s*(13.4+2.8*k),.28,lane+j*1.51,2.75,.55,.054,"1a3649")
   for k in range(-2,3):
    for e in [-1,1]:
     var arrow=Basis(Vector3.BACK,e*.62)*Basis.from_scale(Vector3(.13,.68,.053))
     d.pieces.append([Transform3D(arrow,Vector3(s*(18.6+k*.57),1.49+s*e*.24,lane+j*1.5)),Color("ffcb56").srgb_to_linear(),"box",.9])
  lamp(Vector3(s*17.8,2.96,lane),"ffbd74")
  d.detail(s*12.18,3.46,lane,.5,.38,3.37,"16223b")
  d.signboard(Vector3(s*11.91,3.45,lane),-s*PI/2,"25   /   MEWS" if s<0 else "EAST CUT",.005,2.55)
  # Back-of-block parking courts leave a continuous pedestrian and wall-run path.
  d.detail(s*31,.007,0,8.1,.01,69,"444e66")
  for j in range(-10,11):
   d.detail(s*32.4,.022,j*3,4.83,.018,.077,"f2ddb6")
   d.detail(s*34.52,.085,j*3+1.45,.19,.155,1.57,"eb9e3e")
  for j in [-9,-6,-2,0,1,5,9]:
   if absf(j*3+1.5-lane)<4:continue
   place("Wagon",Vector3(s*32.4,.03,j*3+1.5),s*PI/2,Vector3.ONE,68)
  for j in [-20,-10,11,20]:
   place("Bin",Vector3(s*26.22,0,j),0,Vector3.ONE,45)
   d.detail(s*26.26,.22,j+.92,.78,.44,.88,"89543c")
 place("Postbox",Vector3(-9.3,0,-1.6),PI/2,Vector3.ONE,55)
 for k in 6:place("Cone",Vector3(10.35,0,6.4+k*1.4),0,Vector3.ONE,48)
 flush()
