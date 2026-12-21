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
var hud_layer=Control.new()
var hp_fill
var hp_text
var info
var goal_card
var goal_text
var toast
var pill
var pill_key
var pill_glyph
var pill_text
var sel_bar
var footer
var touch_buttons={}
var cutscene=preload("res://cutscene.gd").new()
var chapter=preload("res://chapter_one.gd").new()
var story=preload("res://story_case.gd").new()
var phone_detail
var phone_app
var phone_description
var phone_status
var combo=0
var combo_time=0.0
var combo_moves=[]
var combo_label
var combo_sub
var last_hp=100
var card
var seen_hud=""
var seen_goal=""
var hud_time=6.0
var goal_time=8.0
var hint_time=12.0
var last_pad=-2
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
 block.district.watcher=hero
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
 hud.add_child(hud_layer)
 hud_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
 card=plate(hud_layer,Vector2(16,14),Vector2(372,84),"0b1430dd","55edff")
 status=label(card,Vector2(18,8),17,"e8f6ff")
 plate(card,Vector2(18,36),Vector2(240,14),"05081a","05081a",0,4)
 hp_fill=plate(card,Vector2(20,38),Vector2(236,10),"59e9ff","59e9ff",0,3)
 hp_text=label(card,Vector2(268,29),18,"ffffff")
 info=label(card,Vector2(18,56),14,"a8c4e8")
 goal_card=plate(hud_layer,Vector2(16,106),Vector2(372,60),"0b1430c8","ffd24a")
 label(goal_card,Vector2(18,7),12,"ffd24a").text="OBJECTIVE"
 goal_text=label(goal_card,Vector2(18,24),16)
 goal_text.custom_minimum_size.x=340
 goal_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 toast=plate(hud_layer,Vector2(400,14),Vector2(352,40),"101932ee","ffd24a",2,12)
 message=label(toast,Vector2(16,9),16,"ffea89")
 pill=plate(hud_layer,Vector2(400,500),Vector2(352,44),"0b1430ee","63ff9b",2,22)
 pill_key=plate(pill,Vector2(9,7),Vector2(52,30),"63ff9b","63ff9b",0,8)
 pill_glyph=label(pill_key,Vector2(0,5),14,"05081a")
 pill_glyph.custom_minimum_size.x=52
 pill_glyph.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 pill_glyph.add_theme_constant_override("outline_size",0)
 pill_text=label(pill,Vector2(72,11),17)
 hints=label(hud_layer,Vector2(18,618),13,"bcd0ee")
 combo_label=label(hud_layer,Vector2(880,150),54,"ffe14a")
 combo_label.custom_minimum_size=Vector2(250,64)
 combo_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 combo_label.pivot_offset=Vector2(200,32)
 combo_label.add_theme_constant_override("outline_size",14)
 combo_label.add_theme_color_override("font_outline_color",Color("101018"))
 combo_sub=label(hud_layer,Vector2(880,214),17,"ffffff")
 combo_sub.custom_minimum_size.x=250
 combo_sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 combo_sub.text="HIT COMBO"
 combo_label.hide()
 combo_sub.hide()
 add_child(cutscene)
 cutscene.setup(self)
 cutscene.finished.connect(func():chapter.after_origin(cutscene.origin))
 add_child(chapter)
 chapter.setup(self)
 add_child(story)
 story.setup(self)
 marker=label(hud,Vector2.ZERO,19,"ffe072")
 hud.add_child(touch_ui)
 hud.add_child(panel)
 panel.position=Vector2(48,40)
 panel.size=Vector2(512,568)
 var style=StyleBoxFlat.new()
 style.bg_color=Color("0b1330f4")
 style.set_border_width_all(3)
 style.border_width_left=10
 style.border_color=Color("05081a")
 style.set_corner_radius_all(14)
 style.shadow_color=Color("0008")
 style.shadow_size=10
 style.shadow_offset=Vector2(6,8)
 panel.add_theme_stylebox_override("panel",style)
 plate(panel,Vector2(3,12),Vector2(7,544),"55edff","55edff",0,3)
 title=label(panel,Vector2(32,22),30,"63efff")
 plate(panel,Vector2(32,92),Vector2(448,3),"55edff","55edff",0,1)
 sel_bar=plate(panel,Vector2(20,104),Vector2(472,36),"1b3b78","ffd24a",2,8)
 for i in 10:
  rows.append(label(panel,Vector2(36,110+i*40),19))
 footer=label(panel,Vector2(32,528),14,"a8bcdf")
 phone_detail=plate(hud,Vector2(584,80),Vector2(520,482),"0a1329f2","5ce1ef",2,24)
 label(phone_detail,Vector2(28,22),16,"80d4e9").text="CITYWATCH  /  WESTBROOK"
 phone_app=label(phone_detail,Vector2(28,78),34,"ffe14a")
 phone_app.custom_minimum_size.x=464
 phone_app.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 phone_description=label(phone_detail,Vector2(28,170),22,"e2edff")
 phone_description.custom_minimum_size.x=464
 phone_description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 phone_status=label(phone_detail,Vector2(28,400),17,"9bc4de")
 phone_status.custom_minimum_size.x=464
 phone_detail.hide()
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

func landed(_at,_move):
 if combo_time<=0:combo_moves.clear()
 if _move not in combo_moves:combo_moves.append(_move)
 combo=combo+1 if combo_time>0 else 1
 combo_time=2.4
 controls.vibrate()
 if combo>=2:
  combo_label.text="%d"%combo
  combo_label.scale=Vector2.ONE*1.45
  combo_label.show()
  combo_sub.text="STYLE / VARIETY" if combo_moves.size()>=3 else ("HIT COMBO" if combo<5 else ("ON FIRE!" if combo<10 else "UNSTOPPABLE!"))
  combo_sub.show()

func tick_combo(dt):
 combo_time-=dt
 if hero.hp<last_hp:combo_time=0
 last_hp=hero.hp
 combo_label.scale=combo_label.scale.lerp(Vector2.ONE,1-exp(-dt*14))
 combo_label.modulate.a=clampf(combo_time/.4,0,1)
 combo_sub.modulate.a=combo_label.modulate.a
 if combo_time<=0:
  combo=0
  combo_moves.clear()
  combo_label.hide()
  combo_sub.hide()

func plate(parent,p,size,bg,edge,edge_width=2,radius=10):
 var n=Panel.new()
 parent.add_child(n)
 n.position=p
 n.size=size
 n.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var st=StyleBoxFlat.new()
 st.bg_color=Color(bg)
 st.border_color=Color(edge)
 st.set_border_width_all(edge_width)
 if edge_width>0:st.border_width_left=5
 st.set_corner_radius_all(radius)
 n.add_theme_stylebox_override("panel",st)
 return n

func update_hud(goal,prompt):
 var dt=get_physics_process_delta_time()
 # Cards fade when nothing changes; they return on damage, money, outfit or a new objective.
 var key="%d|%d|%s|%d"%[hero.hp,city.data.money,hero.civilian,profile.data.rep]
 if key!=seen_hud:
  seen_hud=key
  hud_time=5.0
 if goal!=seen_goal:
  seen_goal=goal
  goal_time=8.0
 hud_time-=dt
 goal_time-=dt
 hint_time-=dt
 if controls.pad!=last_pad:
  last_pad=controls.pad
  hint_time=10.0
 card.modulate.a=move_toward(card.modulate.a,1.0 if hud_time>0 or hero.hp<60 else 0.0,dt*3)
 goal_card.modulate.a=move_toward(goal_card.modulate.a,1.0 if goal_time>0 else 0.0,dt*3)
 hints.modulate.a=move_toward(hints.modulate.a,1.0 if hint_time>0 else 0.0,dt*2)
 if touch_buttons.has("descend"):
  touch_buttons.descend.visible=hero.flying and not hero.civilian
  touch_buttons.use.visible=prompt!=""
 status.text=("CIVILIAN" if hero.civilian else ["POWERED HUMAN","ARMORED HERO"][hero.origin])+"   •   "+hero.state.to_upper()
 hp_fill.size.x=236.0*clampf(hero.hp/100.0,0,1)
 hp_fill.get_theme_stylebox("panel").bg_color=Color("59e9ff" if hero.hp>50 else ("ffd24a" if hero.hp>25 else "ff4a5a"))
 hp_text.text=str(hero.hp)
 var area="UNIVERSITY LAB" if chapter.lab_active else (city.inside.PLACES[city.inside.place][0] if city.inside.place!="" else block.districts.zone(hero.position))
 if area!=zone_name:
  if zone_name!="" and city.inside.place=="":notify("Entering   "+area)
  zone_name=area
 info.text="%s   •   REP %d   •   %s   •   $%d"%[area,profile.data.rep,city.time_text(),city.data.money]
 goal_card.visible=goal!=""
 goal_text.text=goal
 goal_card.size.y=34+goal_text.get_line_count()*22
 toast.visible=message.text!=""
 toast.size.x=minf(600,message.get_minimum_size().x+34)
 toast.position.x=clampf(576-toast.size.x/2,400,1004-toast.size.x)
 pill.visible=prompt!=""
 pill_text.text=prompt
 pill_glyph.text="USE" if touch_ui.get_child_count()>0 and controls.pad<0 else controls.hint("use")
 pill.size.x=pill_text.get_minimum_size().x+90
 pill.position.x=576-pill.size.x/2
 if touch_buttons.has("use"):touch_buttons.use.set_lit(prompt!="")

# action: [caption, position, radius, accent]. Thumb arc around JUMP; system buttons top right.
const TOUCH={"jump":["JUMP",Vector2(1070,560),46,"59e9ff"],"strike":["STRIKE",Vector2(960,592),36,"ffd24a"],
 "blast":["BLAST",Vector2(966,490),32,"59e9ff"],"dash":["DODGE",Vector2(1078,452),29,"b9c8e6"],
 "guard":["GUARD",Vector2(864,604),28,"b9c8e6"],"fly":["FLY",Vector2(1090,356),27,"59e9ff"],
 "descend":["DOWN",Vector2(1004,394),25,"b9c8e6"],"boost":["BOOST",Vector2(870,512),27,"ff8a3d"],
 "use":["USE",Vector2(900,412),32,"63ff9b"],"phone":["PHONE",Vector2(1048,40),23,"b9c8e6"],"pause":["II",Vector2(1108,40),23,"b9c8e6"]}
func make_touch():
 stick_ui=preload("res://touch_stick.gd").new()
 touch_ui.add_child(stick_ui)
 stick_ui.place(Vector2.ZERO,Vector2.ZERO,false)
 for action in TOUCH:
  var t=TOUCH[action]
  var button=preload("res://touch_button.gd").new()
  touch_ui.add_child(button)
  button.setup(action,t[0],t[1],t[2],t[3])
  touch_buttons[action]=button
  if action=="boost":
   button.action=""
   button.pressed.connect(func():set_touch_boost(not controls.touch_boost))
 rise_label=touch_buttons.jump
 flight_label=touch_buttons.fly
 label(touch_ui,Vector2(112,594),15,"bcd0ee").text="MOVE"

func on_button(p):
 for b in touch_buttons.values():
  if b.visible and p.distance_to(b.position)<b.radius+12:return true
 return false

func set_touch_boost(enabled):
 controls.touch_boost=enabled
 if touch_buttons.has("boost"):touch_buttons.boost.set_lit(enabled)

func notify(text):
 message.text=text
 timer=4.2

func refresh_touch():
 for item in touch_ui.get_children():
  if item is TouchScreenButton:
   item.visible=item.action=="" or not hero.civilian or item.action in ["use","phone","pause","boost","jump"]

func save():
 # Do not overwrite an existing checkpoint during the unsaved civilian prologue.
 if chapter.active:return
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
 if chapter.active:chapter.cleanup()
 story.ink.hide()
 chapter.practice_pending=false
 if city.inside.place!="":
  city.inside.close()
  city.street(true)
  hero.collision_mask=1
  hero.bounds=Vector3.ZERO
  hero.arm.spring_length=4.35
 city.events.clear()
 city.hero_network.reset_dispatch()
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
 incident.landed.connect(landed)
 combo=0
 combo_time=0.0
 combo_moves.clear()
 hud_time=6.0
 goal_time=8.0
 hint_time=12.0
 incident.checkpoint.connect(save)
 wallet=int(incident.info.closed)
 menu("")
 notify("Jordan   /   Two drones just knocked a courier down at the crossing.")
 save()

# New games open with a playable civilian chapter; tests retain direct patrol entry.
func intro(origin):
 if testing:
  start(origin)
  return
 chapter.begin(origin)

func play_origin(origin):
 page="cutscene"
 phone_detail.hide()
 marker.hide()
 panel.hide()
 hud_layer.hide()
 touch_ui.hide()
 cutscene.play(origin)

func menu(next):
 if chapter.active and next=="phone":
  chapter.phone()
  return
 if chapter.active and next=="pause":
  chapter.pause_menu()
  return
 resume_wait=2
 page=next
 phone_detail.visible=page=="phone"
 waiting=""
 index=0
 options=[]
 panel.visible=page!=""
 touch_ui.visible=not panel.visible
 hud_layer.visible=not panel.visible
 marker.visible=not panel.visible
 hints.visible=touch_ui.get_child_count()==0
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
   title.text="YOUR PHONE   /   "+city.time_text()
   options=["Medics dispatched" if incident.info.reported else "Report theft + request medics"]
   if city.events.active!="":options.append("Report filed" if city.events.reported else "Report: "+city.events.alert_short())
   options+=["Messages   /   Jordan","Bag   /   $%d"%city.data.money,"Westbrook News","HeroLink","Story journal","Back to patrol"]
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
  l.text=a+suffix
  l.modulate=Color("ffe074") if index==i else Color.WHITE
 sel_bar.visible=index<options.size()
 sel_bar.position.y=104+index*40
 footer.text="Tap an option        Pause button   Back" if touch_ui.get_child_count()>0 and controls.pad<0 else ("%s  Confirm        %s  Back        Stick / D-pad  Choose"%(["Cross","Circle"] if controls.ps else ["A","B"]) if controls.pad>=0 else "W S / Arrows  Choose        Enter / E  Confirm        Esc  Back")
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
  rows[5].text="CHAPTER 1   /   Just a Regular Tuesday"
  rows[6].text="Two origins. One city."
  rows[7].text="A superhero adventure."
  rows[8].text="Continue or choose your origin."
  rows[9].text="Development build" if not profile.error else profile.error
 if page=="messages" or page=="city":
  var at=options.size()+1
  for line in dialog_lines:
   if at>=rows.size():break
   rows[at].text=line
   rows[at].modulate=Color("cfe0ff")
   at+=1
 if page=="phone":update_phone_detail()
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
   else:intro(int(a.begins_with("Armored")))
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
   elif a=="Westbrook News":city.incident_archive()
   elif a=="HeroLink":city.hero_link()
   elif a=="Story journal":story.journal()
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
var zone_name=""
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
 if page=="story_scene":
  if e.is_pressed() and not e.is_echo() and (e is InputEventKey or e is InputEventJoypadButton or e is InputEventScreenTouch or (e is InputEventMouseButton and e.device!=InputEvent.DEVICE_ID_EMULATION)):story.advance()
  return
 if page=="cutscene":
  if e.is_pressed() and not e.is_echo() and (e is InputEventKey or e is InputEventJoypadButton or e is InputEventScreenTouch or (e is InputEventMouseButton and e.device!=InputEvent.DEVICE_ID_EMULATION)):cutscene.press()
  return
 if page=="select":from_title=true
 if page=="":from_title=false
 if page=="" and e is InputEventMouseButton and e.device!=InputEvent.DEVICE_ID_EMULATION and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
  controls.mouse_strike=true
 if e is InputEventScreenTouch and page=="":
  var p=e.position
  if e.pressed and p.x>=510 and p.y>80 and not on_button(p) and (touch_buttons.size()>0 or p.x<805 or p.y<310) and camera_finger<0:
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
 var key=e is InputEventKey and e.pressed and not e.echo
 if key and e.physical_keycode in [KEY_W,KEY_S]:
  index=wrapi(index+(1 if e.physical_keycode==KEY_S else -1),0,options.size())
  draw_menu()
 elif key and e.physical_keycode==KEY_E:choose()
 elif (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B) or e.is_action_pressed("ui_cancel") or e.is_action_pressed("pause") or e.is_action_pressed("phone"):back()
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
 if chapter.active:
  chapter.tick(dt)
  return
 if rise_label:
  var rise="RISE" if hero.flying else "JUMP"
  var fly="LAND" if hero.flying else "FLY"
  if rise!=rise_label.caption or fly!=flight_label.caption:
   rise_label.caption=rise
   flight_label.caption=fly
   rise_label.queue_redraw()
   flight_label.queue_redraw()
 city.tick(dt,incident.info.closed)
 story.tick(dt)
 tick_combo(dt)
 var story_used=story.prompt()!="" and Input.is_action_just_pressed("use") and story.inspect()
 var city_used=story_used or (city.prompt!="" and Input.is_action_just_pressed("use") and city.use())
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
 var goal=incident.objective()
 if incident.info.closed and city.events.active!="":goal=city.events.objective()
 if incident.info.closed and city.events.active=="" and story.tracking():goal=story.objective()
 if hero.civilian and not incident.info.closed:goal+="\nSuit up at the booth by spawn"
 var car_prompt="" if city_used else block.lift(hero,not hero.civilian and not block.at_booth(hero) and (incident.info.rescued or hero.position.distance_to(incident.courier.position)>=3))
 car_prompt=car_prompt.trim_prefix("Use   /   ")
 if block.at_booth(hero):car_prompt="Suit up" if hero.civilian else "Change into streetwear"
 if city.prompt!="":car_prompt=city.prompt
 if story.prompt()!="":car_prompt=story.prompt()
 update_hud(goal,car_prompt)
 var target=incident.courier.global_position+Vector3.UP*2.8
 if incident.info.hp.max()>0 and hero.position.distance_to(target)>15:target=Vector3(0,3,-13)
 marker.visible=not incident.info.closed and (not incident.info.rescued or incident.info.hp.max()>0)
 if incident.info.closed and city.events.active!="":
  target=city.events.marker()
  marker.visible=true
 if incident.info.closed and city.events.active=="" and story.tracking():
  target=story.target()+Vector3.UP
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

func update_phone_detail():
 if options.is_empty() or index>=options.size():return
 var selected=options[index]
 phone_app.text=selected
 var description="Return to the city."
 if selected.begins_with("Report") or selected=="Medics dispatched":description="CityWatch / Check the current neighborhood alert and report requests."
 elif selected.begins_with("Messages"):description="Read Jordan's messages and keep up with civilian life."
 elif selected.begins_with("Bag"):description="Your belongings, snacks and gifts."
 elif selected=="Westbrook News":description="Local stories and the results of recent neighborhood incidents."
 elif selected=="HeroLink":description="Patrolling heroes, relationships, messages and team-up invitations."
 elif selected=="Story journal":description="Track active leads and review your completed story investigations."
 phone_description.text=description
 phone_status.text="DAY %d   •   REP %d   •   $%d"%[city.data.day,profile.data.rep,city.data.money]
