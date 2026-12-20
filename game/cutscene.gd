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
 title_sub.text="EPISODE 1   /   FIRST SHIFT"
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
 skip_hint=g.label(layer,Vector2(900,600),14,"a8bcdf")
 skip_hint.custom_minimum_size.x=230
 skip_hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 layer.add_child(flash)
 flash.size=Vector2(1152,648)
 flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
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

# Any press arms the skip; a second press within 2.5 s skips.
func press():
 if armed>0:stop()
 else:armed=2.5

func next_shot():
 shot+=1
 t=0.0
 flash_at=-9.0
 if shot>=shots.size():
  stop()
  return
 var s=shots[shot]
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
 armed=maxf(0,armed-dt)
 skip_hint.text="Press again to skip" if armed>0 else ""
 var s=shots[shot]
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
   var color=SPEAKERS.get(line[1],"ffffff")
   subtitle.text="[center][color=#%s]%s[/color]   %s[/center]"%[color,line[1],line[2]]
 flash.color=Color(1,1,1,clampf(1.0-(t-flash_at)/.6,0,1) if t>=flash_at else 0.0)
 if hero.visible:hero.visual.idle(dt)
 bolts.lines.clear_surfaces()
 bolts.active=false
 bolts.eye=cam.global_position
 if s.has("tick"):s.tick.call(dt,t)
 if bolts.active:bolts.lines.surface_end()
 if t>=s.len:next_shot()

func boom(at):
 flash_at=t
 shake=1.0
 game.comic.pop(at,"Launcher",5)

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
func build_lab():
 set_root=Node3D.new()
 add_child(set_root)
 set_root.position=LAB
 var b=game.block
 b.box(set_root,Vector3(0,-.05,0),Vector3(16,.1,14),"2a2e38")
 for i in range(-3,4):b.box(set_root,Vector3(i*2.2,.002,0),Vector3(.04,.01,14),"20232c")
 for z in [-6.6,7]:b.box(set_root,Vector3(0,2.1,z),Vector3(16,4.4,.3),"3b4253")
 for s in [-1,1]:b.box(set_root,Vector3(s*8,2.1,0),Vector3(.3,4.4,14),"343a4a")
 b.box(set_root,Vector3(0,4.3,0),Vector3(16,.2,14),"1b1e26")
 for i in range(-3,4):
  b.box(set_root,Vector3(i*2.2,2.6,-6.42),Vector3(1.9,2.2,.06),"2c3242")
  glow(Vector3(i*2.2,3.4,-6.38),Vector3(1.4,.06,.02),"6f8cff" if i%2 else "4fe0ff")
 for x in [-5.2,5.2]:
  b.box(set_root,Vector3(x,.75,1.2),Vector3(2.6,.08,1.2),"8a8f9c")
  for s in [-1,1]:b.box(set_root,Vector3(x+s*1.2,.37,1.2),Vector3(.08,.74,1.1),"5a5f6c")
  b.box(set_root,Vector3(x,1.15,.85),Vector3(.9,.6,.06),"15171d")
  glow(Vector3(x,1.15,.88),Vector3(.8,.5,.01),"3a7bd5")
  b.box(set_root,Vector3(x-.8,.84,1.4),Vector3(.3,.1,.22),"e8e2d0")
 var warm=OmniLight3D.new()
 set_root.add_child(warm)
 warm.position=Vector3(-4,3.4,2.5)
 warm.light_color=Color("ffd9a0")
 warm.light_energy=1.3
 warm.omni_range=9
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
  for y in [.2,3.2]:b.box(set_root,Vector3(0,y,-3.6),Vector3(1.8,.4,1.8),"4a5060")
  for p in [Vector2(-.8,-.8),Vector2(.8,-.8),Vector2(-.8,.8),Vector2(.8,.8)]:
   b.box(set_root,Vector3(p.x,1.7,-3.6+p.y),Vector3(.12,2.7,.12),"20232c")
  for j in 12:
   var a=j*TAU/12
   b.box(set_root,Vector3(cos(a)*1.9,.012,-3.6+sin(a)*1.9),Vector3(.5,.02,.18),"f2c230" if j%2 else "15171d")
  sign3d(Vector3(0,3.75,-6.3),"EXPERIMENTAL ENERGY  •  DO NOT TOUCH","ff6a6a",.005)
  b.box(set_root,Vector3(6.6,1,-2.4),Vector3(1.1,2,.9),"c23b3b")
  glow(Vector3(6.6,1.2,-1.94),Vector3(.8,1.3,.02),"ffe6a8")
  sign3d(Vector3(6.6,2.15,-1.92),"SNAX","ffffff",.005)
 else:
  # Suit rig, bench, tools and the eight earlier prototypes' remains.
  b.box(set_root,Vector3(1.5,.04,-3.6),Vector3(2.2,.08,2.2),"2c3140")
  for s in [-1,1]:b.box(set_root,Vector3(1.5+s*1,1.5,-4.2),Vector3(.12,3,.12),"6a7080")
  b.box(set_root,Vector3(1.5,3,-4.2),Vector3(2.1,.12,.12),"6a7080")
  b.box(set_root,Vector3(-2.2,.85,-2.6),Vector3(3,.1,1.2),"6a4a32")
  for s in [-1,1]:b.box(set_root,Vector3(-2.2+s*1.35,.42,-2.6),Vector3(.1,.84,1.1),"3a2a20")
  for i in 6:b.box(set_root,Vector3(-3.3+i*.42,.95,-2.8),Vector3(.12,.1+i%3*.06,.3),["8a8f9c","f2c230","3a7bd5"][i%3])
  b.box(set_root,Vector3(-5.8,.3,-5.2),Vector3(1.4,.6,1),"2b2f3a")
  sign3d(Vector3(-5.8,.75,-4.68),"V1-V8\nDO NOT ASK","f2c230",.004)
  sign3d(Vector3(1.5,3.6,-6.3),"PROJECT: VERSION NINE","63efff",.005)
  suit=AVATAR.new()
  set_root.add_child(suit)
  suit.equip(AVATAR.ARMORED)
  suit.position=Vector3(1.5,.95,-3.6)
  suit.sample_parts("Unseal",1.0)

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

func core_tick(_dt,tt):core_light.light_energy=2.2+sin(tt*9)*.6*smoothstep(3,7,tt)

func blast_tick(dt,tt):
 if tt>=1.0 and tt-dt<1.0:boom(LAB+Vector3(1.1,1.8,-1.4))
 core_light.light_energy=6.0 if tt>1 and tt<1.4 else 2.6
 if tt>.9 and tt<2.2:
  for side in ["L","R"]:bolts.spark(LAB+Vector3(0,1.8,-3.1),hero.visual.hand(side),.03,floor(tt*26)+(3 if side=="L" else 0),.35)

func hover_tick(_dt,tt):
 var lift=.5*smoothstep(.8,3.2,tt)
 hero.position.y=.05+lift
 for side in ["L","R"]:
  var palm=hero.visual.hand(side)
  bolts.spark(palm,hero.visual.joint("UpperArm."+side),.016,floor(tt*24)+(0 if side=="L" else 5),.09)
  bolts.spark(palm,palm+Vector3(0,-.4-lift,0),.012,floor(tt*30)+9,.12)

func weld_tick(dt,tt):
 suit.idle(dt*.2)
 suit.sample_parts("Unseal",1.0)
 if fmod(tt,1.3)<.5:bolts.spark(hero.visual.hand("R"),LAB+Vector3(1.1,1.6,-3.4),.012,floor(tt*30),.08)

func seal_tick(dt,tt):
 suit.idle(dt*.2)
 suit.sample_parts("Unseal",1.0-smoothstep(.3,1.6,tt))
 if tt>=4.3 and tt-dt<4.3:boom(LAB+Vector3(2.8,2.3,-5.2))

func thrust_tick(dt,tt):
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
