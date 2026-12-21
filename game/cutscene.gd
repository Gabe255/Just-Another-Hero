extends Node3D
## Opening cutscene, played in the real world with its own camera: letterbox, comic captions, subtitles.
## A shot: len, cam [from, look from, to, look to], cap [[at, text]], say [[at, who, text]], enter, tick(dt, t).
signal finished
const LAB=Vector3(0,0,-400)
const FLAT=preload("res://power_fx.gd")
const AVATAR=preload("res://avatar.gd")
const SPEAKERS={"YOU":"63efff","JORDAN":"ffb45c"}
var game
var hero
var cam=Camera3D.new()
var layer=CanvasLayer.new()
var caption_box=PanelContainer.new()
var caption=Label.new()
var subtitle=RichTextLabel.new()
var title_card
var title_sub
var flash=ColorRect.new()
var skip_hint
var bars=[]
var phone
var shots=[]
var shot=-1
var t=0.0
var armed=0.0
var playing=false
var origin=0
var set_root
var bolts=FLAT.new()
var core_light
var suit
var shake=0.0
var flash_at=-9.0
var transition=ColorRect.new()

func setup(g):
 game=g
 hero=g.hero
 add_child(cam)
 cam.fov=55
 add_child(bolts)
 g.add_child(layer)
 layer.layer=5
 layer.hide()
 for y in [0,584]:
  var bar=ColorRect.new()
  layer.add_child(bar)
  bar.color=Color.BLACK
  bar.position=Vector2(0,y)
  bar.size=Vector2(1152,64)
  bars.append(bar)
 var style=StyleBoxFlat.new()
 style.bg_color=Color("ffe14a")
 style.set_border_width_all(3)
 style.border_color=Color("101018")
 style.set_content_margin_all(12)
 style.shadow_color=Color("0007")
 style.shadow_offset=Vector2(5,5)
 caption_box.add_theme_stylebox_override("panel",style)
 layer.add_child(caption_box)
 caption_box.position=Vector2(44,86)
 caption_box.add_child(caption)
 caption.add_theme_font_size_override("font_size",18)
 caption.add_theme_color_override("font_color",Color("101018"))
 caption.custom_minimum_size.x=420
 caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 layer.add_child(subtitle)
 subtitle.bbcode_enabled=true
 subtitle.fit_content=true
 subtitle.scroll_active=false
 subtitle.position=Vector2(96,508)
 subtitle.size=Vector2(960,70)
 subtitle.add_theme_font_size_override("normal_font_size",22)
 subtitle.add_theme_constant_override("outline_size",8)
 subtitle.add_theme_color_override("font_outline_color",Color("05081a"))
 title_card=g.label(layer,Vector2(0,232),78,"ffe14a")
 title_card.text="JUST ANOTHER HERO"
 title_sub=g.label(layer,Vector2(0,330),20,"ffffff")
 title_sub.text="CHAPTER 1   /   JUST A REGULAR TUESDAY"
 for l in [title_card,title_sub]:
  l.custom_minimum_size.x=1152
  l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  l.add_theme_constant_override("outline_size",16 if l==title_card else 7)
  l.add_theme_color_override("font_outline_color",Color("101018"))
 phone=g.plate(layer,Vector2(760,150),Vector2(300,128),"0b1430f4","ff5a6a",3,16)
 g.label(phone,Vector2(18,12),13,"ff5a6a").text="CITYWATCH   •   ALERT"
 var body=g.label(phone,Vector2(18,38),17)
 body.text="Drones attacking a courier at the Loop St crossing. Westbrook."
 body.custom_minimum_size.x=264
 body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 skip_hint=g.label(layer,Vector2(900,600),18,"dbe7ff")
 skip_hint.custom_minimum_size.x=230
 skip_hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 layer.add_child(flash)
 flash.size=Vector2(1152,648)
 flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
 layer.add_child(transition)
 transition.size=Vector2(1152,648)
 transition.mouse_filter=Control.MOUSE_FILTER_IGNORE
 transition.color=Color(0,0,0,0)
 set_process(false)

func play(which):
 origin=which
 hero.origin=which
 hero.reset()
 game.city.events.clear()
 shots=script_for(which)
 shot=-1
 t=0.0
 armed=0.0
 playing=true
 layer.show()
 cam.make_current()
 next_shot()
 set_process(true)

# A press jumps to the next shot and arms the skip; a second press within 2.5 s skips the rest.
func press():
 if armed>0:stop()
 else:
  armed=2.5
  next_shot()

func next_shot():
 shot+=1
 t=0.0
 flash_at=-9.0
 if shot>=shots.size():
  stop()
  return
 var s=shots[shot]
 shake=0.0
 transition.color=Color(0,0,0,1)
 caption_box.hide()
 subtitle.text=""
 title_card.hide()
 title_sub.hide()
 phone.hide()
 if s.has("enter"):s.enter.call()

func stop():
 playing=false
 set_process(false)
 layer.hide()
 bolts.lines.clear_surfaces()
 outdoors()
 if set_root:
  set_root.queue_free()
  set_root=null
 suit=null
 hero.visible=true
 finished.emit()

func _process(dt):
 dt=minf(dt,.05)
 t+=dt
 game.sfx.set_music(false,dt)
 armed=maxf(0,armed-dt)
 skip_hint.text="TAP AGAIN TO SKIP ALL  ▶▶" if armed>0 else "Tap: next  ▶     Double-tap: skip  ▶▶"
 var s=shots[shot]
 transition.color=Color(0,0,0,maxf(1.0-smoothstep(0,.25,t),smoothstep(s.len-.2,s.len,t)))
 var k=smoothstep(0,s.len,t)
 var c=s.cam
 cam.position=c[0].lerp(c[2],k)
 var look=c[1].lerp(c[3],k)
 if shake>0:
  shake=maxf(0,shake-dt*1.6)
  cam.position+=Vector3(randf()-.5,randf()-.5,0)*shake*.25
 if cam.position.distance_to(look)>.01:cam.look_at(look)
 for line in s.get("cap",[]):
  if t>=line[0]:
   caption.text=line[1]
   caption_box.show()
 for line in s.get("say",[]):
  if t>=line[0]:
   if t-dt<line[0]:
    var duration=clampf(line[2].length()*.05,.58,2.65)
    if line[1]=="YOU":hero.visual.say(duration)
    if line[1]=="JORDAN":
     for actor in game.city.inside.people:
      if actor.id=="Jordan":actor.visual.say(duration)
   var color=SPEAKERS.get(line[1],"ffffff")
   subtitle.text="[center][color=#%s]%s[/color]   %s[/center]"%[color,line[1],line[2]]
 flash.color=Color(1,1,1,clampf(1.0-(t-flash_at)/.6,0,1) if t>=flash_at else 0.0)
 if hero.visible:
  hero.visual.idle(dt)
  if hero.visual.outfit==AVATAR.CIVILIAN:hero.visual.converse()
 bolts.lines.clear_surfaces()
 bolts.active=false
 bolts.eye=cam.global_position
 if s.has("tick"):s.tick.call(dt,t)
 if bolts.active:bolts.lines.surface_end()
 if t>=s.len:next_shot()

func boom(_at):
 flash_at=t
 shake=1.0

func stand(p,face):
 hero.position=p
 var d=face-p
 hero.visual.rotation=Vector3(0,atan2(-d.x,-d.z),0)
 hero.velocity=Vector3.ZERO
 hero.reset_physics_interpolation()

func outdoors():
 if game.city.inside.place!="":
  game.city.inside.close()
  hero.collision_mask=1
  hero.bounds=Vector3.ZERO
  hero.arm.spring_length=4.35
 game.city.street(true)

func glow(p,size,color):
 var n=game.block.box(set_root,p,size,color)
 n.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 return n

func sign3d(p,words,color,px=.006):
 var l=Label3D.new()
 set_root.add_child(l)
 l.position=p
 l.text=words
 l.pixel_size=px
 l.font_size=48
 l.modulate=Color(color)
 l.outline_size=6

# University lab at night. Powered: the energy core. Armored: the suit rig.
# Static pieces batch into MultiMeshes (lit and glowing); blinking LEDs stay separate.
var kit
var glows
var leds=[]
func d(x,y,z,w,h,dd,color,kind="box",yaw=0.0):kit.detail(x,y,z,w,h,dd,color,kind,yaw)
func g(x,y,z,w,h,dd,color,kind="box",yaw=0.0):glows.detail(x,y,z,w,h,dd,color,kind,yaw)

func build_lab():
 set_root=Node3D.new()
 add_child(set_root)
 set_root.position=LAB
 kit=preload("res://westbrook.gd").new()
 glows=preload("res://westbrook.gd").new()
 leds.clear()
 var r=RandomNumberGenerator.new()
 r.seed=7
 var b=game.block
 # Shell: tiled floor, walls with a base stripe, ceiling. Solid boxes only where the camera needs a backdrop.
 b.box(set_root,Vector3(0,-.05,0),Vector3(16,.1,14),"2a2e38")
 for i in range(-8,9):d(i,.003,0,.025,.006,14,"20232c")
 for k in range(-7,8):d(0,.003,k,16,.006,.025,"20232c")
 for z in [-6.6,7]:b.box(set_root,Vector3(0,2.1,z),Vector3(16,4.4,.3),"3b4253")
 for sx in [-1,1]:b.box(set_root,Vector3(sx*8,2.1,0),Vector3(.3,4.4,14),"343a4a")
 b.box(set_root,Vector3(0,4.3,0),Vector3(16,.2,14),"1b1e26")
 for z in [-6.42,6.82]:d(0,.5,z,15.6,1,.04,"2d3341")
 for sx in [-1,1]:d(sx*7.82,.5,0,.04,1,13.6,"2d3341")
 # Night skyline through the back windows.
 for wx in [-5.2,5.2]:
  d(wx,2.5,-6.43,4.2,2.4,.06,"15171d")
  g(wx,2.5,-6.4,3.9,2.1,.02,"0c1a3c")
  for k in 9:
   var hgt=r.randf_range(.6,1.7)
   var bx=wx-1.7+k*.42
   g(bx,1.45+hgt*.5,-6.385,.36,hgt,.01,"162650")
   for wy in int(hgt/.22):
    if r.randf()<.45:g(bx+r.randf_range(-.1,.1),1.55+wy*.22,-6.375,.06,.07,.01,["ffd27a","fff1c4","8fd8ff"][r.randi()%3])
  for k in [-1,0,1]:d(wx+k*1.3,2.5,-6.37,.06,2.2,.04,"15171d")
  d(wx,2.5,-6.37,3.9,.06,.04,"15171d")
  d(wx,1.25,-6.3,4.2,.1,.3,"4a5060")
 # Ceiling: light panels, cable trays, a big duct, sprinkler heads.
 for lx in [-4.5,0,4.5]:
  for lz in [-3.5,1,5]:
   d(lx,4.17,lz,1.3,.05,.7,"4a5060")
   g(lx,4.14,lz,1.2,.02,.6,"dff0ff")
 for tz in [-1.2,3]:
  d(0,3.95,tz,15.6,.06,.45,"5a6070")
  for k in 6:d(-6+k*2.4,3.88,tz,1.6,.08,.32,["d84b4b","3a7bd5","f2c230","2f2f36"][k%4])
 d(-6.4,3.75,0,.9,.6,13.6,"8d939e")
 for k in 7:d(-6.4,3.75,-6+k*2,.94,.64,.05,"6c7486")
 for k in 6:d(-3+k*1.6,4.12,-5,.06,.1,.06,"c9ced6","cyl")
 # Server racks with blinking LEDs, back-left corner, and cable runs across the floor.
 for k in 3:
  var rz=-5.7+k*.85
  d(-7.2,1.1,rz,.9,2.2,.8,"15171d")
  d(-6.74,1.1,rz,.04,2.1,.74,"20232c")
  for row in 9:
   for col in 3:
    var led=b.box(set_root,Vector3(-6.71,.35+row*.2,rz-.22+col*.22),Vector3(.02,.035,.06),"63ff9b")
    led.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    leds.append([led,r.randf()*6,["63ff9b","4fe0ff","ff5a6a","ffd24a"][r.randi()%4]])
 for k in 4:d(-4.5+k*.12,.025,-4.2+k*.07,6,.03,.07,["15171d","2f3a55","15171d","553030"][k],"box",.35)
 # Left wall: whiteboard of bad ideas, shelves of glassware, a fume hood, lab coats by the door.
 d(-7.8,2.2,-1.2,.05,1.5,3.2,"f4f6f8")
 d(-7.77,1.42,-1.2,.12,.06,3.2,"8d939e")
 for k in 3:d(-7.74,1.48,-2.2+k*.3,.03,.03,.14,["d84b4b","3a7bd5","2f2f36"][k])
 for k in 4:
  var sy=.9+k*.55
  d(-7.62,sy,3.2,.36,.04,2.4,"8a8f9c")
  for j in 7:
   var bz=2.2+j*.32+r.randf_range(-.05,.05)
   if r.randf()<.6:d(-7.62,sy+.13,bz,.12,.22,.12,["bfe9ff","9ff0c8","ffd6a0"][r.randi()%3],"cyl")
   else:d(-7.62,sy+.1,bz,.16,.16,.22,["c95a5a","3a7bd5","e8e2d0"][r.randi()%3])
 d(-7.35,1.4,5.6,.9,2.8,1.6,"c9ced6")
 g(-6.92,1.6,5.6,.02,1.0,1.36,"8fd8ff")
 d(-6.9,.95,5.6,.06,.08,1.5,"4a5060")
 for k in 3:
  d(7.75,1.55,4.6+k*.5,.1,.9,.38,"f4f6f8")
  d(7.86,2.02,4.6+k*.5,.08,.06,.06,"8d939e")
 # Right wall: exit door, extinguisher, eyewash, safety posters, a clock stuck on 2:14.
 d(7.83,1.1,2.4,.06,2.2,1.1,"5a6070")
 d(7.78,1.05,2.05,.08,.06,.16,"c9ced6")
 g(7.78,2.45,2.4,.04,.22,.6,"39e07a")
 d(7.7,.75,-.4,.2,.5,.2,"d8323a","cyl")
 d(7.7,1.05,-.4,.12,.1,.12,"15171d","cyl")
 d(7.75,1.7,-1.4,.1,.4,.5,"39a85a")
 g(7.79,3.1,-.9,.02,.36,.36,"f4f6f8")
 for k in 2:d(7.72,1.35,3.8+k*.12,.2,.03,.2,"d84b4b")
 # Desks with monitors, keyboards, mugs, cans, a pizza box and swivel chairs.
 for dx in [-5.2,5.2]:
  for k in 2:
   g(dx-.4+k*.8,1.15,.88,.7,.42,.01,"0e2a4a")
   for bar in 5:g(dx-.62+k*.8+bar*.11,.97+r.randf()*.18,.875,.05,r.randf_range(.05,.3),.005,["4fe0ff","63ff9b","ffd24a"][k+bar%2])
   d(dx-.4+k*.8,.86,1.25,.5,.03,.16,"20232c")
  d(dx+.95,.84,1.5,.09,.11,.09,"e8e2d0","cyl")
  for k in 3:d(dx-1.0+k*.12,.84,1.6,.06,.12,.06,["63ff9b","d84b4b","3a7bd5"][k],"cyl")
  d(dx+.3,.82,1.62,.7,.05,.6,"c9a46a")
  for k in 4:d(dx-.9+r.randf()*1.8,.8,1.3+r.randf()*.4,.24,.005,.3,"f4f6f8","box",r.randf()*PI)
  d(dx,.45,2.25,.5,.07,.5,"20232c")
  d(dx,.75,2.5,.5,.55,.06,"20232c")
  d(dx,.22,2.25,.06,.44,.06,"6c7486","cyl")
  d(dx,.04,2.25,.5,.04,.5,"15171d","cyl")
 d(-3.6,.35,3.8,.4,.7,.4,"4a5060","cyl")
 for k in 3:d(-3.6+r.randf_range(-.1,.1),.74,3.8+r.randf_range(-.1,.1),.13,.13,.13,"f4f6f8","sphere")
 sign3d(Vector3(-7.74,2.55,-1.2),"E = mc²   (don't)\nCORE OUTPUT ↑↑↑ ???\nTODO: buy fridge","2a3a7a",.004)
 sign3d(Vector3(7.72,3.1,-.9),"2:14","15171d",.006)
 sign3d(Vector3(7.7,2.75,3.85),"GOGGLES ON.\nNO EXCEPTIONS.","d84b4b",.004)
 sign3d(Vector3(7.74,2.7,2.4),"EXIT","f4f6f8",.004)
 for l in set_root.get_children():
  if l is Label3D and absf(l.position.x)>7:l.rotation.y=-sign(l.position.x)*PI/2
 # Lights: dim cool overheads plus the centerpiece glow.
 for lx in [-4.5,4.5]:
  var lamp=OmniLight3D.new()
  set_root.add_child(lamp)
  lamp.position=Vector3(lx,3.6,1)
  lamp.light_color=Color("cfe4ff")
  lamp.light_energy=.7
  lamp.omni_range=7
 var warm=OmniLight3D.new()
 set_root.add_child(warm)
 warm.position=Vector3(-4,3.4,2.5)
 warm.light_color=Color("ffd9a0")
 warm.light_energy=1.0
 warm.omni_range=8
 core_light=OmniLight3D.new()
 set_root.add_child(core_light)
 core_light.position=Vector3(0,2,-3)
 core_light.light_color=Color("5fd8ff")
 core_light.light_energy=2.2
 core_light.omni_range=10
 if origin==0:
  var core=MeshInstance3D.new()
  set_root.add_child(core)
  core.mesh=CylinderMesh.new()
  core.mesh.top_radius=.55
  core.mesh.bottom_radius=.55
  core.mesh.height=2.6
  core.position=Vector3(0,1.7,-3.6)
  core.material_override=StandardMaterial3D.new()
  core.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  core.material_override.albedo_color=Color("7fe9ff")
  for y in [.2,3.2]:
   d(0,y,-3.6,1.9,.4,1.9,"4a5060","cyl")
   d(0,y+(.24 if y<1 else -.24),-3.6,2.1,.08,2.1,"8d939e","cyl")
  for y in [1.05,1.9,2.6]:d(0,y,-3.6,1.45,.1,1.45,"6c7486","cyl")
  for j in 6:
   var a=j*TAU/6
   d(cos(a)*.86,1.7,-3.6+sin(a)*.86,.1,2.7,.1,"20232c","cyl")
  for j in 4:d(-.6+j*.4,3.85,-3.6,.12,1.1,.12,"15171d","cyl")
  for j in 12:
   var a=j*TAU/12
   d(cos(a)*1.9,.012,-3.6+sin(a)*1.9,.5,.02,.18,"f2c230" if j%2 else "15171d","box",-a)
  # Control console: angled board, gauges, the big red button.
  d(-1.9,.5,-1.5,1.6,1,.7,"4a5060")
  d(-1.9,1.06,-1.62,1.6,.12,.75,"2c3242","box")
  for k in 8:g(-2.55+k*.18,1.13,-1.62+(k%2)*.18,.1,.02,.1,["63ff9b","ffd24a","ff5a6a","4fe0ff"][k%4])
  d(-1.25,1.15,-1.45,.18,.08,.18,"d8323a","cyl")
  g(-1.9,1.55,-1.92,1.1,.5,.02,"0e2a4a")
  sign3d(Vector3(-1.9,1.58,-1.9),"CONTAINMENT  98%\nOUTPUT  ███████▌","4fe0ff",.0035)
  sign3d(Vector3(0,3.75,-6.3),"EXPERIMENTAL ENERGY  •  DO NOT TOUCH","ff6a6a",.005)
  d(6.6,1,-2.4,1.1,2,.9,"c23b3b")
  g(6.6,1.2,-1.94,.8,1.3,.02,"ffe6a8")
  for k in 12:d(6.4+(k%3)*.2,.75+(k/3)*.3,-1.92,.14,.18,.02,["d84b4b","f2c230","3a7bd5","58aa54"][k%4])
  sign3d(Vector3(6.6,2.15,-1.92),"SNAX","ffffff",.005)
 else:
  # Suit rig with robot arms, tool wall, bench of spare plates, a helmet prototype and the earlier versions' crate.
  d(1.5,.04,-3.6,2.4,.08,2.4,"2c3140","cyl")
  for j in 16:
   var a=j*TAU/16
   g(1.5+cos(a)*1.15,.09,-3.6+sin(a)*1.15,.18,.01,.08,"4fe0ff","box",-a)
  for sx in [-1,1]:
   d(1.5+sx*1.1,1.6,-4.4,.16,3.2,.16,"6a7080")
   d(1.5+sx*.78,2.5,-4.1,.6,.1,.1,"8d939e")
   d(1.5+sx*.5,2.25,-3.85,.1,.5,.1,"8d939e")
   d(1.5+sx*.5,1.98,-3.85,.14,.1,.14,"f2c230","cyl")
  d(1.5,3.2,-4.4,2.4,.16,.16,"6a7080")
  d(-2.2,.85,-2.6,3,.1,1.2,"6a4a32")
  for sx in [-1,1]:d(-2.2+sx*1.35,.42,-2.6,.1,.84,1.1,"3a2a20")
  for k in 4:d(-3.2+k*.55,.95,-2.75,.4,.06,.3,["15171d","2c3242","15171d","3a7bd5"][k],"box",r.randf()*.6)
  d(-1.0,1.07,-2.45,.34,.34,.34,"15171d","sphere")
  g(-1.0,1.08,-2.29,.2,.04,.02,"4fe0ff")
  d(-3.4,1.15,-2.3,.5,.5,.5,"c9ced6")
  g(-3.4,1.1,-2.04,.3,.2,.01,"ff9a3c")
  d(-2.2,2.3,-6.4,3.4,1.8,.05,"8a6a45")
  for k in 14:d(-3.6+(k%7)*.46,1.75+(k/7)*.7,-6.36,.06,r.randf_range(.25,.5),.03,["c9ced6","d8323a","15171d","f2c230"][k%4])
  g(4.2,2.0,-6.38,2.2,1.3,.02,"0c2444")
  for k in 6:g(3.4+k*.3,1.6+r.randf()*.5,-6.37,.18,r.randf_range(.1,.5),.005,"4fe0ff")
  sign3d(Vector3(4.2,2.75,-6.34),"SUIT DIAGNOSTICS  •  V9","4fe0ff",.004)
  d(-5.8,.3,-5.2,1.4,.6,1,"2b2f3a")
  for k in 3:d(-6.2+k*.4,.7,-5.2,.3,.2,.4,["15171d","4a5060","2c3242"][k],"box",k*.4)
  sign3d(Vector3(-5.8,.75,-4.68),"V1-V8\nDO NOT ASK","f2c230",.004)
  sign3d(Vector3(1.5,3.6,-6.3),"PROJECT: VERSION NINE","63efff",.005)
  suit=AVATAR.new()
  set_root.add_child(suit)
  suit.equip(AVATAR.ARMORED)
  suit.position=Vector3(1.5,.95,-3.6)
  suit.sample_parts("Unseal",1.0)
 kit.batch(set_root)
 var before=set_root.get_child_count()
 glows.batch(set_root)
 for i in range(before,set_root.get_child_count()):
  set_root.get_child(i).multimesh.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 kit.free()
 glows.free()

func blink(tt):
 for l in leds:l[0].material_override.albedo_color=Color(l[2]) if fmod(tt*1.7+l[1],3.0)>.6 else Color("1b2a22")

func apartment():
 var inside=game.city.inside
 inside.open("apartment",hero)
 game.city.street(false)
 var jordan=inside.person(7,"Jordan",Vector3(1.5,0,4.3),"sit",Vector3(-.4,0,3),0)
 jordan.position.y=0
 stand(inside.ORIGIN+Vector3(-.5,.05,2.6),inside.ORIGIN+Vector3(1.5,0,4.3))

func script_for(which):
 var A=game.city.inside.ORIGIN
 var floating=which==0
 var shots=[{"len":6.5,"cam":[Vector3(-34,46,52),Vector3(0,6,-14),Vector3(-12,33,30),Vector3(0,8,-26)],
  "cap":[[.4,"WESTBROOK. EIGHT MILLION PEOPLE."],[3.2,"ONE OF THEM HAS A VERY WEIRD SECRET."]],
  "enter":street_enter,"tick":street_tick}]
 if floating:shots+=[
  {"len":7.0,"cam":[Vector3(6,2.4,5)+LAB,Vector3(1,1.2,-1)+LAB,Vector3(3.6,1.7,3.2)+LAB,Vector3(.8,1.3,-1.6)+LAB],
   "cap":[[.3,"UNIVERSITY DISTRICT  •  PHYSICS WING  •  2:14 AM"]],
   "say":[[1.2,"YOU","In and out. Nobody needs to know I live on vending machine pretzels."],[4.6,"SPEAKER","Warning. Containment field unstable."]],
   "enter":lab_enter,"tick":core_tick},
  {"len":5.2,"cam":[Vector3(.6,1.6,3.8)+LAB,Vector3(1,1.3,-1.2)+LAB,Vector3(1,1.5,3)+LAB,Vector3(1,1.35,-1.4)+LAB],
   "say":[[.2,"YOU","...That sounds bad."]],
   "cap":[[2.4,"I WOKE UP THREE HOURS LATER. THE PRETZELS DID NOT MAKE IT."]],
   "tick":blast_tick},
  {"len":5.0,"cam":[Vector3(.6,1.3,-2.4)+LAB,Vector3(2.2,1.5,.4)+LAB,Vector3(1,1.7,-1.8)+LAB,Vector3(2.2,1.9,.4)+LAB],
   "cap":[[.4,"BUT I DID. AND NOW I CAN DO THIS."]],"tick":hover_tick}]
 else:shots+=[
  {"len":7.0,"cam":[Vector3(5,2.3,4.5)+LAB,Vector3(.4,1.2,-2.8)+LAB,Vector3(3.2,1.8,2.6)+LAB,Vector3(.4,1.3,-3)+LAB],
   "cap":[[.3,"UNIVERSITY DISTRICT  •  ENGINEERING LAB B  •  3:40 AM"]],
   "say":[[1.0,"YOU","Version nine. Versions one through eight were... learning experiences."],[4.6,"YOU","Nobody's here. Moment of truth."]],
   "enter":lab_enter,"tick":weld_tick},
  {"len":5.4,"cam":[Vector3(1.5,1.8,-1.4)+LAB,Vector3(1.5,1.65,-3.6)+LAB,Vector3(1.5,1.72,-2.1)+LAB,Vector3(1.5,1.7,-3.6)+LAB],
   "cap":[[1.4,"NANOTECH PLATING. THRUSTERS. A HELMET THAT ONLY PINCHES A LITTLE."]],
   "say":[[3.0,"YOU","Thruster test in three, two..."]],"tick":seal_tick},
  {"len":5.0,"cam":[Vector3(4.2,1.3,-.4)+LAB,Vector3(1.5,1.2,-3.6)+LAB,Vector3(3.4,1.5,-1)+LAB,Vector3(1.5,1.8,-3.6)+LAB],
   "cap":[[.4,"THE CEILING TILES DID NOT MAKE IT. THE SUIT DID."]],"enter":hide_hero,"tick":thrust_tick}]
 shots+=[
  {"len":10.0,"cam":[Vector3(3.6,1.7,.6)+A,Vector3(.6,1.1,3.7)+A,Vector3(2.9,1.6,1.2)+A,Vector3(.5,1.1,3.7)+A],
   "cap":[[.3,"THREE WEEKS LATER  •  WESTBROOK APARTMENTS 4B"]],
   "say":[[1.0,"JORDAN","You're floating again."],[3.2,"YOU","I'm standing. Aggressively."],[5.6,"JORDAN","You're four inches off the rug, man."],[8.0,"YOU","...Three."]] if floating else
    [[1.0,"JORDAN","Why is there a jet engine in the bathtub?"],[3.4,"YOU","Thruster. It's a thruster."],[5.6,"JORDAN","Why is there a thruster in the bathtub?"],[8.0,"YOU","...Cooling."]],
   "enter":apartment_enter,"tick":apartment_tick},
  {"len":6.4,"cam":[Vector3(.9,1.6,1.4)+A,Vector3(-.5,1.4,2.6)+A,Vector3(.6,1.55,1.8)+A,Vector3(-.5,1.35,2.6)+A],
   "say":[[1.8,"JORDAN","Go. If the landlord asks, that was a pigeon." if floating else "Go. I'll tell the landlord the scorch marks were a candle."],[4.4,"YOU","A huge pigeon." if floating else "A really ambitious candle."]],
   "enter":phone_enter,"tick":phone_tick},
  {"len":6.0,"cam":[Vector3(0,1.8,25),Vector3(0,2,-10),Vector3(0,3.4,15),Vector3(0,2.6,-12)],
   "enter":street_enter,"tick":title_tick}]
 return shots

func street_enter():
 outdoors()
 hero.visible=false

func street_tick(dt,_tt):game.block.tick(dt,false)

func hide_hero():hero.visible=false

func lab_enter():
 build_lab()
 game.city.street(false)
 hero.visible=true
 hero.change_outfit(true)
 if origin==0:stand(LAB+Vector3(2.2,.05,.4),LAB+Vector3(0,0,-3.6))
 else:stand(LAB+Vector3(-.3,.05,-2.3),LAB+Vector3(1.5,0,-3.6))

func core_tick(_dt,tt):
 core_light.light_energy=2.2+sin(tt*9)*.6*smoothstep(3,7,tt)
 blink(tt)

func blast_tick(dt,tt):
 blink(tt)
 if tt>=1.0 and tt-dt<1.0:boom(LAB+Vector3(1.1,1.8,-1.4))
 core_light.light_energy=6.0 if tt>1 and tt<1.4 else 2.6
 if tt>.9 and tt<2.2:
  for side in ["L","R"]:bolts.spark(LAB+Vector3(0,1.8,-3.1),hero.visual.hand(side),.03,floor(tt*26)+(3 if side=="L" else 0),.35)

func hover_tick(_dt,tt):
 blink(tt)
 var lift=.5*smoothstep(.8,3.2,tt)
 hero.position.y=.05+lift
 for side in ["L","R"]:
  var palm=hero.visual.hand(side)
  bolts.spark(palm,hero.visual.joint("UpperArm."+side),.016,floor(tt*24)+(0 if side=="L" else 5),.09)
  bolts.spark(palm,palm+Vector3(0,-.4-lift,0),.012,floor(tt*30)+9,.12)

func weld_tick(dt,tt):
 blink(tt)
 suit.idle(dt*.2)
 suit.sample_parts("Unseal",1.0)
 if fmod(tt,1.3)<.5:bolts.spark(hero.visual.hand("R"),LAB+Vector3(1.1,1.6,-3.4),.012,floor(tt*30),.08)

func seal_tick(dt,tt):
 blink(tt)
 suit.idle(dt*.2)
 suit.sample_parts("Unseal",1.0-smoothstep(.3,1.6,tt))
 if tt>=4.3 and tt-dt<4.3:boom(LAB+Vector3(2.8,2.3,-5.2))

func thrust_tick(dt,tt):
 blink(tt)
 suit.idle(dt*.2)
 suit.sample_parts("Unseal",0.0)
 suit.position.y=.95+.7*smoothstep(.3,2.4,tt)+.04*sin(tt*6)
 for side in ["L","R"]:
  var foot=suit.joint("Foot."+side)
  bolts.strip(foot,foot+Vector3(0,-.7-.1*sin(tt*40),0),.11,.006,FLAT.CYAN,FLAT.FADE)
  bolts.strip(foot,foot+Vector3(0,-.45,0),.05,0,FLAT.WHITE,FLAT.CYAN)

func apartment_enter():
 if set_root:
  set_root.queue_free()
  set_root=null
 hero.visible=true
 hero.change_outfit(true)
 apartment()

func apartment_tick(dt,tt):
 game.city.inside.tick(dt)
 if origin==0:hero.position.y=.15+.02*sin(tt*2)
 # Alternate restrained conversational gestures on the existing approved rigs.
 var hero_talking=(tt>=3.2 and tt<5.6) or tt>=8.0
 var gesture=.5+.5*sin(tt*4.0)
 if hero_talking:
  hero.visual.bend("UpperArm.R",-.24-.30*gesture)
  hero.visual.bend("ForeArm.R",-.65-.25*gesture)
 for n in game.city.inside.people:
  if n.id=="Jordan" and not hero_talking:
   n.visual.bend("UpperArm.L",-.28-.2*gesture)
   n.visual.bend("ForeArm.L",-.65)
 if shot==4 and tt>=5.6 and tt<8.0:
  var a=game.city.inside.ORIGIN
  cam.position=a+Vector3(3.3,1.65,3.1)
  cam.look_at(a+Vector3(1.5,1.1,4.3))

func phone_enter():phone.show()

func phone_tick(dt,tt):
 apartment_tick(dt,tt)
 phone.position.x=760+30*(1.0-smoothstep(0,.3,tt))

func title_tick(dt,tt):
 game.block.tick(dt,false)
 title_card.visible=tt>.8
 title_sub.visible=tt>1.4
 title_card.modulate.a=smoothstep(.8,1.6,tt)
 title_sub.modulate.a=smoothstep(1.4,2.2,tt)

# Layout authored at 1152x648; stretch to the real screen (iPad 4:3, wide phones).
func fit(size):
 var extra=size-Vector2(1152,648)
 bars[1].position.y=size.y-64
 for bar in bars:bar.size.x=size.x
 subtitle.position=Vector2((size.x-960)/2,508+extra.y)
 for l in [title_card,title_sub]:l.custom_minimum_size.x=size.x
 title_card.position.y=232+extra.y/2
 title_sub.position.y=330+extra.y/2
 phone.position.x=760+extra.x
 skip_hint.position=Vector2(900,600)+extra
 flash.size=size
 transition.size=size
