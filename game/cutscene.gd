extends Node3D
## Story cutscenes, staged in the real world and laid out as comic pages (comic_page.gd).
## A shot: len, cam [from, look from, to, look to], fov, cap [[at, text]], say [[at, who, text]], key [pos, colour, energy],
## hour (time of day), panels [[polygon, cam from, look, cam to, look, fov], ...], cut (no wipe), enter, tick(dt, t).
signal finished
const LAB=Vector3(0,0,-400)
const FLAT=preload("res://power_fx.gd")
const AVATAR=preload("res://avatar.gd")
var game
var hero
var cam=Camera3D.new()
var layer=CanvasLayer.new()
var caption_box=PanelContainer.new()
var caption=Label.new()
var page=preload("res://comic_page.gd").new()
var key=OmniLight3D.new()
var stage=Node3D.new() # props and guest actors of the current shot
var cast={}
var act="origin"
var poses={}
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
var asking=false # the last panel holds while you pick an answer

func setup(g):
 game=g
 hero=g.hero
 add_child(cam)
 cam.fov=55
 add_child(bolts)
 g.add_child(layer)
 layer.layer=5
 layer.hide()
 add_child(key)
 add_child(stage)
 key.omni_range=7
 key.hide()
 layer.add_child(page)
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
 g.label(phone,Vector2(18,12),13,"ff5a6a").text="ALARM   •   8:52 AM"
 var body=g.label(phone,Vector2(18,38),17)
 body.text="PHYS LAB   9:00 AM\nYou have snoozed this 6 times."
 body.custom_minimum_size.x=264
 body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 skip_hint=g.label(layer,Vector2(792,604),15,"ffffff")
 skip_hint.custom_minimum_size.x=330
 skip_hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 layer.add_child(flash)
 flash.size=Vector2(1152,648)
 flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_process(false)

func play(which,scene="origin"):
 act=scene
 origin=which
 hero.origin=which
 hero.reset()
 game.city.events.clear()
 shots=morning() if scene=="morning" else script_for(which)
 shot=-1
 t=0.0
 armed=0.0
 playing=true
 layer.show()
 cam.make_current()
 next_shot()
 set_process(true)

# One stray tap does nothing but show how it works. Tap again for the next panel, hold to skip the scene.
const HOLD=.75
var held=false
var holding=0.0
func press():
 held=true
 holding=0.0
 if armed>0:next_shot()
 armed=2.5

func skip():
 held=false
 holding=0.0
 if shots[-1].has("ask"): # a question can't be skipped, only the way to it
  shot=shots.size()-2
  next_shot()
  t=shots[-1].len
 else:stop()

# "ask": {who, text, options, pick}: the speaker's balloon and your answers, on the panel itself.
func ask():
 var q=shots[shot].ask
 t=maxf(t,shots[shot].len) # tapped ahead: her earlier lines must not talk over the question
 page.speak(q.text)
 var v=voice_of(q.who)
 if v:v.say(clampf(q.text.length()*.05,.58,2.65))
 asking=true
 caption_box.hide()
 game.skin="talk"
 game.dialog(q.who,[q.who+": "+q.text],q.options,func(k,_a):
  asking=false
  q.pick.call(k)
  stop())

func next_shot():
 if shot>=0 and shots[shot].has("ask"):
  ask()
  return
 shot+=1
 t=0.0
 flash_at=-9.0
 if shot>=shots.size():
  stop()
  return
 var s=shots[shot]
 shake=0.0
 caption_box.hide()
 page.words=""
 page.tail=null
 page.close_panels()
 poses.clear()
 cast.clear()
 for n in stage.get_children():n.queue_free()
 hero.visual.position=Vector3.UP*.9
 hero.visual.rotation=Vector3(0,hero.visual.rotation.y,0)
 cam.fov=s.get("fov",55)
 key.visible=s.has("key")
 if key.visible:light(s.key[0],s.key[1],s.key[2])
 title_card.hide()
 title_sub.hide()
 phone.hide()
 if s.has("enter"):s.enter.call()
 if s.has("hour"):game.block.daylight(s.hour*60.0)
 if game.city.inside.place!="":game.city.inside.light()
 cam.make_current()
 if s.has("panels"):
  var shapes=[]
  for p in s.panels:shapes.append(p[0])
  page.open_panels(shapes)

# ---------- scenes inside missions ----------
# A filmed shot: {"at": anchor, "len", "cam": [eye, look, eye2, look2] (relative), "cast": [[NAME, where, facing, clip or pose, walk_to]], "say", "cap", "panels", "hour"}
# "home" films in the apartment, "here" keeps whatever set the mission has built.
var then=Callable()
var before={}
func roll(list,done):
 act="roll"
 then=done
 origin=hero.origin
 before={"p":hero.position,"turn":hero.visual.rotation.y,"civ":hero.civilian,"bounds":hero.bounds}
 shots=list.map(film)
 shot=-1
 t=0.0
 armed=0.0
 playing=true
 game.page="cutscene"
 game.panel.hide()
 game.hud_layer.hide()
 game.touch_ui.hide()
 layer.show()
 cam.make_current()
 next_shot()
 set_process(true)

func film(s):
 if not (s.has("at") or s.has("home")):return s
 var o=s.duplicate()
 var A=s.get("at",Vector3.ZERO)
 if A is Vector2:A=roof(A.x,A.y)
 if s.has("home"):A=game.city.inside.ORIGIN+Vector3(0,.05,0)
 if s.has("cam"):
  var c=s.cam
  o.cam=[A+c[0],A+c[1],A+(c[2] if c.size()>2 else c[0].lerp(c[1],.1)),A+(c[3] if c.size()>3 else c[1])]
 if s.has("key"):o.key=[A+s.key[0],s.key[1],s.key[2]]
 if s.has("panels"):o.panels=s.panels.map(func(p):return [p[0],A+p[1],A+p[2],A+p[1].lerp(p[2],.08),A+p[2],p[3]])
 o.enter=place_cast.bind(s,A)
 o.tick=func(dt,tt):act_cast(s,A,dt,tt)
 return o

func place_cast(s,A):
 if s.has("home"):apartment(s.home)
 elif not s.has("here"):outdoors()
 hero.visible=false
 for c in s.get("cast",[]):
  if c[0]!="YOU":
   extra(c[0],A+c[1],A+c[2],c[3])
   continue
  hero.visible=true
  hero.change_outfit(s.get("civ",s.get("home",false) is bool and s.has("home")))
  stand(A+c[1],A+c[2])
 if s.has("enter"):s.enter.call(self,A)

const LOOKS={"KID":"PedKid","REPORTER":"PedCommuter","WALT":"PedElder","COPYCAT":"RobberTrack","THUG":"RobberBomber","WORKER":"RobberOlive"}
func extra(who,p,toward,clip):
 for n in game.city.inside.people: # they already work here
  if n.id.to_upper()==who:
   n.position=n.get_parent().to_local(p)
   n.rotation.y=atan2(p.x-toward.x,p.z-toward.z)
   n.state="wait"
   n.focus=n.get_parent().to_local(toward)
   cast[who]=n.visual
   if n.visual.player and n.visual.player.has_animation(clip):n.visual.player.play(clip)
   return
 var file=who.capitalize().replace(" ","")
 if ResourceLoader.exists("res://assets/supporting/%s.glb"%file):
  var v=guest(file,p,toward,clip)
  cast.erase(file)
  cast[who]=v
  return
 var n=preload("res://npc.gd").new()
 stage.add_child(n)
 if who=="JORDAN":n.setup(7,"Jordan",0)
 else:n.setup(posmod(who.hash(),900),who,-1,"res://assets/street_npcs/%s.glb"%LOOKS[who] if LOOKS.has(who) else n.crowd_asset(posmod(who.hash(),40)))
 if who=="COPYCAT":preload("res://copycat.gd").dress(n.visual,game)
 n.position=p
 n.rotation.y=atan2(p.x-toward.x,p.z-toward.z)
 cast[who]=n.visual
 if n.visual.player and n.visual.player.has_animation(clip):n.visual.player.play(clip)

func act_cast(s,A,dt,tt):
 if s.has("here") and game.campaign.hall:game.campaign.hall.tick(dt)
 elif not s.has("home"):game.block.tick(dt,false)
 for c in s.get("cast",[]):
  var v=voice_of(c[0])
  if v==null:continue
  if POSES.has(c[3]):pose(v,c[3],dt)
  if c.size()>4:
   var body_node=hero if c[0]=="YOU" else (v if v.get_parent()==stage else v.get_parent())
   var lift=Vector3.UP*(.9 if body_node==v else 0.0)
   body_node.position=(A+c[1]).lerp(A+c[4],clampf(tt/s.len,0,1))+lift
   if c[0]=="YOU" and c[3]=="walk":run_cycle(v,tt*1.5,.25)
 if s.has("tick"):s.tick.call(self,dt,tt)

func stop():
 playing=false
 asking=false
 held=false
 page.hold=0.0
 page.keep_above=0.0
 set_process(false)
 layer.hide()
 page.close_panels()
 page.words=""
 page.wipe=0
 key.hide()
 for n in stage.get_children():n.queue_free()
 cast.clear()
 poses.clear()
 hero.visual.position=Vector3.UP*.9
 hero.visual.rotation=Vector3(0,hero.visual.rotation.y,0)
 game.block.daylight(game.city.data.clock)
 bolts.lines.clear_surfaces()
 if then.is_valid():
  var next=then
  then=Callable()
  if game.city.inside.place!="":outdoors()
  hero.change_outfit(before.civ)
  hero.visible=true
  hero.position=before.p
  hero.visual.rotation=Vector3(0,before.turn,0)
  hero.bounds=before.bounds
  hero.velocity=Vector3.ZERO
  hero.reset_physics_interpolation()
  hero.camera.make_current()
  game.menu("")
  next.call()
  return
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
 holding=holding+dt if held else 0.0
 if holding>=HOLD:
  skip()
  if not playing or asking:return
 page.hold=holding/HOLD
 skip_hint.text="Hold to skip  ▶▶" if holding>.15 else "Tap again: next  ▶     Hold: skip  ▶▶"
 var s=shots[shot]
 page.wipe=0.0
 if t<.2 and shot>0 and not s.has("cut"):page.wipe=1.0+t/.2
 elif t>s.len-.16 and not s.has("ask") and not (shot+1<shots.size() and shots[shot+1].has("cut")):page.wipe=clampf((t-s.len+.16)/.15,.01,1)
 var k=smoothstep(0,s.len,t)
 if s.has("cam"):
  aim(cam,s.cam,k)
  if shake>0:
   shake=maxf(0,shake-dt*1.6)
   cam.position+=Vector3(randf()-.5,randf()-.5,0)*shake*.25
 for i in page.panels.size():
  var spec=s.panels[i]
  var p=page.panels[i]
  aim(p.cam,spec.slice(1,5),k)
  p.cam.fov=spec[5]
  if t<.12+i*.45:p.age=-.001
 for line in s.get("cap",[]):
  if t>=line[0] and not asking:
   caption.text=line[1]
   caption_box.show()
 var speaker=""
 for line in s.get("say",[]):
  if t>=line[0]:
   speaker=line[1]
   if t-dt<line[0]:
    page.speak(line[2],speaker=="SPEAKER" or line[2].ends_with("!"))
    game.sfx.speak("PATCH" if speaker=="SPEAKER" else speaker,line[2])
    var v=voice_of(speaker)
    if v:v.say(clampf(line[2].length()*.05,.58,2.65))
 if asking:speaker=s.ask.who
 skip_hint.visible=not asking and armed>0
 page.keep_above=game.talk.choice(0).position.y if asking else 0.0
 flash.color=Color(1,1,1,clampf(1.0-(t-flash_at)/.28,0,1) if t>=flash_at else 0.0)
 if hero.visible:
  hero.visual.idle(dt)
 bolts.lines.clear_surfaces()
 bolts.active=false
 bolts.eye=cam.global_position if page.panels.is_empty() else page.panels[0].cam.global_position
 for v in cast.values():v.idle(dt) # first, so a held pose wins over the idle
 if s.has("tick"):s.tick.call(dt,t)
 if bolts.active:bolts.lines.surface_end()
 var v=voice_of(speaker)
 page.keep_below=caption_box.get_rect().end.y if caption_box.visible else 0.0
 page.tail=null
 if v and page.panels.is_empty():
  var mouth=v.joint("Head")+Vector3.UP*.06
  if not cam.is_position_behind(mouth) and Rect2(Vector2.ZERO,page.size).has_point(cam.unproject_position(mouth)):page.tail=cam.unproject_position(mouth)
 if t>=s.len and not asking:next_shot()

func aim(c,path,k):
 c.global_position=path[0].lerp(path[2],k)
 var look=path[1].lerp(path[3],k)
 if c.global_position.distance_to(look)<.01:return
 var up=Vector3.UP if absf((look-c.global_position).normalized().y)<.98 else Vector3.FORWARD
 c.look_at(look,up)

func voice_of(who):
 if who=="YOU":return hero.visual
 if cast.has(who):return cast[who]
 if who=="JORDAN":
  for n in game.city.inside.people:
   if n.id=="Jordan":return n.visual
 return cast.get(who)

func light(p,color,energy):
 key.global_position=p
 key.light_color=Color(color)
 key.light_energy=energy

# A guest hero or villain standing on p, facing `toward`, looping a clip.
func guest(who,p,toward,clip="Idle"):
 var v=AVATAR.new()
 stage.add_child(v)
 v.equip_npc("res://assets/supporting/%s.glb"%who)
 v.position=p+Vector3.UP*.9
 v.rotation.y=atan2(p.x-toward.x,p.z-toward.z)
 v.player.play(clip)
 cast[who]=v
 return v

func prop(p,size,color,yaw=0.0):
 var n=game.block.box(stage,p,size,color)
 n.rotation.y=yaw
 return n

# Acting: named body poses on the locked rigs, always eased so a change of pose is a movement. [forward/back, side, twist]
# Negative = forward or up for every bone except the knees, which only bend back (positive). No side means both.
const POSES={
 "work":{"Spine":[-.2],"Spine1":[-.12],"Head":[-.22],"UpperArm.L":[-.75,.05],"ForeArm.L":[-.85],"UpperArm.R":[-.62,.05],"ForeArm.R":[-1.15]},
 "alarm":{"Spine":[.12],"Head":[.05,0,.25],"UpperArm.L":[-.95,.35],"ForeArm.L":[-1.0],"UpperArm.R":[-.55,.5],"ForeArm.R":[-1.35],"UpLeg.R":[.35],"Leg.R":[.25],"UpLeg.L":[-.22],"Leg.L":[.3]},
 "fling":{"Spine":[-.4],"Spine1":[-.3],"Head":[-.45],"UpperArm":[-1.45,.45],"ForeArm":[-.35],"UpLeg.L":[-1.15,.1],"UpLeg.R":[-.7,.15],"Leg.L":[.45],"Leg.R":[.8]},
 "lie":{"Head":[.05,.1,.5],"UpperArm.L":[-.15,1.1],"ForeArm.L":[-.5],"UpperArm.R":[.05,.6],"ForeArm.R":[-.2],"UpLeg.L":[-.45,.12],"Leg.L":[.85],"UpLeg.R":[0,.14],"Leg.R":[.08]},
 "sleep":{"Head":[.05,.15,.7],"UpperArm.L":[-2.6,.35],"ForeArm.L":[-1.2],"UpperArm.R":[-.3,.5],"ForeArm.R":[-1.3],"UpLeg.L":[-.3,.2],"Leg.L":[.7],"UpLeg.R":[0,.1]},
 "sit":{"Spine":[-.12],"Head":[-.05],"UpperArm":[.55,.2],"ForeArm":[-.12],"UpLeg.L":[-1.95,.1],"Leg.L":[1.35],"UpLeg.R":[-1.5,.12],"Leg.R":[.25]},
 "hands":{"Spine":[-.22],"Head":[-.4],"UpperArm":[-.72,-.05],"ForeArm":[-1.45],"UpLeg.L":[-1.95,.1],"Leg.L":[1.35],"UpLeg.R":[-1.5,.12],"Leg.R":[.25]},
 "flail":{"Spine":[.2],"Head":[-.35],"UpperArm.L":[-1.3,1.0],"ForeArm.L":[-.5],"UpperArm.R":[-.5,1.3],"ForeArm.R":[-.7],"UpLeg.L":[-1.0,.2],"Leg.L":[1.3],"UpLeg.R":[.2,.25],"Leg.R":[.9]},
 "ceiling":{"Spine":[.1],"Head":[.5],"UpperArm":[-.35,.95],"ForeArm":[-.75],"UpLeg":[.12,.18],"Leg":[.35]},
 "fists":{"Spine":[.06],"Spine1":[.06],"Head":[-.1],"UpperArm":[.1,.24],"ForeArm":[-.62],"UpLeg.L":[-.1,.12],"UpLeg.R":[.1,.12],"Leg":[.05]},
 "brace":{"Spine":[-.25],"Head":[.1],"UpperArm":[.35,.55],"ForeArm":[-.35],"UpLeg.L":[-.55,.1],"Leg.L":[.75],"UpLeg.R":[.1,.12],"Leg.R":[.6]},
 "leap":{"Spine":[-.1],"Head":[-.2],"UpperArm.L":[-2.75,.05],"ForeArm.L":[-.1],"UpperArm.R":[.7,.3],"ForeArm.R":[-.4],"UpLeg.L":[-1.15],"Leg.L":[1.5],"UpLeg.R":[.5],"Leg.R":[.55]},
 "kneel":{"Spine":[-.42],"Spine1":[-.18],"Head":[-.2],"UpperArm.L":[-.35,.1],"ForeArm.L":[-.75],"UpperArm.R":[-1.05,.02],"ForeArm.R":[-.3],"UpLeg.L":[-1.5,.12],"Leg.L":[1.5],"UpLeg.R":[.02,.1],"Leg.R":[1.7]},
 "slump":{"Spine":[-.12],"Head":[-.28],"UpperArm":[.05,.06],"ForeArm":[-.18]}
}
const BONES=["Spine","Spine1","Head","UpperArm.L","UpperArm.R","ForeArm.L","ForeArm.R","UpLeg.L","UpLeg.R","Leg.L","Leg.R"]
func pose(v,name_of,dt,rate=9.0):
 var goal=POSES[name_of]
 var now=poses.get_or_add(v,{})
 for bone in BONES:
  var side=1.0 if bone.ends_with(".L") else (-1.0 if bone.ends_with(".R") else 0.0)
  var a=goal.get(bone,goal.get(bone.get_slice(".",0),[]))
  var want=Vector3((a[0] if a.size()>0 else 0.0)*(-1.0 if bone in ["Spine","Spine1","Head"] else 1.0),(a[1] if a.size()>1 else 0.0)*(side if side!=0 else 1.0),a[2] if a.size()>2 else 0.0)
  now[bone]=now[bone].lerp(want,1-exp(-dt*rate)) if now.has(bone) else want
  v.bend(bone,now[bone].x,now[bone].y,now[bone].z)

func run_cycle(v,phase,run=1.0):
 v.bend("Spine",.3*run)
 v.bend("Head",-.2)
 for s in [-1,1]:
  var side=".L" if s==1 else ".R"
  var q=fposmod(phase+(.5 if s<0 else 0.0),1)
  var a=v.leg_cycle(q,run,.42,.05)
  v.bend("UpLeg"+side,a.x,-s*.1)
  v.bend("Leg"+side,a.y)
  v.bend("UpperArm"+side,.55*cos(TAU*q)*(.5+run)+.25*run,.06*s)
  v.bend("ForeArm"+side,-.4-.85*run)

# Lay the hero's body: hip height above the stand point, pitch (PI/2 = flat on the back, -PI/2 = face down), roll.
func body(hip,pitch=0.0,roll=0.0):
 hero.visual.position.y=hip
 hero.visual.rotation.x=pitch
 hero.visual.rotation.z=roll

func roof(x,z):
 var h=hero.ray(Vector3(x,150,z),Vector3(x,-1,z))
 return h.position if h else Vector3(x,20,z)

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
  hero.collision_mask=5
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

# Collision for walking around the lab set, without touching the authored meshes.
func lab_walls():
 for spec in [[Vector3(0,-.25,0),Vector3(16,.5,14)],[Vector3(-8,1.9,0),Vector3(.3,4,14)],[Vector3(8,1.9,0),Vector3(.3,4,14)],[Vector3(0,1.9,-6.6),Vector3(16,4,.3)],[Vector3(0,1.9,7),Vector3(16,4,.3)]]:
  var solid=StaticBody3D.new()
  set_root.add_child(solid)
  solid.position=spec[0]
  var shape=CollisionShape3D.new()
  shape.shape=BoxShape3D.new()
  shape.shape.size=spec[1]
  solid.add_child(shape)

func blink(tt):
 for l in leds:l[0].material_override.albedo_color=Color(l[2]) if fmod(tt*1.7+l[1],3.0)>.6 else Color("1b2a22")

func apartment(where=true):
 var id=where if where is String else "apartment"
 if set_root:
  set_root.queue_free()
  set_root=null
 var inside=game.city.inside
 if inside.place!=id:inside.open(id,hero)
 if id=="apartment":
  for n in inside.people:n.queue_free()
  inside.people.clear()
 game.city.street(false)
 hero.visible=true
 hero.change_outfit(true)

const THREE=[[Vector2(.018,.03),Vector2(.37,.03),Vector2(.3,.97),Vector2(.018,.97)],
 [Vector2(.385,.03),Vector2(.7,.03),Vector2(.63,.97),Vector2(.315,.97)],
 [Vector2(.715,.03),Vector2(.982,.03),Vector2(.982,.97),Vector2(.645,.97)]]
const TWO=[[Vector2(.018,.03),Vector2(.56,.03),Vector2(.46,.97),Vector2(.018,.97)],
 [Vector2(.575,.03),Vector2(.982,.03),Vector2(.982,.97),Vector2(.475,.97)]]

const UP_HERE=Vector3(0,23,8)
# The opening fight, frozen mid-leap while the caption backs the story up.
func held_tick(dt,tt):
 body(.9,-.5)
 pose(hero.visual,"leap",dt,10 if tt<.3 else 0)

# Prologue, before the player wakes up: the city's famous heroes, then the one nobody has heard of.
func morning():
 var A=game.city.inside.ORIGIN
 var R=roof(-19,22)
 var S=Vector3(-1.5,0,-6)
 return [
  {"len":3.6,"hour":18.4,"fov":46,"cam":[UP_HERE+Vector3(2.6,-.5,-4.2),UP_HERE+Vector3(0,1.1,0),UP_HERE+Vector3(2.2,-.2,-3.4),UP_HERE+Vector3(0,1.2,0)],
   "cap":[[.2,"OKAY. HOLD ON."],[1.5,"BACK UP. A FEW WEEKS EARLIER."]],"enter":func():stand(UP_HERE,UP_HERE+Vector3(1,0,-6)),"tick":held_tick},
  {"len":5.6,"hour":7.2,"cam":[Vector3(6,31,58),Vector3(-4,20,0),Vector3(1,27,44),Vector3(0,22,-20)],
   "cap":[[.4,"WESTBROOK. EIGHT MILLION PEOPLE."],[3.0,"ABOUT FORTY OF THEM CAN DO THAT."]],"enter":dawn_enter,"tick":dawn_tick},
  {"len":5.0,"hour":7.6,"cap":[[.5,"THEY GET THE STATUES. THE CEREAL BOXES. THE THEME SONGS."]],
   "panels":[
    [THREE[0],S+Vector3(.6,.5,4.3),S+Vector3(0,1.3,0),S+Vector3(.3,.6,3.7),S+Vector3(0,1.35,0),50],
    [THREE[1],R+Vector3(8.7,1.25,-.5),R+Vector3(5.9,1.35,-1.6),R+Vector3(8.2,1.2,-.8),R+Vector3(5.9,1.4,-1.6),42],
    [THREE[2],R+Vector3(9.4,.5,3.4),R+Vector3(6,1.4,2.2),R+Vector3(8.6,.9,3.0),R+Vector3(6,1.55,2.2),40]],
   "enter":famous_enter,"tick":famous_tick},
  {"len":4.6,"hour":7.6,"cam":[Vector3(0,1.2,30),Vector3(0,5,-10),Vector3(0,2.6,24),Vector3(0,7,-12)],"enter":title_enter,"tick":title_tick},
  {"len":5.2,"fov":44,"key":[A+Vector3(-5.6,2.0,-4.2),"ffd9a0",1.1],"cam":[A+Vector3(-5.0,1.9,-4.0),A+Vector3(-7,.75,-6.0),A+Vector3(-5.5,1.55,-4.9),A+Vector3(-7,.8,-6.1)],
   "cap":[[.4,"THIS ONE HAS A NINE O'CLOCK LAB."]],"say":[[3.0,"YOU","Five more minutes..."]],"enter":bed_enter,"tick":bed_tick},
  {"len":4.4,"cut":true,"fov":50,"key":[A+Vector3(-5.2,2.0,-3.6),"ffe2b8",1.2],"cam":[A+Vector3(-7.9,1.5,-2.6),A+Vector3(-5.4,1.1,-3.4),A+Vector3(-8.1,1.55,-2.4),A+Vector3(-5.2,1.1,-3.4)],
   "say":[[.2,"JORDAN","It is eight fifty-two!"],[2.0,"YOU","I'm up! I'm up!"]],"enter":late_enter,"tick":late_tick}]

func script_for(which):
 var A=game.city.inside.ORIGIN
 var R=roof(19,22)
 var out=accident() if which==0 else prototype()
 if which==0:out+=[
  {"len":7.2,"fov":58,"hour":15,"key":[A+Vector3(.2,1.3,1.6),"ffdcae",1.3],"cam":[A+Vector3(-1.9,.75,1.2),A+Vector3(1.2,1.9,3.6),A+Vector3(-1.5,.7,1.5),A+Vector3(1.2,1.95,3.6)],
   "cap":[[.2,"THREE WEEKS LATER"]],"say":[[.9,"JORDAN","How long have you been up there?"],[3.0,"YOU","Since lunch."],[5.0,"JORDAN","It's Thursday."]],"enter":ceiling_enter,"tick":ceiling_tick},
  {"len":3.6,"cut":true,"fov":36,"key":[A+Vector3(.4,1.6,2.4),"ffdcae",1.2],"cam":[A+Vector3(.35,1.25,2.2),A+Vector3(1.5,1.12,4.3),A+Vector3(.5,1.25,2.5),A+Vector3(1.5,1.15,4.3)],
   "say":[[.2,"JORDAN","You need a suit. And a hobby."],[2.0,"JORDAN","Actually, that's one thing."]],"enter":ceiling_enter,"tick":ceiling_tick}]
 else:out+=[
  {"len":7.2,"fov":50,"hour":15,"key":[A+Vector3(.2,1.7,2.0),"ffdcae",1.2],"cam":[A+Vector3(-1.6,1.45,1.0),A+Vector3(.6,1.05,4.0),A+Vector3(-1.2,1.4,1.4),A+Vector3(.7,1.1,4.0)],
   "cap":[[.2,"THREE WEEKS LATER"]],"say":[[.9,"JORDAN","Why is the toaster in pieces?"],[2.9,"YOU","I needed a heating coil."],[4.6,"JORDAN","And the microwave?"],[5.9,"YOU","Also a heating coil."]],"enter":parts_enter,"tick":parts_tick},
  {"len":3.6,"cut":true,"fov":36,"key":[A+Vector3(.4,1.6,2.4),"ffdcae",1.2],"cam":[A+Vector3(.35,1.25,2.2),A+Vector3(1.5,1.12,4.3),A+Vector3(.5,1.25,2.5),A+Vector3(1.5,1.15,4.3)],
   "say":[[.2,"JORDAN","Go save somebody with it, then."],[2.0,"JORDAN","And bring back a toaster."]],"enter":parts_enter,"tick":parts_tick}]
 var tint="6fe6ff" if which==0 else "8fd0ff"
 out+=[
  {"len":4.4,"hour":21.3,"fov":50,"key":[R+Vector3(1.6,1.6,-1.5),"9fb8ff",1.6],"cam":[R+Vector3(1.7,1.5,-.9),R+Vector3(-.3,1.5,-6),R+Vector3(1.25,1.45,-1.3),R+Vector3(-.3,1.5,-6)],
   "cap":[[.3,"THAT NIGHT"]],"say":[[1.5,"YOU","This is a terrible idea."]],"enter":roof_enter,"tick":roof_tick},
  {"len":3.0,"hour":21.3,"key":[R+Vector3(-.9,1.6,-4.9),tint,2.6],
   "panels":[
    [THREE[0],R+Vector3(.9,1.05,-4.4),R+Vector3(.32,.92,-3.55),R+Vector3(.75,1.0,-4.2),R+Vector3(.32,.95,-3.55),34],
    [THREE[1],R+Vector3(-.7,.35,-4.9),R+Vector3(0,.3,-3.5),R+Vector3(-.5,.3,-4.6),R+Vector3(0,.28,-3.5),40],
    [THREE[2],R+Vector3(-.35,1.62,-4.6),R+Vector3(0,1.62,-3.5),R+Vector3(-.2,1.64,-4.35),R+Vector3(0,1.64,-3.5),36]],
   "enter":suited,"tick":suited_tick},
  {"len":3.8,"cut":true,"hour":21.3,"fov":48,"key":[R+Vector3(-1.5,2.2,-5.2),tint,2.2],"cam":[R+Vector3(-1.1,.25,-6.2),R+Vector3(0,1.15,-3.5),R+Vector3(-.7,.3,-5.7),R+Vector3(0,1.3,-3.5)],
   "say":[[1.4,"YOU","Okay. That looks kind of good." if which==0 else "Okay. Nobody scratch it."]],"enter":suited,"tick":suited_tick},
  {"len":3.4,"cut":true,"hour":21.3,"fov":62,"key":[R+Vector3(-3,3,-4),tint,1.6],"cam":[R+Vector3(.6,1.2,3.4),R+Vector3(-1.5,1.3,-2),R+Vector3(-1.6,2.8,2.4),R+Vector3(-12,1.0,-9)],
   "cap":[[1.7,"JUST ANOTHER HERO."]],"enter":suited,"tick":leap_tick}]
 return out

# Powered origin: the core goes, he gets hit, wakes up hours later and cannot stay on the floor.
func accident():
 return [
  {"len":4.8,"hour":2,"fov":40,"key":[LAB+Vector3(-1.2,1.5,-1.9),"7fe9ff",2.0],"cam":[LAB+Vector3(-.35,1.55,-1.75),LAB+Vector3(-1.95,1.42,-.75),LAB+Vector3(-.6,1.55,-1.6),LAB+Vector3(-1.95,1.45,-.75)],
   "cap":[[.3,"UNIVERSITY PHYSICS WING. 2:14 AM."]],"say":[[1.4,"YOU","Last reading of the night. Then dinner."]],"enter":lab_enter,"tick":read_tick},
  {"len":4.6,"fov":52,"key":[LAB+Vector3(-.4,2.4,-1.9),"ff4a4a",2.4],"cam":[LAB+Vector3(-3.4,1.9,1.5),LAB+Vector3(-.6,1.6,-3.4),LAB+Vector3(-2.9,1.8,.9),LAB+Vector3(-.4,1.7,-3.4)],
   "say":[[.3,"SPEAKER","Containment at ninety percent. Sixty. Eleven."],[2.8,"YOU","Why would you skip numbers?"]],"enter":alarm_enter,"tick":alarm_tick},
  {"len":3.0,"cut":true,"fov":60,"key":[LAB+Vector3(0,1.9,-2.2),"8ff2ff",5.0],"cam":[LAB+Vector3(1.6,.45,1.4),LAB+Vector3(-1.4,1.3,-1.6),LAB+Vector3(1.2,.5,2.0),LAB+Vector3(-2.2,.9,1.6)],"enter":alarm_enter,"tick":blast_tick},
  {"len":5.0,"cut":true,"fov":46,"key":[LAB+Vector3(-1.2,2.2,3.2),"ff5a4a",1.4],"cam":[LAB+Vector3(-2.5,3.6,2.4),LAB+Vector3(-2.3,0,2.3),LAB+Vector3(-2.4,2.7,2.4),LAB+Vector3(-2.3,0,2.35)],
   "cap":[[.9,"THREE HOURS LATER."]],"say":[[3.2,"YOU","...Ow."]],"enter":out_cold,"tick":cold_tick},
  {"len":4.2,"fov":38,"key":[LAB+Vector3(-2.2,1.2,.7),"6fe6ff",2.4],"cam":[LAB+Vector3(-1.2,.75,.2),LAB+Vector3(-2.25,.72,2.1),LAB+Vector3(-1.45,.8,.45),LAB+Vector3(-2.25,.78,2.1)],
   "say":[[1.6,"YOU","Okay. That's new."]],"enter":out_cold,"tick":wake_tick},
  {"len":5.4,"fov":58,"key":[LAB+Vector3(-1.6,1.0,.6),"6fe6ff",2.6],"cam":[LAB+Vector3(-.3,.35,-.4),LAB+Vector3(-2.2,1.6,2.0),LAB+Vector3(-.5,.3,-.1),LAB+Vector3(-2.2,2.5,2.0)],
   "cap":[[.3,"SOME PEOPLE GET A MENTOR."],[3.5,"I GOT A CEILING."]],"say":[[1.2,"YOU","Nope. Nope nope nope!"]],"enter":out_cold,"tick":float_tick}]

# Armored origin: he builds it, seals it, and the thrusters fire early.
func prototype():
 return [
  {"len":5.0,"hour":3.6,"fov":40,"key":[LAB+Vector3(-1.0,1.35,-2.6),"ffb060",2.2],"cam":[LAB+Vector3(.1,1.5,-3.2),LAB+Vector3(-1.05,1.42,-1.75),LAB+Vector3(-.15,1.55,-3.0),LAB+Vector3(-1.05,1.45,-1.75)],
   "cap":[[.3,"ENGINEERING LAB B. 3:40 AM."]],"say":[[1.4,"YOU","Version nine. We don't talk about one through eight."]],"enter":bench_enter,"tick":weld_tick},
  {"len":3.8,"fov":46,"key":[LAB+Vector3(2.4,1.0,-1.9),"6fd8ff",2.8],"cam":[LAB+Vector3(2.7,.35,-1.0),LAB+Vector3(1.5,1.5,-3.6),LAB+Vector3(2.2,.5,-1.5),LAB+Vector3(1.5,1.9,-3.6)],
   "cap":[[.3,"ONE SCHOLARSHIP. TWO MAXED-OUT CREDIT CARDS."],[2.3,"ZERO ADULT SUPERVISION."]],"tick":seal_tick},
  {"len":3.0,"key":[LAB+Vector3(.4,1.7,-1.6),"8fd0ff",3.0],
   "panels":[
    [THREE[0],LAB+Vector3(2.3,1.15,-1.9),LAB+Vector3(1.85,1.0,-2.6),LAB+Vector3(2.15,1.1,-2.0),LAB+Vector3(1.85,1.02,-2.6),36],
    [THREE[1],LAB+Vector3(1.1,1.35,-1.3),LAB+Vector3(1.5,1.32,-2.6),LAB+Vector3(1.2,1.35,-1.5),LAB+Vector3(1.5,1.35,-2.6),34],
    [THREE[2],LAB+Vector3(1.0,1.7,-1.6),LAB+Vector3(1.5,1.7,-2.6),LAB+Vector3(1.15,1.7,-1.75),LAB+Vector3(1.5,1.72,-2.6),36]],
   "enter":wear_enter,"tick":wear_tick},
  {"len":4.2,"cut":true,"fov":60,"key":[LAB+Vector3(.4,1.2,-1.0),"8fd0ff",2.6],"cam":[LAB+Vector3(-.9,.5,.5),LAB+Vector3(1.5,1.5,-2.6),LAB+Vector3(-.6,.35,.2),LAB+Vector3(1.5,2.4,-2.6)],
   "say":[[.3,"YOU","Thruster test in three. Two..."]],"enter":wear_enter,"tick":launch_tick},
  {"len":4.6,"fov":48,"key":[LAB+Vector3(.2,2.2,.6),"9fc4ff",1.8],"cam":[LAB+Vector3(1.4,3.5,-.3),LAB+Vector3(1.4,0,-.4),LAB+Vector3(1.4,2.8,-.3),LAB+Vector3(1.4,0,-.4)],
   "cap":[[.3,"THE CEILING LOST."]],"say":[[2.0,"YOU","...It flies."]],"enter":crater_enter,"tick":crater_tick}]

func dawn_enter():
 outdoors()
 hero.visible=false
 guest("Daybreak",Vector3(9,34,64),Vector3(-6,30,0),"FlyFast")

func dawn_tick(dt,tt):
 game.block.tick(dt,false)
 # Rockets past the lens, banks between the towers and is gone.
 var k=pow(clampf((tt-1.4)/3.4,0,1),2.4)
 var v=cast.Daybreak
 v.visible=k>0 and k<1
 var p=Vector3(6.2,28.6,45).lerp(Vector3(-5,24,-70),k)+Vector3(-6*sin(PI*k),-5*sin(PI*k),0)
 v.rotation=Vector3(-.12,.1+.3*sin(PI*k),-.7*sin(TAU*k))
 v.position=p
 if tt>=1.45 and tt-dt<1.45:
  shake=.9
  game.sfx.play("boom",1.4,-6)

func famous_enter():
 outdoors()
 hero.visible=false
 var S=Vector3(-1.5,0,-6)
 guest("Heavyweight",S+Vector3(.75,0,0),S+Vector3(-3,0,0),"Idle")
 guest("Overkill",S+Vector3(-.95,0,0),S+Vector3(3,0,0),"Punch")
 var R=roof(-19,22)
 guest("Frostbite",R+Vector3(5.9,0,-1.6),R+Vector3(12,0,-1.2),"Idle")
 guest("GoldStandard",R+Vector3(5.9,0,2.2),R+Vector3(12,0,3.4),"Idle")

func famous_tick(dt,tt):
 game.block.tick(dt,false)
 var v=cast.Heavyweight
 var beat=fmod(tt,1.1)
 if beat-dt<0 and tt>.1:
  cast.Overkill.player.play("Punch",.08)
  v.player.play("Hit",.05)

func title_enter():
 outdoors()
 hero.visible=false

func bed_enter():
 apartment()
 var A=game.city.inside.ORIGIN
 stand(A+Vector3(-7,.05,-5.15),A+Vector3(-7,0,0))
 prop(A+Vector3(-7,.93,-4.5),Vector3(1.9,.2,2.0),"6f7fe0")
 prop(A+Vector3(-7,.95,-5.45),Vector3(1.95,.2,.22),"eef1ff")

func bed_tick(dt,tt):
 var stir=smoothstep(2.8,3.2,tt)
 body(.72+.012*sin(tt*2.2),PI/2)
 pose(hero.visual,"sleep",dt,5)
 hero.visual.bend("Head",.05,.15,.7-.9*stir)
 phone.visible=tt>1.0
 phone.position=Vector2(page.size.x-350+(6*sin(tt*70) if fmod(tt,1.1)<.55 else 0.0),page.size.y-220)

func late_enter():
 apartment()
 var A=game.city.inside.ORIGIN
 stand(A+Vector3(-6.5,.05,-3.9),A+Vector3(-3,0,-3.0))
 var j=game.city.inside.person(7,"Jordan",Vector3(-3.3,0,-2.7),"wait",Vector3(-7,0,-3.6),0)
 j.visual.idle(.01)

func late_tick(dt,tt):
 phone.hide()
 game.city.inside.tick(dt)
 var up=smoothstep(1.7,2.1,tt)
 body(lerpf(.72,.9,up),lerpf(.15,0,up))
 pose(hero.visual,"sit" if tt<1.7 else "alarm",dt,13)
 var j=voice_of("JORDAN")
 if j:pose(j,"alarm" if tt<1.9 else "slump",dt,8)

func title_tick(dt,tt):
 game.block.tick(dt,false)
 title_card.visible=tt>.5
 title_sub.visible=tt>1.3
 title_card.modulate.a=smoothstep(.5,.7,tt)
 title_sub.modulate.a=smoothstep(1.3,1.8,tt)
 title_card.pivot_offset=title_card.size/2
 title_card.scale=Vector2.ONE*(1.0+.5*pow(1.0-clampf((tt-.5)/.22,0,1),2))

func lab_enter():
 build_lab()
 game.city.street(false)
 hero.visible=true
 hero.change_outfit(true)
 stand(LAB+Vector3(-1.95,.05,-.7),LAB+Vector3(-1.9,0,-2))

func read_tick(dt,tt):
 blink(tt)
 pose(hero.visual,"work",dt)
 hero.visual.bend("ForeArm.R",-1.15+.12*sin(tt*11))
 hero.visual.bend("ForeArm.L",-.85+.1*sin(tt*9+1))
 key.light_energy=2.0+.7*sin(tt*13)*smoothstep(3.2,4.4,tt)

func alarm_enter():
 stand(LAB+Vector3(-1.95,.05,-.7),LAB+Vector3(0,0,-3.6))

func alarm_tick(dt,tt):
 blink(tt)
 core_light.light_energy=2.4+1.6*sin(tt*14)
 key.light_energy=2.2+1.8*sin(tt*6)
 pose(hero.visual,"slump" if tt<.8 else "alarm",dt,7)

const FLOOR=Vector3(-2.2,.05,2.4) # where he lands
# The arc hits his chest, holds him for a beat, then throws him across the lab in slow motion.
func blast_tick(dt,tt):
 blink(tt)
 var hold=smoothstep(.2,.7,tt)
 var k=clampf((tt-.95)/1.15,0,1)
 var from=LAB+Vector3(-1.95,.05,-.7)
 hero.position=from.lerp(LAB+FLOOR,1.0-pow(1.0-k,1.6))+Vector3.UP*(.12*hold*(1-k)+1.15*sin(PI*k))
 body(lerpf(.9,.2,smoothstep(.55,1,k)),lerpf(.15*hold,PI/2,smoothstep(0,.85,k)),.35*sin(PI*k))
 pose(hero.visual,"alarm" if tt<.25 else "fling",dt,16)
 if tt>=.95 and tt-dt<.95:
  boom(LAB)
  game.sfx.play("boom")
 if tt>.2 and tt<1.35:
  var chest=hero.visual.joint("Spine1")
  for i in 4:bolts.spark(LAB+Vector3(.1*i-.2,1.2+.35*i,-3.1),chest,.05-.008*i,floor(tt*28)+i*3,.42)
 core_light.light_energy=7.0 if tt<1.4 else 2.0

func out_cold():
 alarm_enter()
 hero.position=LAB+FLOOR
 for i in 7:prop(LAB+Vector3(-3.6+i*.45,.03,1.0+fmod(i*1.7,2.6)),Vector3(.24,.01,.32),"f4f6f8",i*1.1)
 hero.reset_physics_interpolation()

func cold_tick(dt,tt):
 blink(tt)
 body(.2,PI/2)
 pose(hero.visual,"lie",dt)
 key.light_energy=1.3+1.1*maxf(0,sin(tt*3.2))
 if tt>1.6:
  var a=hero.visual.hand("L")
  if fmod(tt,.9)<.35:bolts.spark(a,hero.visual.joint("UpperArm.L"),.014,floor(tt*24),.1)
  if fmod(tt+.4,1.1)<.3:bolts.spark(hero.visual.hand("R"),hero.visual.joint("Spine1"),.014,floor(tt*24)+4,.12)
 if tt>2.9:hero.visual.bend("Head",.3*smoothstep(2.9,3.4,tt),.1,.5-.5*smoothstep(2.9,3.4,tt))

func wake_tick(dt,tt):
 blink(tt)
 var up=smoothstep(0,.7,tt)
 body(lerpf(.2,.17,up),lerpf(PI/2,.2,up))
 pose(hero.visual,"sit" if tt<.9 else "hands",dt,7)
 if tt>1.0:
  for side in ["L","R"]:bolts.spark(hero.visual.hand(side),hero.visual.joint("ForeArm."+side),.016,floor(tt*26)+(0 if side=="L" else 7),.1)
  if fmod(tt,.6)<.4:bolts.spark(hero.visual.hand("L"),hero.visual.hand("R"),.014,floor(tt*30)+3,.12)

func float_tick(dt,tt):
 blink(tt)
 var k=smoothstep(.2,3.3,tt)
 body(lerpf(.17,3.55,k),lerpf(.2,-.35,smoothstep(.4,2,tt))+.25*sin(tt*3)*(1-k),.25*sin(tt*2.3))
 pose(hero.visual,"hands" if tt<.5 else "flail",dt,8)
 for side in ["L","R"]:
  hero.visual.bend("UpperArm."+side,-1.0+.7*sin(tt*9+(0 if side=="L" else 2)),1.1 if side=="L" else -1.1)
  hero.visual.bend("Leg."+side,1.0+.5*sin(tt*8+(0 if side=="L" else 3)))
  bolts.spark(hero.visual.hand(side),hero.visual.joint("Spine1"),.012,floor(tt*26)+(0 if side=="L" else 5),.15)
 var i=0
 for n in stage.get_children():
  i+=1
  n.position.y=.03+k*(1.0+.32*i)+.08*sin(tt*2+i)
  n.rotation+=Vector3(.6,.9,.4)*dt*k
 if tt>=3.3 and tt-dt<3.3:
  shake=1.1
  game.sfx.play("hit")

func couch():
 apartment()
 var j=game.city.inside.person(7,"Jordan",Vector3(1.5,0,4.3),"sit",Vector3(-.2,0,2.4),0)
 j.position.y=0

func ceiling_enter():
 couch()
 stand(game.city.inside.ORIGIN+Vector3(.9,.05,3.0),game.city.inside.ORIGIN+Vector3(4,0,4.4))

func ceiling_tick(dt,tt):
 game.city.inside.tick(dt)
 body(3.1+.03*sin(tt*1.8),-PI/2)
 pose(hero.visual,"ceiling",dt)
 var j=voice_of("JORDAN")
 if j:j.bend("Head",-.42,0,.12*sin(tt*1.4))

func parts_enter():
 couch()
 var A=game.city.inside.ORIGIN
 stand(A+Vector3(-.55,.05,3.5),A+Vector3(1.5,0,4.3))
 for i in 6:prop(A+Vector3(1.0+.2*i,.56,2.45+.12*(i%3)),Vector3(.14,.07+.03*(i%2),.1),["c9ced6","d84b4b","2f2f36"][i%3],i*.8)
 prop(A+Vector3(1.2,.62,2.75),Vector3(.36,.2,.22),"dfe5ec",.4)

func parts_tick(dt,tt):
 game.city.inside.tick(dt)
 pose(hero.visual,"slump",dt)
 hero.visual.bend("UpperArm.R",-.55-.2*hero.visual.voice,-.1)
 hero.visual.bend("ForeArm.R",-1.3+.3*sin(tt*5)*hero.visual.voice)
 var j=voice_of("JORDAN")
 if j:
  j.bend("UpperArm.L",-.4*j.voice,.2)
  j.bend("ForeArm.L",-.9*j.voice)

func bench_enter():
 lab_enter()
 stand(LAB+Vector3(-1.0,.05,-1.72),LAB+Vector3(-1.0,0,-2.6))

func weld_tick(dt,tt):
 blink(tt)
 suit.idle(dt*.2)
 suit.sample_parts("Unseal",1.0)
 pose(hero.visual,"work",dt)
 var on=fmod(tt,1.3)<.8
 key.light_energy=2.4+1.2*sin(tt*60) if on else .9
 if on:
  var at=LAB+Vector3(-1.0,1.22,-2.35)
  for i in 7:bolts.spark(at,at+Vector3(sin(i*2.4+tt*9)*.22,.2-.07*i,.16*cos(i*3.1)),.003,floor(tt*30)+i,.03)

func seal_tick(dt,tt):
 blink(tt)
 hero.visible=false
 suit.idle(dt*.2)
 suit.sample_parts("Unseal",1.0-smoothstep(.6,1.9,tt))
 if tt>=1.9 and tt-dt<1.9:game.sfx.play("hit",.6,-4)

func wear_enter():
 suit.hide()
 hero.visible=true
 hero.change_outfit(false)
 stand(LAB+Vector3(1.5,.05,-2.6),LAB+Vector3(.9,0,0))

func wear_tick(dt,tt):
 blink(tt)
 pose(hero.visual,"fists",dt)
 hero.visual.sample_parts("Unseal",1.0-smoothstep(1.2,1.8,tt))
 key.light_energy=2.4+.8*sin(tt*5)

func thrust(v,power):
 for side in ["L","R"]:
  var foot=v.joint("Foot."+side)
  bolts.strip(foot,foot+Vector3(0,-(.7+.1*sin(t*40))*power,0),.11,.006,FLAT.CYAN,FLAT.FADE)
  bolts.strip(foot,foot+Vector3(0,-.45*power,0),.05,0,FLAT.WHITE,FLAT.CYAN)

func launch_tick(dt,tt):
 blink(tt)
 var k=clampf((tt-2.1)/.42,0,1) # fires on "two"
 var fall=clampf((tt-2.7)/.6,0,1)
 body(lerpf(.9,3.3,k*k)-2.4*fall*fall,.5*fall,.9*fall)
 pose(hero.visual,"brace" if tt<2.1 else "flail",dt,12)
 if tt>1.7 and fall<=0:thrust(hero.visual,.5+k)
 if tt>=2.1 and tt-dt<2.1:game.sfx.play("boom",1.5,-4)
 if tt>=2.52 and tt-dt<2.52:
  boom(LAB)
  game.sfx.play("boom")

func crater_enter():
 wear_enter()
 hero.position=LAB+Vector3(1.4,.05,-.4)
 for i in 12:prop(LAB+Vector3(1.4+1.5*sin(i*2.1),.05+.03*(i%3),-.4+1.3*cos(i*1.7)),Vector3(.5,.05,.4),["e8ecf4","cfd6e4"][i%2],i*.9)
 for i in 5:prop(LAB+Vector3(.6+.45*i,3.6+.9*i,-1.0+.5*(i%3)),Vector3(.45,.05,.4),"e8ecf4",i)

func crater_tick(dt,tt):
 blink(tt)
 body(.26,PI/2)
 pose(hero.visual,"lie",dt)
 hero.visual.sample_parts("Unseal",smoothstep(1.2,1.8,tt))
 for n in stage.get_children().slice(12):
  n.position.y=maxf(.12,n.position.y-dt*4.2)
  if n.position.y>.13:n.rotation+=Vector3(3,1,2)*dt
 if tt>2.0:hero.visual.bend("UpperArm.R",-1.5*smoothstep(2.0,2.6,tt),-.2)

func roof_enter():
 outdoors()
 hero.visible=true
 hero.change_outfit(true)
 var R=roof(19,22)
 stand(R+Vector3(0,.02,-3.5),R+Vector3(-1.5,0,-20))

func roof_tick(dt,tt):
 game.block.tick(dt,false)
 pose(hero.visual,"slump" if tt<2.6 else "fists",dt,4)
 hero.visual.bend("Head",.35*(1.0-smoothstep(1.2,2.0,tt)),0,.25*sin(tt*.9))

func suited():
 if hero.civilian:
  hero.change_outfit(false)
  game.sfx.play("success",.7,-6)
 var R=roof(19,22)
 stand(R+Vector3(0,.02,-3.5),R+Vector3(-.9,0,-12))

func suited_tick(dt,tt):
 game.block.tick(dt,false)
 pose(hero.visual,"fists",dt,6)
 key.light_energy=2.2+.5*sin(tt*7)
 if origin==0:
  for side in ["L","R"]:
   if fmod(tt+(0.0 if side=="L" else .3),.7)<.42:bolts.spark(hero.visual.hand(side),hero.visual.joint("ForeArm."+side)+Vector3(0,.1,0),.012,floor(tt*26)+(0 if side=="L" else 5),.1)
 else:hero.visual.sample_parts("Unseal",1.0-smoothstep(.6,1.3,tt) if page.panels.size()>0 else 0.0)

# Four running steps, then off the edge and over the avenue.
func leap_tick(dt,tt):
 game.block.tick(dt,false)
 var R=roof(19,22)
 var way=Vector3(-1,0,-.55).normalized()
 var k=clampf((tt-1.05)/2.3,0,1)
 var from=R+Vector3(1.2,.02,-1.2)
 var run=minf(tt,1.05)*6.6
 hero.position=from+way*(run+k*24)+Vector3.UP*(9.5*k-17*k*k)
 hero.visual.rotation.y=atan2(-way.x,-way.z)
 if tt<1.05:
  body(.88)
  run_cycle(hero.visual,tt*2.6)
 else:
  body(.9,-.9*smoothstep(.25,.8,k))
  pose(hero.visual,"leap",dt,10)
  if origin==1:thrust(hero.visual,.8+k)
  else:
   for side in ["L","R"]:bolts.spark(hero.visual.hand(side),hero.visual.joint("UpperArm."+side),.014,floor(tt*28)+(0 if side=="L" else 5),.12)
 if tt>=1.05 and tt-dt<1.05:game.sfx.play("boom",1.7,-8)
 var eye=hero.position+way*lerpf(-.6,-3.2,k)+Vector3(-way.z,0,way.x)*lerpf(3.6,2.0,k)+Vector3.UP*lerpf(.9,2.4,k)
 cam.position=eye+Vector3(randf()-.5,randf()-.5,0)*.05*k
 cam.look_at(hero.position+Vector3.UP*1.0+way*2.5*k)

# Layout authored at 1152x648; stretch to the real screen (iPad 4:3, wide phones).
func fit(size):
 var extra=size-Vector2(1152,648)
 page.size=size
 for l in [title_card,title_sub]:l.custom_minimum_size.x=size.x
 title_card.position.y=232+extra.y/2
 title_sub.position.y=330+extra.y/2
 skip_hint.position=Vector2(792,604)+extra
 flash.size=size
