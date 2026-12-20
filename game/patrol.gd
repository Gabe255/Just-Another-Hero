extends Node3D

var controls=preload("res://controls.gd").new()
var profile=preload("res://profile.gd").new()
var hero=preload("res://hero.gd").new()
var block=preload("res://block.gd").new()
var incident
var hud=CanvasLayer.new()
var panel=Panel.new()
var title
var rows=[]
var status
var message
var hints
var marker
var page="select"
var index=0
var options=[]
var waiting=""
var timer=0.0
var touch_ui=Node2D.new()
var boost_style
var stick_ui
var finger=-1
var camera_finger=-1
var rise_label
var flight_label
var anchor=Vector2.ZERO
var pad_ready=true
var resume_wait=0
var wallet=0
var testing=false
var portrait=Camera3D.new()
var street_start=false
var last_origin=0
var verifier
var city
var alert_text=""
var dialog_cb
var dialog_lines=[]
const FLAGS=["auto vault","auto hurdle","auto ledge grab","auto climb","auto landing roll","air steering","flight stabilization","combat targeting"]
const SETTINGS=["deadzone","camera","flight","rumble","resolution"]

func _ready():
 testing="--verify" in OS.get_cmdline_user_args()
 hero.recovered.connect(func():notify("Back on your feet. The rescue is still active."))
 if testing: profile.path="user://test-"+str(Time.get_ticks_usec())+".json"
 profile.read()
 controls.setup(profile.data)
 add_child(block)
 block.build()
 add_child(hero)
 hero.setup(controls)
 block.avatar(hero)
 city=preload("res://city.gd").new()
 add_child(city)
 city.setup(self)
 city.load_state(profile.data.get("city",{}))
 hero.attack.connect(city.events.hit)
 add_child(portrait)
 portrait.position=Vector3(-.95,1.08,18.85)
 portrait.fov=33
 portrait.rotation.x=-.035
 add_child(hud)
 status=label(hud,Vector2(28,21),23)
 message=label(hud,Vector2(28,87),18,"ffea89")
 hints=label(hud,Vector2(22,590),14)
 marker=label(hud,Vector2.ZERO,19,"ffe072")
 hud.add_child(touch_ui)
 hud.add_child(panel)
 panel.position=Vector2(55,46)
 panel.size=Vector2(498,550)
 var style=StyleBoxFlat.new()
 style.bg_color=Color("101932f8")
 style.border_width_left=6
 style.border_color=Color("55edff")
 panel.add_theme_stylebox_override("panel",style)
 title=label(panel,Vector2(30,26),30,"63efff")
 for i in 10:
  rows.append(label(panel,Vector2(30,110+i*40),19))
 label(panel,Vector2(30,511),15,"a8bcdf").text="Up Down   Choose       Enter / South   Confirm       Esc / East   Back"
 if OS.has_feature("web") and OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or "--touch" in OS.get_cmdline_user_args(): make_touch()
 Input.joy_connection_changed.connect(connection)
 get_viewport().scaling_3d_scale=profile.data.resolution
 menu("select")
 if testing:
  verifier=preload("res://verify.gd").new()
  verifier.run(self)

func connection(device,connected):
 if not connected and page=="":
  menu("pause")
  notify("Controller disconnected")

func label(parent,p,size,color="ffffff"):
 var l=Label.new()
 parent.add_child(l)
 l.position=p
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 l.add_theme_font_size_override("font_size",size)
 l.add_theme_color_override("font_color",Color(color))
 l.add_theme_color_override("font_outline_color",Color("101632"))
 l.add_theme_constant_override("outline_size",5)
 return l

func make_touch():
 stick_ui=preload("res://touch_stick.gd").new()
 touch_ui.add_child(stick_ui)
 stick_ui.place(Vector2.ZERO,Vector2.ZERO,false)
 for i in 11:
  var action=["pause","phone","boost","guard","blast","strike","descend","fly","jump","dash","use"][i]
  if action=="":continue
  var button=TouchScreenButton.new()
  button.action=action
  touch_ui.add_child(button)
  button.shape=RectangleShape2D.new()
  button.shape.size=Vector2(88,60)
  button.position=Vector2(1090-i*104,56) if i<2 else Vector2(864+(i-2)%3*99,432+int((i-2)/3)*74)
  var rect=Panel.new()
  button.add_child(rect)
  rect.position=Vector2(-44,-30)
  rect.size=Vector2(88,60)
  var style=StyleBoxFlat.new()
  style.set_corner_radius_all(16)
  style.set_border_width_all(2)
  style.border_color=Color("59e9ff" if action in ["blast","strike","fly","jump"] else "91aacc")
  style.bg_color=Color("0e1a39d0")
  rect.add_theme_stylebox_override("panel",style)
  if action=="boost":
   boost_style=style
   button.action=""
   button.pressed.connect(func():set_touch_boost(not controls.touch_boost))
  else:
   button.pressed.connect(func():style.bg_color=Color("1679b8"))
   button.released.connect(func():style.bg_color=Color("0e1a39d0"))
  rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
  var caption=label(button,Vector2(-44,-11),15)
  caption.custom_minimum_size.x=88
  caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  caption.text=action.to_upper()
  if action=="jump":rise_label=caption
  if action=="fly":flight_label=caption
 label(touch_ui,Vector2(106,594),16).text="MOVE"

func set_touch_boost(enabled):
 controls.touch_boost=enabled
 if boost_style:boost_style.bg_color=Color("0076ae" if enabled else "0e1a39d0")

func notify(text):
 message.text=text
 timer=4.2

func refresh_touch():
 for item in touch_ui.get_children():
  if item is TouchScreenButton:
   item.visible=item.action=="" or not hero.civilian or item.action in ["use","phone","pause","boost","jump"]

func save():
 profile.data.city=city.data
 if incident:
  profile.data.origin=hero.origin
  profile.data.streetwear=hero.civilian
  profile.data.incident=incident.info.duplicate(true)
  if incident.info.closed and wallet==0:
   wallet=1
   profile.data.rep+=1
 if not profile.write(): notify("Checkpoint unavailable. "+profile.error)

func start(origin,resume=false):
 if city.inside.place!="":
  city.inside.close()
  city.street(true)
  hero.collision_mask=1
  hero.arm.spring_length=4.35
 city.events.clear()
 if incident:
  hero.attack.disconnect(incident.hit)
  incident.queue_free()
 last_origin=origin
 hero.origin=origin
 hero.change_outfit(profile.data.get("streetwear",false) if resume else street_start)
 hero.reset()
 hero.camera.make_current()
 refresh_touch()
 incident=preload("res://incident.gd").new()
 add_child(incident)
 incident.setup(block,hero,profile.data.incident if resume else {})
 incident.notice.connect(notify)
 incident.checkpoint.connect(save)
 wallet=int(incident.info.closed)
 menu("")
 notify("Jordan   /   Two drones just knocked a courier down at the crossing.")
 save()

func menu(next):
 resume_wait=2
 page=next
 waiting=""
 index=0
 options=[]
 panel.visible=page!=""
 touch_ui.visible=not panel.visible
 status.visible=not panel.visible
 marker.visible=not panel.visible
 hints.visible=not panel.visible and touch_ui.get_child_count()==0
 message.visible=not panel.visible
 controls.touch=Vector2.ZERO
 set_touch_boost(false)
 controls.mouse_strike=false
 hero.camera_lag=Vector2.ZERO
 if stick_ui:stick_ui.place(Vector2.ZERO,Vector2.ZERO,false)
 finger=-1
 camera_finger=-1
 controls.look=Vector2.ZERO
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if page=="" and touch_ui.get_child_count()==0 else Input.MOUSE_MODE_VISIBLE
 match page:
  "select":
   title.text="JUST ANOTHER HERO\nFIRST PATROL"
   hero.position=hero.spawn
   hero.visual.reset_pose()
   hero.visual.rotation.y=PI-.26
   hero.fx.clear()
   hero.shield.hide()
   hero.cable.hide()
   portrait.make_current()
   options=["Powered Human    /    super speed","Armored Hero    /    glide + heavy fists","Starting outfit","Settings"]
   if profile.data.origin>=0:options.push_front("Continue checkpoint")
  "pause":
   title.text="PATROL PAUSED"
   options=["Resume","Settings","Save and return to title"]
   if hero.origin==1 and not hero.civilian:
    options.append("Close helmet" if hero.visual.helmet_open else "Retract helmet")
  "phone":
   title.text="CITYWATCH   /   "+city.time_text()
   options=["Medics dispatched" if incident.info.reported else "Report theft + request medics"]
   if city.events.active!="":options.append("Report filed" if city.events.reported else "Report: "+city.events.alert_short())
   options+=["Messages   /   Jordan","Bag   /   $%d"%city.data.money,"Back to patrol"]
  "city":
   options=dialog_opts
  "messages":
   title.text="MESSAGES   /   JORDAN"
   options=["Back to CityWatch"]
   dialog_lines=city.texts()
  "settings":
   title.text="SETTINGS"
   options=["Movement + targeting","Remap controls"]+SETTINGS+["Power effects","Back"]
  "assist":
   title.text="ASSISTS"
   options=FLAGS+["Back"]
  "bind","more":
   title.text="REMAP   /   choose action"
   options=controls.bindings.keys().slice(0,8) if page=="bind" else controls.bindings.keys().slice(8)
   options+=["Next" if page=="bind" else "Previous","Back"]
  "done":
   title.text="COURIER SAFE   /   +1"
   options=["Patrol the block","Replay encounter","Return to title"]
 draw_menu()

func draw_menu():
 for i in rows.size():
  var l=rows[i]
  l.text=""
  if i>=options.size():continue
  var a=options[i]
  var suffix=""
  if a=="Power effects":suffix="    ON" if profile.data.get("effects",true) else "    OFF"
  if a=="Starting outfit":suffix="    Civilian" if street_start else "    Hero"
  if page=="assist" and a in FLAGS: suffix="    ON" if profile.data.assists.get(a,true) else "    OFF"
  if page=="settings" and a in SETTINGS:suffix="    %.2f"%profile.data[a]
  if page in ["bind","more"] and a in controls.bindings:suffix="    "+controls.hint(a)
  l.text=(">   " if index==i else "     ")+a+suffix
  l.modulate=Color("ffe074") if index==i else Color.WHITE
 if page=="select":
  var selected=options[index]
  if selected.begins_with("Armored") or selected.begins_with("Powered"):
   last_origin=int(selected.begins_with("Armored"))
  var preview=last_origin
  if selected=="Continue checkpoint":
   preview=hero.visual.CIVILIAN if profile.data.get("streetwear",false) else int(profile.data.origin)
  elif street_start:
   preview=hero.visual.CIVILIAN
  hero.visual.equip(preview)
  hero.visual.rotation.y=PI-.26
  rows[5].text="CARGO THEFT    /    Westbrook crossing"
  rows[6].text="Stop two drones and free the courier."
  rows[7].text="Use CityWatch to dispatch medics."
  rows[8].text="Use the booth by spawn to change."
  rows[9].text="Prototype   •   placeholder geometry" if not profile.error else profile.error
 if page=="messages" or page=="city":
  var at=options.size()+1
  for line in dialog_lines:
   if at>=rows.size():break
   rows[at].text=line
   rows[at].modulate=Color("cfe0ff")
   at+=1
 if page=="done":
  rows[4].text="WESTBROOK NEWS    /    Theft stopped"
  rows[5].text="Medics have taken over at the crossing."
  rows[7].text="Jordan   /   Dinner’s cold. You did good."

func choose():
 var a=options[index]
 match page:
  "select":
   if a=="Settings":menu("settings")
   elif a=="Starting outfit":
    street_start=not street_start
    draw_menu()
   elif a=="Continue checkpoint":start(int(profile.data.origin),true)
   else:start(int(a.begins_with("Armored")))
  "pause","done":
   if index==3:
    hero.visual.helmet_open=not hero.visual.helmet_open
    menu("")
   elif index==0:menu("")
   elif index==1:
    if page=="done":start(hero.origin)
    else:menu("settings")
   else:
    save()
    menu("select")
  "phone":
   if index==0:
    incident.report()
    menu("")
   elif a.begins_with("Report"):
    city.events.report()
    menu("")
   elif a.begins_with("Messages"):menu("messages")
   elif a.begins_with("Bag"):city.bag_menu()
   else:menu("")
  "city":dialog_cb.call(index,a)
  "messages":menu("phone")
  "settings":
   if index==0:menu("assist")
   elif index==1:menu("bind")
   elif a=="Power effects":
    profile.data.effects=not profile.data.get("effects",true)
    hero.fx.clear()
    save()
    draw_menu()
   elif a=="Back":back()
   else:
    var lower=[.1,.5,.5,0,.5][index-2]
    var upper=[.5,2,2,1,1][index-2]
    var val=snappedf(profile.data[a]+.1,.1)
    profile.data[a]=lower if val>upper else val
    get_viewport().scaling_3d_scale=profile.data.resolution
    controls.setup(profile.data)
    save()
    draw_menu()
  "assist":
   if a=="Back":back()
   else:
    profile.data.assists[a]=not profile.data.assists.get(a,true)
    save()
    draw_menu()
  "bind","more":
   if a=="Back":back()
   elif a in ["Next","Previous"]:menu("more" if page=="bind" else "bind")
   else:
    waiting=a
    title.text="Press key or pad button"

func dialog(t,lines,opts,cb):
 dialog_opts=opts
 dialog_cb=cb
 menu("city")
 title.text=t
 dialog_lines=lines
 draw_menu()

var dialog_opts=[]
func change_outfit(private=false):
 set_touch_boost(false)
 hero.change_outfit(not hero.civilian)
 refresh_touch()
 save()
 notify("Streetwear equipped" if hero.civilian else "Suit equipped")
 city.on_outfit_change(private)

func back():
 if page in ["bind","more","assist"]:menu("settings")
 elif page=="settings":menu("pause" if incident and not from_title else "select")
 elif page=="messages":menu("phone")
 elif page=="city":menu("")
 elif page!="select":menu("")

var from_title=true
func _input(e):
 if not is_node_ready():return
 controls.detect(e)
 if page=="select":from_title=true
 if page=="":from_title=false
 if page=="" and e is InputEventMouseButton and e.device!=InputEvent.DEVICE_ID_EMULATION and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
  controls.mouse_strike=true
 if e is InputEventScreenTouch and page=="":
  var p=e.position
  if e.pressed and p.x>=510 and p.y>95 and (p.x<805 or p.y<310) and camera_finger<0:
   camera_finger=e.index
  elif not e.pressed and camera_finger==e.index:camera_finger=-1
  if e.pressed and p.x<510 and finger<0:
   finger=e.index
   anchor=p
   if stick_ui:stick_ui.place(p,Vector2.ZERO,true)
  elif not e.pressed and finger==e.index:
   finger=-1
   controls.touch=Vector2.ZERO
   if stick_ui:stick_ui.place(anchor,controls.touch,false)
 if e is InputEventScreenDrag and page=="":
  if e.index==finger:
   var offset=e.position-anchor
   var amount=smoothstep(6,82,offset.length())
   controls.touch=offset.normalized()*amount
   if stick_ui:stick_ui.place(anchor,controls.touch,true)
  elif e.index==camera_finger:controls.look+=e.relative*Vector2(.68,.48)
 if waiting!="":
  if (e is InputEventKey or e is InputEventJoypadButton) and e.is_pressed() and not e.is_echo():
   controls.rebind(waiting,e)
   waiting=""
   title.text="REMAP   /   choose action"
   save()
   draw_menu()
  return
 if page=="":
  if e.is_action_pressed("pause"): menu("pause")
  elif e.is_action_pressed("phone"):menu("phone")
  return
 if e is InputEventJoypadMotion and e.axis==JOY_AXIS_LEFT_Y:
  if abs(e.axis_value)<.3:pad_ready=true
  if pad_ready and abs(e.axis_value)>.65:
   pad_ready=false
   index=wrapi(index+int(sign(e.axis_value)),0,options.size())
   draw_menu()
  return
 if e is InputEventMouseButton and e.pressed and e.button_index==1:
  var p=e.position-panel.position
  if p.x>0 and p.x<498 and p.y>=105 and p.y<105+options.size()*40:
   index=int((p.y-105)/40)
   choose()
  return
 if (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B) or e.is_action_pressed("ui_cancel") or e.is_action_pressed("pause") or e.is_action_pressed("phone"):back()
 elif e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):choose()
 elif e.is_action_pressed("ui_down") or e.is_action_pressed("ui_up"):
  index=wrapi(index+(1 if e.is_action_pressed("ui_down") else -1),0,options.size())
  draw_menu()

func _physics_process(dt):
 if page=="select":hero.visual.idle(dt)
 if page!="": return
 if resume_wait>0:
  resume_wait-=1
  return
 hero.carrying=block.carried!=null
 hero.step(dt)
 if rise_label:
  rise_label.text="RISE" if hero.flying else "JUMP"
  flight_label.text="EXIT FLY" if hero.flying else "FLY"
 city.tick(dt,incident.info.closed)
 var city_used=city.prompt!="" and Input.is_action_just_pressed("use") and city.use()
 if page!="":return
 if not city_used and block.at_booth(hero) and Input.is_action_just_pressed("use"):change_outfit()
 if Input.is_action_just_pressed("fly") and hero.flying:
  notify("Flight   /   Hold Rise or Jump to climb. Descend to land.")
 block.tick(dt,not incident.info.closed)
 var was=incident.info.closed
 incident.tick(dt)
 if not was and incident.info.closed:
  menu("done")
  return
 timer-=dt
 if timer<=0: message.text=""
 status.text="HP %03d    /    %s    /    REP %d    /    %s    /    $%d\n%s" % [hero.hp,hero.state.to_upper(),profile.data.rep,city.time_text(),city.data.money,incident.objective()]
 if incident.info.closed and city.events.active!="":status.text=status.text.get_slice("\n",0)+"\n"+city.events.objective()
 var car_prompt="" if city_used else block.lift(hero,not hero.civilian and not block.at_booth(hero) and (incident.info.rescued or hero.position.distance_to(incident.courier.position)>=3))
 if hero.civilian:car_prompt="Civilian   /   Suit up at the booth by spawn"
 if block.at_booth(hero):car_prompt=("Use" if rise_label else controls.hint("use"))+"   /   "+("Suit up" if hero.civilian else "Change into streetwear")
 if city.prompt!="":car_prompt=("Use" if rise_label else controls.hint("use"))+"   /   "+city.prompt
 if car_prompt!="":status.text=status.text.get_slice("\n",0)+"\n"+car_prompt
 var target=incident.courier.global_position+Vector3.UP*2.8
 if incident.info.hp.max()>0 and hero.position.distance_to(target)>15:target=Vector3(0,3,-13)
 marker.visible=not incident.info.closed and (not incident.info.rescued or incident.info.hp.max()>0)
 if incident.info.closed and city.events.active!="":
  target=city.events.marker()
  marker.visible=true
 if city.inside.place!="":marker.visible=false
 if incident.info.rescued and incident.info.hp.max()>0:
  target=incident.drones[0 if incident.info.hp[0]>0 else 1].position+Vector3.UP*1.3
 var point=hero.camera.unproject_position(target) if not hero.camera.is_position_behind(target) else Vector2(522,502)
 if abs(point.x-576)<108 and point.y>250 and point.y<470:point.y=222
 marker.position=point.clamp(Vector2(35,135),Vector2(1000,512))
 marker.text="V  %d m"%hero.position.distance_to(target)
 var c=controls
 if hero.civilian:
  hints.text="%s Jump    %s Sprint    %s Assist / change    %s Phone    %s Pause" % [c.hint("jump"),c.hint("boost"),c.hint("use"),c.hint("phone"),c.hint("pause")]
  return
 hints.text="%s Jump / rise    %s Flight    %s Down    %s Boost    %s Dodge    %s Strike    %s Blast    %s Guard    %s Assist    %s Phone    %s Pause" % [c.hint("jump"),c.hint("fly"),c.hint("descend"),c.hint("boost"),c.hint("dash"),c.hint("strike"),c.hint("blast"),c.hint("guard"),c.hint("use"),c.hint("phone"),c.hint("pause")]
