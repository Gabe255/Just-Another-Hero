extends Node3D
# Disposable collision and readability placeholders only.
const NAVY="172343"
const ICE="78ebff"
var people=[]
var cars=[]
var carried
var parked=[]

func box(parent,p,size,color,solid=false):
 var n=MeshInstance3D.new()
 n.mesh=BoxMesh.new()
 n.mesh.size=size
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color(color)
 n.material_override=mat
 parent.add_child(n)
 n.position=p
 if solid:
  var body=StaticBody3D.new()
  n.add_child(body)
  var shape=CollisionShape3D.new()
  shape.shape=BoxShape3D.new()
  shape.shape.size=size
  body.add_child(shape)
 return n

func tag(parent,p,title,color="ffffff"):
 var label=Label3D.new()
 parent.add_child(label)
 label.position=p
 label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 label.font_size=42
 label.outline_size=12
 label.pixel_size=0.009
 label.text=title
 label.modulate=Color(color)
 return label

func avatar(h):
 h.cable=box(self,Vector3.ZERO,Vector3.ONE,ICE)
 h.cable.hide()
 h.shield=MeshInstance3D.new()
 h.shield.mesh=QuadMesh.new()
 h.shield.mesh.size=Vector2(1.96,2.06)
 h.shield.position=Vector3(0,.18,-.8)
 h.shield.material_override=ShaderMaterial.new()
 h.shield.material_override.shader=preload("res://assets/art/shaders/barrier.gdshader")
 h.shield.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 h.visual.add_child(h.shield)
 h.shield.hide()
 # Temporary changing booth beside the patrol spawn.
 box(self,Vector3(-3,1.25,15),Vector3(1.5,2.5,1.45),NAVY,true)
 box(self,Vector3(-3,2.38,15),Vector3(1.54,.12,1.5),ICE)
 tag(self,Vector3(-3,2.75,15),"SUIT CHANGE",ICE).pixel_size=.005

func at_booth(hero):
 return hero.position.distance_to(Vector3(-3,0,15))<2.35 and hero.is_on_floor() and not hero.flying and not carried

func build():
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-48,-28,0)
 sun.shadow_enabled=true
 var sky=WorldEnvironment.new()
 sky.environment=Environment.new()
 sky.environment.background_mode=Environment.BG_COLOR
 sky.environment.background_color=Color("91ceff")
 sky.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 sky.environment.ambient_light_color=Color("d1ddfa")
 sky.environment.ambient_light_energy=0.75
 add_child(sky)
 box(self,Vector3(0,-.52,0),Vector3(72,1,72),"8996ac",true)
 box(self,Vector3(0,-.01,0),Vector3(17,.02,71),"384561")
 for s in [-1,1]:
  box(self,Vector3(s*8,.01,0),Vector3(.16,.02,70),"ffc55e")
  for i in range(7):
   var z=i*10-30
   var height=9+(i*7+3*s+12)%17
   var x=s*19
   box(self,Vector3(x,height*.5,z),Vector3(13,height,9.8),["42628e","ba6372","635b92","277989"][i%4],true)
   box(self,Vector3(s*12.2,3,z),Vector3(1.3,.28,9),"ffb351" if i%2 else ICE)
   for j in range(1,int(height/3)):
    box(self,Vector3(s*12.44,j*3+1.4,z),Vector3(.2,1.5,8),"254168")
   box(self,Vector3(s*12.44,1.4,z),Vector3(.22,2.7,7),"192d50")
   var npc=box(self,Vector3(s*10,.72,z),Vector3(.48,1.44,.48),["f56353","ffcf61","38beae"][i%3])
   box(npc,Vector3(0,.92,0),Vector3(.38,.38,.38),"995844")
   people.append(npc)
  var parked_car=box(self,Vector3(s*7.6,.53,14),Vector3(1.9,1,3.9),"bd67f5")
  box(parked_car,Vector3(0,.76,0),Vector3(1.7,.6,2.1),NAVY)
  parked.append(parked_car)
  for z in [-25,9,30]:
   var car=box(self,Vector3(s*6,.53,z),Vector3(1.9,1,3.9),"ffb23e" if s>0 else "42c8bf")
   box(car,Vector3(0,.76,0),Vector3(1.7,.6,2.1),NAVY)
   cars.append(car)
 for i in range(15):
  box(self,Vector3(0,.015,i*4-28),Vector3(.12,.02,1.8),"fff4cb")
 for i in range(-7,8):
  box(self,Vector3(i,.02,-3),Vector3(.54,.02,3),"cbdbeb")
 for i in [-1,1]:
  box(self,Vector3(0,.4 if i==1 else .64,8*i),Vector3(4,.8 if i==1 else 1.28,.5),"ff8159",true)
  box(self,Vector3(0,.83 if i==1 else 1.31,8*i),Vector3(4,.08,.5),"ffdf75")
 box(self,Vector3(0,5,-33),Vector3(22,10,6),"435681",true)
 tag(self,Vector3(0,6,-29.8),"WESTBROOK    /    TRANSIT","fff190")

func lift(hero,available):
 if carried:
  carried.position=hero.position+Vector3.UP*2.7
  if available and Input.is_action_just_pressed("use"):
   var landing=hero.position+Vector3.FORWARD.rotated(Vector3.UP,hero.pivot.rotation.y)*3.6
   if not hero.is_on_floor() or abs(landing.x)>11 or abs(landing.z)>26 or abs(abs(landing.z)-8)<2.5 and abs(landing.x)<3:
    return "Land on a clear stretch of street first"
   landing.y=.53
   carried.position=landing
   carried=null
   return "Car lowered"
  return "Use   /   Lower car ahead on street"
 if available:
  for car in parked:
   if hero.position.distance_to(car.position)<3.3:
    if Input.is_action_just_pressed("use"):carried=car
    return "Use   /   Lift parked car"
 return ""

func tick(dt,alert):
 for car in cars:
  if alert and abs(car.position.z+12)<4: continue
  car.position.z=wrapf(car.position.z+sign(car.position.x)*dt*7,-34,34)
 for n in people:
  if alert and abs(n.position.z+12)<6:
   n.position.z+=dt*3*(1 if n.position.z>=-12 else -1)
  else: n.position.z=wrapf(n.position.z+dt*sign(n.position.x),-34,34)
