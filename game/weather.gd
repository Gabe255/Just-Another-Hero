extends Node3D
## Sky moods that change every few hours: clear, rain, storm, fog and the odd snow day.
const KINDS={
 #        dark, fog, rain amount, wind, grey sky
 "clear":[0.0,.00215,0.0],
 "rain":[.34,.0052,.6],
 "storm":[.55,.0070,1.0],
 "fog":[.24,.0170,0.0],
 "snow":[.14,.0062,.7]}
const LINES={"rain":"Rain. Great. My good jacket is on the balcony.","storm":"Big storm rolling in. If you run on lightning, now's the time to look up.","fog":"Can't see past the end of the block. Watch for rooftops.","snow":"SNOW DAY! Classes are cancelled. Crime, sadly, is not."}
var game
var kind="clear"
var force="" # story scenes and tests pick their own sky
var dark=0.0
var fog=.00215
var wet=0.0
var puddles=0.0
var flakes=0.0
var white=0.0
var strike=9.0
var flash=0.0
var drops=MultiMeshInstance3D.new()
var hiss=AudioStreamPlayer.new()
var men=[]

func setup(g):
 game=g
 add_child(drops)
 drops.multimesh=MultiMesh.new()
 drops.multimesh.transform_format=MultiMesh.TRANSFORM_3D
 drops.multimesh.use_custom_data=true
 drops.multimesh.mesh=QuadMesh.new()
 drops.multimesh.instance_count=420 if g.lite() else 900
 var r=RandomNumberGenerator.new()
 r.seed=4
 for i in drops.multimesh.instance_count:
  drops.multimesh.set_instance_transform(i,Transform3D())
  drops.multimesh.set_instance_custom_data(i,Color(r.randf(),r.randf(),r.randf(),float(i)/drops.multimesh.instance_count))
 drops.custom_aabb=AABB(Vector3(-400,-50,-400),Vector3(800,300,800))
 drops.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 drops.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://assets/city/rain.gdshader")
 drops.material_override=mat
 drops.hide()
 add_child(hiss)
 var loop=g.sfx.make(2.0,func(_t,n,_f):return n.call(.55)*.3)
 loop.loop_mode=AudioStreamWAV.LOOP_FORWARD
 loop.loop_end=int(2.0*g.sfx.RATE)
 hiss.stream=loop
 g.sfx.sounds.thunder=g.sfx.make(2.2,func(t,n,f):return (n.call(lerpf(.3,.02,minf(t*1.4,1)))*1.2*exp(-t*1.5)*(.7+.3*sin(t*31))+sin(f.call(52.0,24.0,t,.5))*exp(-t*2.2)*.5))

# The same day always has the same weather, so a reload never changes the sky.
func forecast(day,hour):
 if day%7==5:return "snow"
 var part=int(hour)/4
 if day==1:return "storm" if part==5 else "clear"
 var roll=posmod(hash(day*31+part*7),100)
 return "clear" if roll<52 else ("rain" if roll<70 else ("storm" if roll<84 else "fog"))

func tick(dt):
 var city=game.city
 var outside=city.inside.place==""
 var want=force if force!="" else forecast(int(city.data.day),city.hour())
 if want!=kind:
  kind=want
  if LINES.has(kind) and outside and game.voice_time<=0 and game.incident.info.closed:game.subtitle("Jordan",LINES[kind],4.4,1)
  snowmen(kind=="snow")
 var k=KINDS[kind]
 dark=move_toward(dark,k[0],dt*.08)
 fog=move_toward(fog,k[1],dt*.0012)
 wet=move_toward(wet,k[2],dt*.12)
 if kind in ["rain","storm"]:flakes=0.0
 elif kind=="snow":flakes=1.0
 white=move_toward(white,1.0 if kind=="snow" else 0.0,dt*.06)
 RenderingServer.global_shader_parameter_set("snow",white)
 puddles=move_toward(puddles,wet,dt*(.05 if wet>puddles else .008)) # fill in twenty seconds, dry in two minutes
 RenderingServer.global_shader_parameter_set("wet",puddles)
 drops.visible=outside and wet>.02
 if drops.visible:
  var mat=drops.material_override
  mat.set_shader_parameter("eye",game.hero.camera.global_position)
  mat.set_shader_parameter("flakes",flakes)
  mat.set_shader_parameter("amount",wet)
 var loud=wet*(1-flakes)*(1.0 if outside else .25)
 if loud>.02:
  if not hiss.playing:hiss.play()
  hiss.volume_db=linear_to_db(loud)-19
 elif hiss.playing:hiss.stop()
 if outside:light()
 if kind=="storm":storm(dt,outside)
 flash=maxf(0,flash-dt*3.4)

# Runs after the clock has painted the sky for this minute.
func light():
 var b=game.block
 var grey=Color("64718a").lerp(Color("1c2338"),b.borough.night) # slate by day, ink by night
 b.paint_sky(b.sky_top.lerp(grey.darkened(.25),dark*1.5),b.sky_low.lerp(grey,dark*1.5),b.borough.night,lerpf(.42,.95,minf(1,dark*2.2)))
 b.sun.light_energy*=1.0-dark*.8
 b.env.ambient_light_energy=b.env.ambient_light_energy*(1.0-dark*.22)+flash*1.5
 b.env.fog_density=fog
 b.env.fog_light_color=b.env.fog_light_color.lerp(grey,minf(1,dark*1.6))
 b.sun.light_color=b.sun.light_color.lerp(Color("b9c8e6"),dark)

func storm(dt,outside):
 var h=game.hero
 if outside and h.origin==0 and not h.civilian:game.charge(dt*2.2) # the air itself feeds him
 strike-=dt
 if strike>0:return
 strike=randf_range(7,14)
 var effects=game.profile.data.get("effects",true)
 if effects:flash=1.0
 game.sfx.play("thunder",randf_range(.85,1.1),-3 if outside else -14)
 if not outside:return
 if h.origin==0 and not h.civilian and h.position.y>14:
  h.fx.bolt(h.position+Vector3(randf_range(-6,6),34,randf_range(-6,6)),h.position+Vector3.UP,true)
  h.fx.impact(h.position+Vector3.UP,2.0)
  h.shake=.7
  game.charge(30)
  game.notify("Lightning feeds you.   Super +30")
 else:
  var way=Vector3.FORWARD.rotated(Vector3.UP,h.pivot.rotation.y+randf_range(-.8,.8))
  var at=h.position+way*randf_range(60,95)
  h.fx.bolt(at+Vector3(randf_range(-12,12),70,0),Vector3(at.x,8,at.z),true)

# Somebody was up early.
func snowmen(on):
 for n in men:n.queue_free()
 men.clear()
 if not on:return
 for p in [Vector3(-10.4,0,6),Vector3(10.6,0,-9),Vector3(-22,0,66),Vector3(-70,0,70),Vector3(94,0,74),Vector3(-52,0,-54)]:
  var n=game.block.borough.prop("Snowman")
  add_child(n)
  n.position=p
  n.rotation.y=p.x
  men.append(n)
