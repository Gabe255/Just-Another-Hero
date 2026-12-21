extends Node3D
# Prototype collision and street simulation.
var district=preload("res://westbrook.gd").new()
var districts=preload("res://districts.gd").new()
const NAVY="172343"
const ICE="78ebff"
var people=[]
var cars=[]
var carried
var parked=[]
var walkers=[]
var hazard_z=999.0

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

func vehicle(x,z,paint):
 var car=box(self,Vector3(x,.53,z),Vector3(1.9,.65,3.9),paint)
 box(car,Vector3(0,.62,0),Vector3(1.71,.63,2.15),NAVY)
 box(car,Vector3(0,.95,0),Vector3(1.73,.09,2.17),paint)
 for side in [-1,1]:
  box(car,Vector3(side*.86,.61,0),Vector3(.055,.65,.1),paint)
  box(car,Vector3(0,-.21,side*1.96),Vector3(1.84,.16,.05),NAVY)
  for end in [-1,1]:
   box(car,Vector3(side*.65,.12,end*1.96),Vector3(.44,.17,.05),"ffedc9" if end==sign(x) else "ed253f")
   var wheel=MeshInstance3D.new()
   wheel.mesh=CylinderMesh.new()
   wheel.mesh.top_radius=.34
   wheel.mesh.bottom_radius=.34
   wheel.mesh.height=.24
   wheel.mesh.radial_segments=14
   wheel.material_override=StandardMaterial3D.new()
   wheel.material_override.albedo_color=Color("15182b")
   car.add_child(wheel)
   wheel.position=Vector3(side*.89,-.19,end*1.19)
   wheel.rotation.z=PI/2
 return car

var sun:DirectionalLight3D
var env:Environment
var sky_mat:ProceduralSkyMaterial
# Hour keys: [hour, sun pitch, sun colour, sun energy, sky top, horizon, ambient colour, ambient energy, glow]
const DAY=[
 [0.0,-35,"8090d0",.22,"070b1d","1b2147","56649e",.52,1.0],
 [5.0,-12,"ff9d6b",.18,"1a2350","d5806b","69608a",.36,.8],
 [7.0,-24,"ffd2a0",.62,"5d9be6","f3c9a3","b7c2e8",.5,.55],
 [12.0,-58,"fffaf0",.88,"3f8ee8","b6dcff","d1ddfa",.6,.45],
 [17.0,-30,"ffd9a8",.8,"4b8ee0","f6d2a8","cfd2ec",.56,.5],
 [19.0,-10,"ff8f5a",.5,"34447f","ff9a6a","a98aa8",.44,.75],
 [20.5,-20,"8c8fd6",.24,"0f1532","5a4a86","5c639e",.5,1.0],
 [24.0,-35,"8090d0",.22,"070b1d","1b2147","56649e",.52,1.0]]

func daylight(clock_minutes:float):
 var h=fposmod(clock_minutes/60.0,24.0)
 var i=0
 while DAY[i+1][0]<h:i+=1
 var a=DAY[i]
 var b=DAY[i+1]
 var t=smoothstep(a[0],b[0],h)
 var c=func(k):return Color(a[k]).lerp(Color(b[k]),t)
 sun.rotation_degrees=Vector3(lerpf(a[1],b[1],t),-28+(h-12)*6,0)
 sun.light_color=c.call(2)
 sun.light_energy=lerpf(a[3],b[3],t)
 sky_mat.sky_top_color=c.call(4)
 sky_mat.sky_horizon_color=c.call(5)
 sky_mat.ground_horizon_color=c.call(5)
 sky_mat.ground_bottom_color=c.call(4).darkened(.5)
 env.ambient_light_color=c.call(6)
 env.ambient_light_energy=lerpf(a[7],b[7],t)
 env.fog_light_color=c.call(5).lerp(c.call(6),.5)
 env.glow_intensity=lerpf(a[8],b[8],t)

func build():
 sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-48,-28,0)
 sun.shadow_enabled=not preload("res://patrol.gd").lite() # browser/iPad WebGL can't afford real-time shadows
 sun.light_energy=.83
 var sky=WorldEnvironment.new()
 env=Environment.new()
 sky.environment=env
 sky_mat=ProceduralSkyMaterial.new()
 sky_mat.sun_angle_max=12.0
 sky_mat.sky_curve=0.12
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.sky_material=sky_mat
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("d1ddfa")
 env.ambient_light_energy=0.58
 env.fog_enabled=true
 env.fog_light_color=Color("c8d6f2")
 env.fog_density=.0035
 env.fog_sky_affect=0.0
 # Comic punch: filmic tonemap, a little extra saturation, bloom on signs, windows and power energy.
 env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 env.tonemap_white=6.0
 env.adjustment_enabled=true
 env.adjustment_saturation=1.14
 env.adjustment_contrast=1.06
 env.glow_enabled=not preload("res://patrol.gd").lite()
 env.glow_intensity=.55
 env.glow_bloom=.04
 env.glow_hdr_threshold=.9
 env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN
 add_child(sky)
 daylight(1050.0)
 box(self,Vector3(0,-.52,0),Vector3(72,1,72),"8996ac",true)
 box(self,Vector3(0,-.01,0),Vector3(17,.02,71),"384561")
 add_child(district)
 for s in [-1,1]:
  box(self,Vector3(s*8,.01,0),Vector3(.16,.02,70),"ffc55e")
  for i in range(7):
   var z=i*10-30
   var height=9+(i*7+3*s+12)%17
   var x=s*19
   box(self,Vector3(x,height*.5,z),Vector3(13,height,9.8),["42628e","ba6372","635b92","277989"][i%4],true)
   district.frontage(s,i,z,height)
  parked.append(vehicle(s*7.6,14,"984ad8"))
  for z in [-25,9,30]:
   cars.append(vehicle(s*5.45,z,"ed9a29" if s>0 else "35aaae"))
 for i in range(15):
  box(self,Vector3(0,.015,i*4-28),Vector3(.12,.02,1.8),"fff4cb")
 for i in range(-7,8):
  box(self,Vector3(i,.02,-3),Vector3(.54,.02,3),"cbdbeb")
 for i in [-1,1]:
  box(self,Vector3(0,.4 if i==1 else .64,8*i),Vector3(4,.8 if i==1 else 1.28,.5),"ff8159",true)
  box(self,Vector3(0,.83 if i==1 else 1.31,8*i),Vector3(4,.08,.5),"ffdf75")
 box(self,Vector3(0,5,-33),Vector3(22,10,6),"435681",true)
 district.finish(self)
 districts.build(self)
 add_child(districts)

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
 var red=district.advance(dt)
 districts.advance(dt)
 for car in cars:
  var s=sign(car.position.x)
  var z=car.position.z
  var speed=3.0 if alert and abs(z+12)<9 else 7.0
  var travel=speed*dt
  var to_line=(-3-z)*s-4.35
  var hold=red
  # Yield to anyone still on the crosswalk, whatever the signal says.
  for w in walkers:
   if absf(w.z+3)<1.7 and absf(w.x)<8.7:hold=true
  if hold and to_line>=-.001:travel=minf(travel,maxf(0,to_line))
  var to_wreck=(hazard_z-z)*s-6.0
  if to_wreck>=-.001 and to_wreck<30:travel=minf(travel,maxf(0,to_wreck))
  for other in cars:
   if car==other or sign(other.position.x)!=s:continue
   var gap=wrapf((other.position.z-z)*s,0,68)
   travel=minf(travel,maxf(0,gap-5.2))
  car.position.z=wrapf(z+s*travel,-34,34)
  # Keep the medical van's approach on the west side free.
  if s<0:car.position.x=-5.45-2.27*smoothstep(0,8,-z)
 for n in people:
  if alert and abs(n.position.z+12)<6:
   n.position.z+=dt*3*(1 if n.position.z>=-12 else -1)
  else: n.position.z=wrapf(n.position.z+dt*sign(n.position.x),-34,34)
