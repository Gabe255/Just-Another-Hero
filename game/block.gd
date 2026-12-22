extends Node3D
# Prototype collision and street simulation.
var borough=preload("res://borough.gd").new()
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

func avatar(h):
 h.shield=MeshInstance3D.new()
 h.shield.mesh=QuadMesh.new()
 h.shield.mesh.size=Vector2(1.96,2.06)
 h.shield.position=Vector3(0,.18,-.8)
 h.shield.material_override=ShaderMaterial.new()
 h.shield.material_override.shader=preload("res://assets/art/shaders/barrier.gdshader")
 h.shield.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 h.visual.add_child(h.shield)
 h.shield.hide()
 # The changing room: a photo booth on the pavement behind the patrol spawn.
 box(self,BOOTH+Vector3.UP*1.25,Vector3(1.5,2.5,1.6),NAVY,true).hide()
 var booth=MeshInstance3D.new()
 booth.mesh=borough.library.PhotoBooth
 booth.material_override=borough.enamel()
 add_child(booth)
 booth.position=BOOTH
 booth.rotation.y=PI*.5
 booth.visibility_range_end=90
 districts.words(BOOTH+Vector3(.665,2.56,0),PI*.5,"PHOTOS","c8433f",.0042,60)

const BOOTH=Vector3(-9.3,0,20) # curtain faces the street
func at_booth(hero):
 return hero.position.distance_to(BOOTH)<2.35 and hero.is_on_floor() and not hero.flying and not carried

func vehicle(x,z,paint):
 var car=borough.vehicle(self,x,z,paint)
 car.loosened.connect(func(c):wild.append(c))
 return car

var sun:DirectionalLight3D
var env:Environment
var sky_mat:ShaderMaterial
var sky_top:Color
var sky_low:Color
# Hour keys: [hour, sun pitch, sun colour, sun energy, sky top, horizon, ambient colour, ambient energy, glow]
const DAY=[
 [0.0,-35,"8fa2ea",.34,"0a1030","27306a","6474b4",.68,1.0],
 [5.0,-12,"ff9d6b",.18,"1a2350","d5806b","7d74a4",.5,.8],
 [7.0,-24,"ffd2a0",.62,"5d9be6","f3c9a3","c2cbee",.66,.55],
 [12.0,-58,"fffaf0",.88,"3f8ee8","b6dcff","d6e0fb",.74,.45],
 [17.0,-30,"ffd9a8",.8,"4b8ee0","f6d2a8","d6d6ee",.7,.5],
 [19.0,-10,"ff8f5a",.5,"34447f","ff9a6a","b494b4",.6,.75],
 [20.5,-20,"9aa0ec",.34,"141b46","6d56a0","6a72b2",.66,1.0],
 [24.0,-35,"8fa2ea",.34,"0a1030","27306a","6474b4",.68,1.0]]

var hour=13.0 # what the sky shows; scenes set it without moving the clock
func daylight(clock_minutes:float):
 var h=fposmod(clock_minutes/60.0,24.0)
 hour=h
 borough.lighting(h)
 districts.set_time(clock_minutes)
 var i=0
 while DAY[i+1][0]<h:i+=1
 var a=DAY[i]
 var b=DAY[i+1]
 var t=smoothstep(a[0],b[0],h)
 var c=func(k):return Color(a[k]).lerp(Color(b[k]),t)
 sun.rotation_degrees=Vector3(lerpf(a[1],b[1],t),-28+(h-12)*6,0)
 sun.light_color=c.call(2)
 sun.light_energy=lerpf(a[3],b[3],t)
 paint_sky(c.call(4),c.call(5),borough.night,.42)
 sky_mat.set_shader_parameter("drift",clock_minutes*.012)
 env.ambient_light_color=c.call(6)
 env.ambient_light_energy=lerpf(a[7],b[7],t)
 env.fog_light_color=c.call(5).lerp(c.call(6),.5)
 env.glow_intensity=lerpf(a[8],b[8],t)

func paint_sky(top,low,night,cover):
 sky_top=top
 sky_low=low
 sky_mat.set_shader_parameter("sky_top_color",top)
 sky_mat.set_shader_parameter("sky_horizon_color",low)
 sky_mat.set_shader_parameter("cloud_lit",low.lerp(Color.WHITE,.62*(1-night)).lerp(top,.35*night)*lerpf(1.75,1,night)) # film curve dims plain white
 sky_mat.set_shader_parameter("cloud_shade",low.lerp(top,.4).lerp(Color.WHITE,.25*(1-night))*lerpf(1.3,1,night))
 sky_mat.set_shader_parameter("night",night)
 sky_mat.set_shader_parameter("cover",cover)

func build():
 add_child(borough)
 district.kit=borough
 district.srgb=true
 sun=DirectionalLight3D.new()
 sun.directional_shadow_max_distance=78
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 sun.shadow_bias=.046
 add_child(sun)
 sun.rotation_degrees=Vector3(-48,-28,0)
 sun.shadow_enabled=not preload("res://patrol.gd").lite() # browser/iPad WebGL can't afford real-time shadows
 sun.light_energy=.83
 var sky=WorldEnvironment.new()
 env=Environment.new()
 sky.environment=env
 sky_mat=ShaderMaterial.new()
 sky_mat.shader=preload("res://assets/art/shaders/comic_sky.gdshader")
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.sky_material=sky_mat
 env.sky.radiance_size=Sky.RADIANCE_SIZE_32 # repainted as the clock moves, so keep it tiny
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("d1ddfa")
 env.ambient_light_energy=0.58
 env.fog_enabled=true
 env.fog_light_color=Color("c8d6f2")
 env.fog_density=.00215
 env.fog_sky_affect=0.0
 # Comic punch: filmic tonemap, a little extra saturation, bloom on signs, windows and power energy.
 env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 env.tonemap_white=6.0
 env.adjustment_enabled=true
 env.adjustment_saturation=1.09
 env.adjustment_contrast=1.03
 env.glow_enabled=not preload("res://patrol.gd").lite()
 env.glow_intensity=.55
 env.glow_bloom=.04
 env.glow_hdr_threshold=.9
 env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN
 add_child(sky)
 daylight(1050.0)
 borough.masonry(box(self,Vector3(0,-.52,0),Vector3(72,1,72),"8996ac",true),"b9b9bc",3)
 borough.masonry(box(self,Vector3(0,-.01,0),Vector3(17,.02,71),"384561"),"545a75",2)
 add_child(district)
 for s in [-1,1]:
  box(self,Vector3(s*8,.01,0),Vector3(.16,.02,70),"ffc55e")
  for i in range(7):
   var z=i*10-30
   var height=9+(i*7+3*s+12)%17
   borough.shell(self,s,i,z,height)
   district.frontage(s,i,z,height)
  parked.append(vehicle(s*7.05,14,"984ad8"))
  for z in [-25,9,30]:
   cars.append(vehicle(s*4.75,z,"ed9a29" if s>0 else "35aaae"))
   cars[-1].lane=float(s)
   cars[-1].driven=true
 for i in range(15):
  box(self,Vector3(0,.015,i*4-28),Vector3(.12,.02,1.8),"fff4cb")
 for i in range(-7,8):
  box(self,Vector3(i,.02,-3),Vector3(.54,.02,3),"cbdbeb")
 for i in [-1,1]:
  box(self,Vector3(0,.4 if i==1 else .64,8*i),Vector3(4,.8 if i==1 else 1.28,.5),"ff8159",true)
  box(self,Vector3(0,.83 if i==1 else 1.31,8*i),Vector3(4,.08,.5),"ffdf75")
 box(self,Vector3(0,5,-33),Vector3(22,10,6),"435681",true)
 borough.dress(district)
 district.finish(self)
 districts.build(self)
 add_child(districts)
 borough.pour()

# Carry a parked car anywhere, then throw it (Strike) or set it down (Use). Thrown cars only ever hurt foes.
var thrown=null
var thrown_time=0.0
var wild=[] # cars that aren't where their owners left them
var walker_ # the hero, as far as a driver is concerned
var honk=0.0
signal grazed(car,v)
signal honked(at)

func lift(hero,available):
 if carried:
  var g=hero.visual.gesture
  var over=hero.position+Vector3.UP*(2.7+sin(hero.clock*7)*.035*float(hero.velocity.length()>1))+hero.visual.global_basis.z*.5*g.windup()
  carried.position=carried.position.lerp(over,g.hoist())
  carried.rotation.z=lerpf(carried.rotation.z,hero.bank*.5,1-exp(-4*get_physics_process_delta_time()))
  var away=-hero.pivot.global_basis.z
  if hero.toss or Input.is_action_just_pressed("use"):
   var thrown_=hero.toss
   if not thrown_: # set down at arm's length
    carried.position=hero.position+hero.open_way(away,5.4,5)*3.4+Vector3.UP*1.2
    hero.visual.gesture.start("press")
   drop(hero)
   if thrown_:
    thrown.linear_velocity=(away+Vector3.UP*.3).normalized()*30+hero.velocity*.4
    thrown.angular_velocity=away.cross(Vector3.UP).normalized()*-3.2+Vector3(0,randf_range(-1.4,1.4),0)
   return ""
  return "Set down   /   Strike to throw"
 if available and thrown==null:
  for car in parked+districts.kerbside:
   if hero.position.distance_to(car.position)<3.3 and car.visible:
    if Input.is_action_just_pressed("use"):
     if not car.has_meta("home"):car.set_meta("home",car.transform)
     wild.erase(car)
     car.park()
     car.collision_layer=0
     carried=car
     var to=car.position-hero.position
     hero.visual.rotation.y=atan2(-to.x,-to.z)
     hero.visual.gesture.start("lift")
    return "Lift parked car"
 return ""

func drop(hero):
 thrown=carried
 carried=null
 thrown_time=0
 thrown.collision_layer=thrown.LAYER
 thrown.add_collision_exception_with(hero)
 thrown.knock(Vector3.ZERO,thrown.global_position)

func fly_car(dt,hero):
 walker_=hero
 honk-=dt
 if thrown:
  thrown_time+=dt
  if thrown_time>1.2 or (thrown_time>.45 and thrown.linear_velocity.length()<4):
   thrown.remove_collision_exception_with(hero)
   thrown=null
 for car in wild.duplicate():
  car.roll(dt)
  if car.linear_velocity.length()>5:grazed.emit(car,car.linear_velocity)
  if car.driven:
   if car.still>2.2:
    wild.erase(car)
    car.recover()
  elif car.position.y<-6 or (car.position.distance_to(hero.position)>55 and car.get_meta("home").origin.distance_to(hero.position)>25):tow(car) # the city sorts it out once you're well away

func tow(car):
 wild.erase(car)
 car.park(car.get_meta("home"))
 car.remove_meta("home")

func tidy():
 carried=null
 thrown=null
 for car in wild.duplicate():
  if car.driven:
   wild.erase(car)
   car.recover()
  else:tow(car)

# How far a driver can go before you're on the bonnet, or into the car you left there.
func room_for(car,way,travel):
 var list=wild.map(func(c):return [c.position,5.0,1.9])
 if walker_ and absf(walker_.position.y)<1.4:list.append([walker_.position,4.0,1.5])
 for q in list:
  var d=q[0]-car.position
  var ahead=d.dot(way)
  if ahead<1 or ahead>14 or absf(d.dot(way.cross(Vector3.UP)))>q[2]:continue
  travel=minf(travel,maxf(0,ahead-q[1]))
  if ahead<6 and honk<=0:
   honk=randf_range(2.5,5)
   honked.emit(car.position)
 return travel

func tick(dt,alert):
 var red=district.advance(dt)
 districts.advance(dt)
 for car in cars:
  if car.loose:continue
  var s=car.lane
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
  travel=room_for(car,Vector3(0,0,s),travel)
  # Keep the medical van's approach on the west side free.
  car.steer(Vector3(4.75 if s>0 else -4.75-2.4*smoothstep(0,8,-z),.53,wrapf(z+s*travel,-34,34)),0.0,dt,districts.clear_of(car.position))
 for n in people:
  if alert and abs(n.position.z+12)<6:
   n.position.z+=dt*3*(1 if n.position.z>=-12 else -1)
  else: n.position.z=wrapf(n.position.z+dt*sign(n.position.x),-34,34)
