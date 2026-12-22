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
var visor=preload("res://visor.gd").new()
var speech
var spoken
var voice_time=0.0
var voice_rank=0
var reading
var legend=Node2D.new()
var message
var hints
var page="select"
var index=0
var options=[]
var waiting=""
var timer=0.0
var touch_ui=Node2D.new()
var stick_ui
# null = free. iOS finger ids can be any number, even negative.
var finger=null
var camera_finger=null
var camera_at=Vector2.ZERO
var talk=preload("res://talk.gd").new()
var skin="talk" # which face the menus wear: talk (speech box), phone, pause
var dim=ColorRect.new()
var deco=[]
var icons=[]
var phone_bar
var crime=false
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
var toast
var pill
var pill_key
var pill_glyph
var pill_text
var sel_bar
var footer
var touch_buttons={}
var cutscene=preload("res://cutscene.gd").new()
var tutorial=preload("res://tutorial.gd").new()
var speed_lines=preload("res://speed_lines.gd").new()
var smash=preload("res://smash.gd").new()
var moments=preload("res://moments.gd").new()
var extras=preload("res://extras.gd").new()
var weather=preload("res://weather.gd").new()
var life=preload("res://life.gd").new()
var gear=preload("res://gear.gd").new()
var photo=preload("res://photo.gd").new()
var grade=preload("res://grade.gd").new()
var wardrobe=preload("res://wardrobe.gd").new()
var derby=preload("res://derby.gd").new()
var sfx=preload("res://sfx.gd").new()
var chapter=preload("res://chapter_one.gd").new()
var door=preload("res://door.gd").new()
var earpiece=preload("res://earpiece.gd").new()
var link=preload("res://link.gd").new()
var story=preload("res://story_case.gd").new()
var campaign=preload("res://campaign.gd").new()
var scenes=preload("res://scenes.gd").new()
var critters=preload("res://critters.gd").new()
var front=preload("res://front.gd").new()
var combo=0
var combo_time=0.0
var combo_moves=[]
var combo_label
var reticle
var combo_sub
var last_hp=100
var seen_hud=""
var hud_time=6.0
var hint_time=12.0
var last_pad=-2
var city
var alert_text=""
var dialog_cb
var dialog_lines=[]
const FLAGS=["auto vault","auto hurdle","auto ledge grab","auto climb","auto landing roll","air steering","flight stabilization","combat targeting","jordan small talk"]
const SETTINGS=["deadzone","camera","flight","rumble","resolution"]
const NAMES={"deadzone":"Stick dead zone","camera":"Camera speed","flight":"Flying camera speed","rumble":"Vibration","resolution":"Picture sharpness","Movement + targeting":"Auto moves + aim help",
 "▶  CONTINUE":"CONTINUE","▶  PLAY   Powered Human":"NEW GAME   /   POWERS","▶  PLAY   Armored Hero":"NEW GAME   /   ARMOR"}

func _ready():
 testing="--verify" in OS.get_cmdline_user_args()
 var page_=ColorRect.new() # the page goes dark between falling and getting back up
 page_.color=Color("0d0f1a")
 page_.set_anchors_preset(Control.PRESET_FULL_RECT)
 page_.mouse_filter=Control.MOUSE_FILTER_IGNORE
 page_.modulate.a=0
 hud_layer.add_child(page_)
 hero.beaten.connect(func():
  if block.carried:block.drop(hero)
  sfx.play("boom",.7)
  var tw=create_tween()
  tw.tween_interval(.95)
  tw.tween_property(page_,"modulate:a",1.0,.4))
 loot.game=self
 add_child(loot)
 hero.recovered.connect(func():create_tween().tween_property(page_,"modulate:a",0.0,.5))
 hero.recovered.connect(func():
  # Dying indoors used to leave the interior loaded and the street hidden (endless respawn loop).
  leave_interior()
  city.events.carried=null # drop the cash bag where you fell
  hero.carrying=false
  if city.events.active=="rescue" and city.events.stage==1:city.events.finish("fail","You went down. The fire crew got him to safety.")
  notify("Back on your feet."))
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
 add_child(smash)
 smash.setup(self)
 hero.attack.connect(city.events.hit)
 hero.attack.connect(on_attack)
 hero.tricked.connect(on_trick)
 block.grazed.connect(car_hit)
 block.honked.connect(func(at):sfx.play("horn",randf_range(.86,1.12),-4-at.distance_to(hero.position)*.5))
 for car in block.cars+block.parked+block.districts.kerbside+block.districts.ring.map(func(c):return c[0]):car.crunched.connect(crunch)
 hero.foes=foes
 hero.collision_mask=5
 add_child(portrait)
 portrait.fov=40
 portrait.position=front.ROOF+Vector3(-1.35,.62,4.6)
 portrait.rotation=Vector3(.1,0,0)
 add_child(hud)
 hud.add_child(speed_lines)
 hud.add_child(hud_layer)
 hud_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
 hud_layer.add_child(visor)
 speech=plate(hud_layer,Vector2(316,544),Vector2(496,58),"080e20ed","49f2ff",2,5)
 spoken=label(speech,Vector2(14,5),17)
 spoken.size=Vector2(468,48)
 spoken.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 spoken.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 spoken.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 speech.hide()
 toast=plate(hud_layer,Vector2(400,14),Vector2(352,40),"101932ee","ffd24a",2,12)
 message=label(toast,Vector2(16,9),16,"ffea89")
 message.size.x=516
 message.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 pill=plate(hud_layer,Vector2(400,476),Vector2(352,44),"0b1430ee","63ff9b",2,22)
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
 combo_sub.add_theme_constant_override("outline_size",9)
 combo_sub.add_theme_color_override("font_outline_color",Color("101018"))
 combo_label.hide()
 combo_sub.hide()
 reticle=label(hud_layer,Vector2.ZERO,44,"ff4d5e")
 reticle.text="◇"
 reticle.hide()
 add_child(cutscene)
 cutscene.setup(self)
 add_child(door)
 door.setup(self)
 earpiece.game=self
 add_child(earpiece)
 link.game=self
 add_child(link)
 add_child(tutorial)
 add_child(sfx)
 hero.cue.connect(func(sound):
  sfx.play(sound)
  if sound=="slam":
   smash.burst(hero.position,3.2,Vector3.ZERO)
   hit_cars("slam")
   ground_slam())
 tutorial.setup(self)
 cutscene.finished.connect(func():chapter.begin(cutscene.origin) if cutscene.act=="morning" else start(cutscene.origin))
 add_child(chapter)
 chapter.setup(self)
 add_child(story)
 story.setup(self)
 add_child(campaign)
 campaign.setup(self)
 hud.add_child(touch_ui)
 hud.add_child(talk)
 talk.setup(self)
 hud.add_child(dim)
 dim.color=Color("04071699")
 dim.set_anchors_preset(Control.PRESET_FULL_RECT)
 dim.mouse_filter=Control.MOUSE_FILTER_IGNORE
 dim.hide()
 hud.add_child(moments)
 moments.setup(self)
 add_child(extras)
 extras.setup(self)
 add_child(weather)
 weather.setup(self)
 add_child(life)
 life.setup(self)
 add_child(critters)
 critters.setup(self)
 add_child(scenes)
 scenes.setup(self)
 add_child(gear)
 gear.setup(self)
 hud.add_child(photo)
 photo.setup(self)
 hud.add_child(wardrobe)
 wardrobe.setup(self)
 hud.add_child(derby)
 derby.setup(self)
 hud.add_child(grade)
 grade.setup(self)
 hud.add_child(front)
 front.setup(self)
 hud.add_child(panel)
 panel.add_child(legend)
 panel.position=Vector2(48,40)
 panel.size=Vector2(512,568)
 var style=StyleBoxFlat.new()
 style.bg_color=Color("0b1330f4")
 style.set_border_width_all(3)
 style.border_width_left=10
 style.border_color=Color("05081a")
 style.set_corner_radius_all(6)
 style.shadow_color=Color("0008")
 style.shadow_size=10
 style.shadow_offset=Vector2(6,8)
 panel.add_theme_stylebox_override("panel",style)
 deco.append(plate(panel,Vector2(3,12),Vector2(7,544),"55edff","55edff",0,3))
 title=label(panel,Vector2(32,20),27,"63efff")
 title.add_theme_font_override("font",visor.HEAD)
 deco.append(plate(panel,Vector2(32,92),Vector2(448,2),"385172","55edff",0,1))
 for i in 5:
  var hatch=plate(panel,Vector2(408+i*14,31),Vector2(8,26),"2b456e" if i<4 else "55edff","55edff",0,0)
  hatch.get_theme_stylebox("panel").skew=Vector2(.34,0)
  deco.append(hatch)
 sel_bar=plate(panel,Vector2(20,104),Vector2(458,36),"ffda45","ffda45",0,1)
 sel_bar.get_theme_stylebox("panel").skew=Vector2(.21,0)
 sel_bar.position.x=28
 phone_bar=label(panel,Vector2(40,20),14,"10131f")
 phone_bar.custom_minimum_size.x=364
 for i in 10:
  var icon=plate(panel,Vector2(32,107+i*40),Vector2(30,30),["34c759","2f7bff","ff9500","ff4d5e","8e5cff","00b8a9","5d6b8a"][i%7],"ffffff",0,9)
  var letter=label(icon,Vector2(0,4),16)
  letter.custom_minimum_size.x=30
  letter.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  icons.append(icon)
  rows.append(label(panel,Vector2(36,110+i*40),19))
 reading=label(panel,Vector2(36,170),17,"cfe0ff")
 reading.size.x=438
 reading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 footer=label(panel,Vector2(32,528),14,"a8bcdf")
 if OS.has_feature("web") and OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or "--touch" in OS.get_cmdline_user_args(): make_touch()
 Input.joy_connection_changed.connect(connection)
 get_viewport().size_changed.connect(fit)
 fit()
 if lite():lighten(self)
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
 l.add_theme_font_override("font",visor.HEAD if size>=28 else visor.BODY)
 l.add_theme_constant_override("outline_size",1 if size<28 else 4)
 return l

var super_meter=0.0
var trick_worth=8.0
var trick_rest=0.0
const DIFFICULTY=["Story","Normal","Hard"]

# Hits, parries, throws, takedowns and tricks all feed the same meter.
func charge(amount):
 if super_meter>=100 or hero.act.has("super"):return
 super_meter=minf(100,super_meter+amount*(1.4 if gear.has("battery") else 1.0))
 if super_meter<100:return
 sfx.play("success",1.5,-4)
 earpiece.say("super",1)

func on_trick(kind):
 charge(trick_worth)
 trick_worth=maxf(1.5,trick_worth*.72) # variety and restraint pay better than mashing
 trick_rest=5.0
 sfx.play("dash",1.0+kind*.12,-4)
 combo_sub.text=["","FRONT FLIP","CORKSCREW","STARFISH"][kind]
 combo_label.text=""
 combo_label.show()
 combo_sub.show()
 combo_time=maxf(combo_time,1.0)

func try_super():
 if super_meter<100 or hero.civilian or hero.carrying or not hero.act.is_empty():return
 if city.inside.place!="":return
 if not foes().any(func(p):return p.distance_to(hero.position)<26):
  notify("Save it.   Nobody here is worth it")
  return
 super_meter=33.0 if gear.has("over") else 0.0
 hero.unleash()
 gear.team_up()
 sfx.play("charge")
 sfx.drop()

# Powered: one storm that jumps from enemy to enemy. Armored: every launcher in the suit at once.
func on_attack(kind):
 if not hero.civilian:hit_cars(kind)
 if kind!="super":return
 var h=hero
 var list=[]
 if incident and not incident.info.closed:
  for i in incident.drones.size():
   if incident.info.hp[i]>0:list.append([incident.drones[i].position,func():incident.damage(i,4,"Launcher")])
 var ev=city.events
 if ev.active=="robbery" and ev.stage==0 and ev.robber:list.append([ev.robber.position+Vector3.UP,ev.robbery_down])
 if ev.villain and not ev.untouchable:list.append([ev.villain.position,func():ev.damage_villain(3)])
 if ev.gang:
  var gang=ev.gang
  for t in gang.standing():
   if t!=gang.held:list.append([gang.chest(t),func():if is_instance_valid(gang) and t.hp>0:gang.hurt(t,6,(t.n.position-h.position+Vector3(.01,0,0)).normalized(),true,7.0)])
 list=list.filter(func(e):return e[0].distance_to(h.position)<26)
 list.sort_custom(func(a,b):return a[0].distance_to(h.position)<b[0].distance_to(h.position))
 h.fx.impact(h.position,7.5)
 smash.burst(h.position,9.0,Vector3.ZERO)
 if list:moments.moment(list[0][0],9.0,"face")
 h.shake=1.8
 sfx.play("boom",.8,3)
 sfx.play("blast",.6,2)
 controls.vibrate()
 var from=h.position+Vector3.UP*1.4
 for i in list.size():
  var at=list[i][0]
  if h.origin==0: # a fork from the sky, then on to the next one
   h.fx.bolt(at+Vector3(randf_range(-2,2),13,randf_range(-2,2)),at,true)
   h.fx.bolt(from,at,true)
   from=at
  else:for s in ["L","R"]:h.fx.bolt(h.visual.hand(s),at+Vector3(randf_range(-.3,.3),randf_range(-.3,.3),0),false)
  h.fx.impact(at,2.0)
  landed(at,"Super")
  list[i][1].call()

var impact_id=0
func landed(_at,_move):
 if combo_time<=0:combo_moves.clear()
 if _move not in combo_moves:combo_moves.append(_move)
 hero.combat.confirm(_move)
 var heavy=_move in hero.combat.HEAVY or _move in ["Blast","Parry","Throw","Slam","Super","Sweep"]
 var effects=hero.controls.cfg.get("effects",true)
 if effects:visor.contact(hero.camera,_at)
 combo=combo+1 if combo_time>0 else 1
 combo_time=2.4
 controls.vibrate()
 if effects:hero.shake=1.0 if heavy else .55
 sfx.play("heavy" if heavy else "hit")
 if heavy or combo%4==3:moments.moment(_at,{"Throw":6.0,"Slam":6.0,"Sweep":6.0,"Counter":5.0,"Parry":5.0,"Launcher":4.0}.get(_move,2.0+minf(combo,10)*.2),["side","back","side","face"][combo%4])
 if _move!="Super":charge({"Parry":10.0,"Counter":9.0,"Throw":8.0,"Slam":8.0,"Sweep":5.0}.get(_move,4.0 if heavy else 2.0)*(1.0+.05*mini(combo,10)))
 if _move=="Parry":sfx.play("combo",1.42,-3)
 elif combo>=2:sfx.play("combo",1.0+minf(combo,12)*.06,-6)
 if effects:
  Engine.time_scale=.12
  # Timers use game time. Never let an older impact end a newer hit-stop early.
  impact_id+=1
  var id=impact_id
  get_tree().create_timer(.011 if heavy else .008).timeout.connect(func():
   if id==impact_id:Engine.time_scale=1.0)
 if combo>=2:
  combo_label.text="%d"%combo
  combo_label.scale=Vector2.ONE*1.45
  combo_label.show()
  combo_sub.text="HIT COMBO" if combo<5 else ("ON FIRE!" if combo<10 else "UNSTOPPABLE!")
  if combo_moves.size()>=3:combo_sub.text="STYLE / VARIETY"
  if _move in hero.combat.HEAVY:combo_sub.text={"Spin":"SPIN KICK","Axe":"AXE KICK"}.get(_move,_move.to_upper())
  combo_sub.show()

# Every finished call goes to the grading desk (grade.gd). XP fills your level: every 300 is a power to spend.
func reward(headline,seconds,called=false,lost=0):
 grade.call_over(headline,seconds,called,lost)
 gain_xp(200 if grade.score>=9.9 else (150 if grade.score>=9.2 else (110 if grade.score>=8 else 70)))

func gain_xp(xp):
 var had=int(profile.data.get("xp",0))/300
 profile.data.xp=int(profile.data.get("xp",0))+xp
 if int(profile.data.xp)/300>had:notify("LEVEL UP!  A new power point is waiting in your hero file.")

func tick_combo(dt):
 sfx.heat=clampf((combo-2)/10.0,0,1) if combo_time>0 else 0.0
 trick_rest-=dt
 if trick_rest<=0:trick_worth=8.0
 combo_time-=dt
 if hero.hp<last_hp:
  combo_time=0
  sfx.play("hit",.7,-2)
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

func update_hud(goal,prompt,point,show_pin):
 var dt=get_physics_process_delta_time()
 # Keep health visible after taking damage or crossing into another district.
 var key=str(hero.hp)
 if key!=seen_hud:
  seen_hud=key
  hud_time=5.0
 hud_time-=dt
 hint_time-=dt
 if controls.pad!=last_pad:
  last_pad=controls.pad
  hint_time=10.0
 hints.modulate.a=move_toward(hints.modulate.a,1.0 if hint_time>0 else 0.0,dt*2)
 if touch_buttons.has("descend"):
  touch_buttons.descend.visible=not hero.civilian
  var low="DOWN" if hero.flying else ("LET GO" if hero.climbing else ("STAND" if hero.crouched else "CROUCH"))
  if touch_buttons.descend.caption!=low:
   touch_buttons.descend.caption=low
   touch_buttons.descend.queue_redraw()
  touch_buttons.use.visible=prompt!=""
  # Only what the moment needs: no guard on a quiet street, no sprint in the middle of a brawl.
  var hero_time=not hero.civilian
  touch_buttons.guard.visible=hero_time and (crime or city.events.active!="" or smash.brawling() or hero.brawl_time>0)
  touch_buttons.boost.visible=hero.flying or not smash.brawling()
  for b in ["strike","blast","fly"]:touch_buttons[b].visible=hero_time
 var area="UNIVERSITY LAB" if chapter.lab_active else (city.inside.PLACES[city.inside.place][0] if city.inside.place!="" else block.districts.zone(hero.position))
 if area!=zone_name:
  hud_time=4
  zone_name=area
 controls.use_on_fly(prompt!="" and not hero.flying)
 visor.update_state(self,goal,point,show_pin,dt)
 var lock_at=hero.lock+Vector3.UP*(1.1 if hero.lock.y<.5 else 0.0) # chest of people, center of drones
 reticle.visible=hero.lock_time>0 and not hero.camera.is_position_behind(lock_at)
 if reticle.visible:
  reticle.position=hero.camera.unproject_position(lock_at)-reticle.size/2
  reticle.rotation=0.0
  reticle.scale=Vector2.ONE*(1.0+.12*sin(hero.clock*8))
  reticle.pivot_offset=reticle.size/2
 voice_time-=dt
 speech.visible=voice_time>0
 toast.visible=message.text!="" and visor.boss==""
 toast.size=Vector2(548,18+message.get_line_count()*23)
 toast.position=Vector2(screen().x/2-241,16)
 pill.visible=prompt!=""
 pill_text.text=prompt
 pill_glyph.text="USE" if touch_ui.get_child_count()>0 and controls.pad<0 else controls.hint("use")
 pill.size.x=pill_text.get_minimum_size().x+90
 pill.position.x=screen().x/2-pill.size.x/2
 if touch_buttons.has("use"):touch_buttons.use.set_lit(prompt!="")

# action: [caption, position, radius, accent]. Thumb arc around STRIKE; system buttons top right.
const TOUCH={"jump":["JUMP",Vector2(956,592),36,"59e9ff"],"strike":["STRIKE",Vector2(1068,556),50,"ffd24a"],
 "blast":["BLAST",Vector2(966,490),32,"59e9ff"],"dash":["DODGE",Vector2(1078,452),29,"b9c8e6"],
 "guard":["GUARD",Vector2(864,604),28,"b9c8e6"],"fly":["FLY",Vector2(1090,356),27,"59e9ff"],
 "descend":["DOWN",Vector2(1004,394),25,"b9c8e6"],"boost":["BOOST",Vector2(870,512),27,"ff8a3d"],
 "use":["USE",Vector2(900,412),32,"63ff9b"],"super":["SUPER",Vector2(1090,268),30,"ffd24a"],"phone":["PHONE",Vector2(1048,40),23,"b9c8e6"],"pause":["II",Vector2(1108,40),23,"b9c8e6"]}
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
 legend.hide()
 var actions=["strike","guard","blast","dash","boost","jump","fly","descend","use"]
 for i in actions.size():
  var action=actions[i]
  var t=TOUCH[action]
  var icon=preload("res://touch_button.gd").new()
  legend.add_child(icon)
  # Display only. Do not register another action or touch shape.
  icon.symbol=action
  icon.radius=16
  icon.accent=Color(t[3])
  icon.position=Vector2(56+(i%3)*149,310+(i/3)*43)
  label(legend,icon.position+Vector2(26,-12),16).text=action.capitalize()
 rise_label=touch_buttons.jump
 flight_label=touch_buttons.fly


func on_button(p):
 for b in touch_buttons.values():
  if b.visible and p.distance_to(b.position)<b.radius+12:return true
 return false

func set_touch_boost(enabled):
 controls.touch_boost=enabled
 if touch_buttons.has("boost"):touch_buttons.boost.set_lit(enabled)

func subtitle(who,line,duration=3.6,rank=2):
 if voice_time>0 and rank<voice_rank:return
 if voice_time>0 and rank==0:return
 voice_rank=rank
 voice_time=duration
 spoken.text=who.to_upper()+"    "+line
 sfx.speak(who,line)
 spoken.add_theme_font_size_override("font_size",15 if spoken.text.length()>88 else 17)

func notify(text):
 sfx.play("alert",1.0,-4)
 if text.get_slice("   /   ",0) in ["Jordan","Courier","Flashpoint","Driver"]:
  subtitle(text.get_slice("   /   ",0),text.get_slice("   /   ",1),4.2)
  return
 message.text=text
 timer=4.2

func refresh_touch():
 for item in touch_ui.get_children():
  if item is TouchScreenButton:
   item.visible=item.action=="" or not hero.civilian or item.action in ["use","phone","pause","boost","jump"]

var spot=Vector3.ZERO # last place he stood outdoors: Continue puts him back there
var autosave=20.0
func save():
 # The opening keeps its own bookmark (chapter_one.gd), so half a prologue never replaces a real checkpoint.
 if chapter.active or chapter.cold:return
 city.data.opening=""
 if spot!=Vector3.ZERO:city.data.spot=[spot.x,spot.y,spot.z]
 profile.data.city=city.data
 if incident:
  profile.data.origin=hero.origin
  profile.data.streetwear=hero.civilian
  profile.data.incident=incident.info.duplicate(true)
  if incident.info.closed and wallet==0:
   wallet=1
   if not profile.data.get("patrol_rewarded",false): # replays don't farm rep/XP
    profile.data.patrol_rewarded=true
    profile.data.rep+=1
    reward("DRONES DOWN!",hero.clock,incident.info.reported)
 if not profile.write(): notify("Checkpoint unavailable. "+profile.error)

# Which scene of the opening to come back to.
func bookmark(where):
 city.data.opening=where
 profile.data.origin=chapter.origin
 profile.data.city=city.data
 profile.write()

func resume():
 var origin=int(profile.data.origin)
 match str(city.data.opening):
  "fight":chapter.cold_open(origin)
  "home":chapter.begin(origin)
  "lab":
   chapter.begin(origin)
   chapter.open_lab()
  _:start(origin,true)

func keep_place(dt):
 if hero.is_on_floor() and hero.act.is_empty() and city.inside.place=="" and hero.bounds==Vector3.ZERO:spot=hero.position
 autosave-=dt
 if autosave<=0 and profile.error=="":
  autosave=20.0
  save()

# Closing the tab or switching apps must not cost anybody their progress.
func _notification(what):
 if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST] and is_node_ready() and incident and page=="" and profile.error=="":save()

func leave_interior():
 if city.inside.place=="":return
 city.inside.close()
 city.street(true)
 hero.collision_mask=5
 hero.bounds=Vector3.ZERO
 hero.arm.spring_length=4.35

func start(origin,resume=false):
 if chapter.active:chapter.cleanup()
 story.ink.hide()
 leave_interior()
 city.events.clear()
 campaign.load_book()
 campaign.stage(false)
 city.hero_network.reset_dispatch()
 voice_time=0
 timer=0
 message.text=""
 block.tidy()
 loot.clear()
 if incident:
  hero.attack.disconnect(incident.hit)
  incident.queue_free()
 last_origin=origin
 hero.origin=origin
 hero.change_outfit(profile.data.get("streetwear",false) if resume else street_start)
 hero.reset()
 var last=city.data.spot
 spot=Vector3.ZERO
 if resume and last.size()==3:
  var at=Vector3(last[0],last[1],last[2])
  if not hero.ray(at+Vector3.UP,at+Vector3.DOWN*2).is_empty(): # still solid ground there
   hero.position=at+Vector3.UP*.05
   hero.reset_physics_interpolation()
 super_meter=0
 smash.reset()
 moments.clear()
 extras.reset()
 life.reset()
 city.events.help.reset()
 hero.camera.make_current()
 refresh_touch()
 incident=preload("res://incident.gd").new()
 add_child(incident)
 incident.setup(block,hero,profile.data.incident if resume else {})
 incident.notice.connect(notify)
 incident.landed.connect(landed)
 incident.destroyed.connect(func(at):
  sfx.play("boom")
  if incident.info.hp.max()<=0:
   moments.finisher(at)
   moments.print_page("STOLEN FROM A COURIER","Westbrook, "+city.time_text())
  if hero.controls.cfg.get("effects",true):
   hero.shake=1.12
   if hero.combat.move in hero.combat.HEAVY:hero.finish_punch=.32)
 combo=0
 combo_time=0.0
 combo_moves.clear()
 hud_time=6.0
 hint_time=12.0
 incident.checkpoint.connect(save)
 wallet=int(incident.info.closed)
 menu("")
 earpiece.reset()
 link.reset()
 if not resume and not chapter.cold:earpiece.say("drones")
 if not testing and not profile.data.get("tutorial_done",false):tutorial.begin()
 save()

# New games open with a playable civilian chapter; tests retain direct patrol entry.
# ---------- who are you when the mask is off ----------
const NAMES_FIRST=["Eli","Marcus","Dez","Andre","Jace","Malik","Nico","Remy","Quinn","Sam","Avery","Theo"]
const NAMES_LAST=["Brooks","Reed","Carter","Cole","Holloway","Vance","Okoye","Lane","Mercer","Banks","Ellis","Hayes"]
var typing=preload("res://name_pad.gd").new()
func called(whole=true):
 var n=str(city.data.get("name",""))
 if n=="":n="Eli Brooks"
 return n if whole else n.get_slice(" ",0)

func name_menu(after,pick=[]):
 if pick.is_empty():
  for i in 5:pick.append(NAMES_FIRST[randi()%NAMES_FIRST.size()]+" "+NAMES_LAST[randi()%NAMES_LAST.size()])
  pick[0]="Eli Brooks"
 if page!="phone" and page!="city":skin="pause"
 dialog("YOUR NAME",["Who you are with the mask off. You can change it later in your hero file."],pick+["More names","Type my own"],func(i,a):
  if a=="More names":
   var fresh=[]
   while fresh.size()<5:
    var n=NAMES_FIRST[randi()%NAMES_FIRST.size()]+" "+NAMES_LAST[randi()%NAMES_LAST.size()]
    if n not in fresh:fresh.append(n)
   name_menu(after,fresh)
  elif a=="Type my own":type_name(after)
  else:
   city.data.name=a
   save()
   after.call())

func type_name(after):
 page="typing"
 reading.hide()
 for r in rows:r.text=""
 for i in icons:i.hide()
 title.text="YOUR NAME"
 footer.text=""
 sel_bar.hide()
 if typing.get_parent()==null:
  panel.add_child(typing)
  typing.position=Vector2(36,116)
 typing.open(func(t):
  if t=="":
   name_menu(after)
   return
  city.data.name=t
  save()
  after.call())

func intro(origin):
 if profile.error!="":profile.discard_broken()
 if testing:start(origin)
 else:chapter.cold_open(origin)

func play_origin(origin,scene="origin"):
 page="cutscene"
 panel.hide()
 hud_layer.hide()
 touch_ui.hide()
 cutscene.play(origin,scene)

func menu(next):
 if (chapter.active or chapter.cold) and next=="phone":
  chapter.phone()
  return
 if (chapter.active or chapter.cold) and next=="pause":
  chapter.pause_menu()
  return
 resume_wait=2
 page=next
 if moments.viewing:
  moments.viewing=null
  moments.queue_redraw()
 waiting=""
 index=0
 options=[]
 panel.visible=page!=""
 talk.hide()
 touch_ui.visible=not panel.visible and controls.pad<0
 hud_layer.visible=not panel.visible
 hints.visible=touch_ui.get_child_count()==0 or controls.pad>=0
 if page!="city":skin="phone" if page in ["phone","messages"] else ("talk" if page=="" else "pause")
 dress_panel()
 controls.touch=Vector2.ZERO
 set_touch_boost(false)
 controls.mouse_strike=false
 hero.camera_lag=Vector2.ZERO
 if stick_ui:stick_ui.place(Vector2.ZERO,Vector2.ZERO,false)
 finger=null
 camera_finger=null
 controls.look=Vector2.ZERO
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if page=="" and touch_ui.get_child_count()==0 else Input.MOUSE_MODE_VISIBLE
 match page:
  "select":
   title.text=""
   hero.position=front.ROOF
   block.daylight(1158.0) # the city sits at sunset behind the logo
   hero.visual.reset_pose()
   hero.visual.rotation.y=PI-.26
   hero.fx.clear()
   hero.shield.hide()
   portrait.make_current()
   options=["▶  PLAY   Powered Human","▶  PLAY   Armored Hero","Starting outfit","Settings"]
   if profile.data.origin>=0:options.push_front("▶  CONTINUE")
  "pause":
   title.text="PAUSED"
   options=["Resume","Settings","Save and return to title"]
   if hero.origin==1 and not hero.civilian:
    options.append("Close helmet" if hero.visual.helmet_open else "Retract helmet")
  "phone":
   title.text="CITYWATCH"
   options=[] if incident.info.closed else ["Medics dispatched" if incident.info.reported else "Report theft + request medics"]
   if city.events.active!="":options.append("Leave the story here" if city.events.active=="story" else "Report filed" if city.events.reported else "Report: "+city.events.alert_short())
   if not hero.civilian:options.append("Call Jordan")
   options+=["Messages   /   Jordan","Bag   /   $%d"%city.data.money,"Hero file","Westbrook News","HeroLink","Story journal","Back to patrol"]
  "city":
   options=dialog_opts
  "messages":
   title.text="MESSAGES   /   JORDAN"
   options=["Back to CityWatch"]
   dialog_lines=city.texts()
  "settings":
   title.text="SETTINGS"
   options=["Movement + targeting","Remap controls"]+SETTINGS+["Power effects","Difficulty","Back"]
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
 reading.hide()
 phone_bar.text=city.time_text()+"                                            5G   ▂▄▆█"
 legend.visible=page=="pause" and touch_buttons.size()>0
 var wide=0.0
 for line in title.text.split("\n"):wide=maxf(wide,visor.HEAD.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,27).x)
 title.add_theme_font_size_override("font_size",int(27*minf(1,366/maxf(1,wide))))
 for i in rows.size():
  var l=rows[i]
  l.text=""
  l.modulate=Color("2a4a94") if skin=="phone" else Color("c4d5ef")
  l.position.x=36
  l.add_theme_font_size_override("font_size",17)
  if i>=options.size():continue
  var a=options[i]
  var suffix=""
  if a=="Power effects":suffix="    ON" if profile.data.get("effects",true) else "    OFF"
  if a=="Difficulty":suffix="    "+DIFFICULTY[int(profile.data.get("difficulty",1))].to_upper()
  if a=="Starting outfit":suffix="    Civilian" if street_start else "    Hero"
  if page=="assist" and a in FLAGS: suffix="    ON" if profile.data.assists.get(a,true) else "    OFF"
  if page=="settings" and a in SETTINGS:suffix="    %.2f"%profile.data[a]
  if page in ["bind","more"] and a in controls.bindings:suffix="    "+controls.hint(a)
  l.text=NAMES.get(a,a.capitalize() if page=="assist" and a in FLAGS else a)+suffix
  l.add_theme_font_size_override("font_size",17 if l.text.length()>38 else (24 if a.begins_with("▶") else 19))
  l.modulate=Color("090f22") if index==i else Color.WHITE
  if skin=="phone":
   l.modulate=Color.WHITE if index==i else Color("10131f")
   l.position.x=74
   icons[i].show()
   icons[i].get_child(0).text=l.text.left(1)
  l.add_theme_constant_override("outline_size",0)
 sel_bar.visible=index<options.size()
 sel_bar.position.y=104+index*40
 footer.text="Tap an option to choose" if touch_ui.get_child_count()>0 and controls.pad<0 else ("%s  Confirm        %s  Back        Stick / D-pad  Choose"%(["Cross","Circle"] if controls.ps else ["A","B"]) if controls.pad>=0 else "W S / Arrows  Choose        Enter / E  Confirm        Esc  Back")
 if page=="select":
  var selected=options[index]
  if selected.contains("PLAY"):
   last_origin=int(selected.contains("Armored"))
  var preview=last_origin
  if selected=="▶  CONTINUE":
   preview=hero.visual.CIVILIAN if profile.data.get("streetwear",false) else int(profile.data.origin)
  elif street_start:
   preview=hero.visual.CIVILIAN
  hero.visual.equip(preview)
  hero.visual.rotation.y=PI-.26
  rows[5].text=profile.error if profile.error!="" or OS.is_userfs_persistent() else "This page can't keep saves after you close it."
  footer.text=footer.text.get_slice("        Esc",0).get_slice("        %s  Back"%("Circle" if controls.ps else "B"),0)
 if page=="phone":
  rows[8].text=city.time_text()+"    /    %s    /    LEVEL %d"%["NO LIST, JUST A HERO" if grade.unplugged() else "#%d ON THE LIST"%grade.place(),1+int(profile.data.get("xp",0))/300]
  rows[9].text=zone_name
 if page=="messages" or page=="city":
  reading.position.y=116+options.size()*40
  reading.text=("\n" if dialog_lines.size()>3 or options.size()>5 else "\n\n").join(dialog_lines)
  reading.add_theme_font_size_override("font_size",15 if options.size()>5 else 17)
  reading.show()
  while reading.get_minimum_size().y+reading.position.y>520 and reading.get_theme_font_size("font_size")>13:
   reading.add_theme_font_size_override("font_size",reading.get_theme_font_size("font_size")-1)
 if page=="pause" and legend.visible:
  rows[8].text="Tap Boost to toggle. Hold Jump to rise."
  rows[9].text="Parry blue, release, then Strike."
 elif page=="pause":
  rows[5].text="Guard on blue, release, then Strike."
  rows[6].text="Strike ×3 launches. Strike + Blast pulses."
  rows[7].text="Jump into a wall to stick. Crawl any way you like."
  rows[8].text=controls.hint("descend")+"   Descend"
  for i in range(5,9):rows[i].modulate=Color("cfe0ff")
 if page=="done":
  rows[4].text="WESTBROOK NEWS    /    Theft stopped"
  rows[5].text="Medics have taken over at the crossing."
  rows[7].text="Jordan   /   Dinner’s cold. You did good."

func confirm():
 if talk.visible:talk.press()
 else:choose()

func choose():
 var a=options[index]
 match page:
  "select":
   if a=="Settings":menu("settings")
   elif a=="Starting outfit":
    street_start=not street_start
    draw_menu()
   elif a=="▶  CONTINUE":resume()
   else:intro(int(a.contains("Armored")))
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
   if index==0 and not incident.info.closed:
    incident.report()
    menu("")
   elif a.begins_with("Report"):
    city.events.report()
    menu("")
   elif a=="Call Jordan":link.call_him()
   elif a.begins_with("Messages"):menu("messages")
   elif a.begins_with("Bag"):city.bag_menu()
   elif a=="Westbrook News":city.incident_archive()
   elif a=="Hero file":gear.menu()
   elif a=="HeroLink":city.hero_link()
   elif a=="Story journal":campaign.journal()
   elif a=="Leave the story here":
    city.events.clear()
    city.events.cool=20.0
    campaign.stage(false)
    menu("")
    notify("Your page is marked. Gold marker when you want it.")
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
   elif a=="Difficulty":
    profile.data.difficulty=(int(profile.data.get("difficulty",1))+1)%3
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
 if skin=="talk":
  panel.hide()
  dim.hide()
  talk.open()
  talk.show()

var dialog_opts=[]

# Real buttons in hand: hide the thumb controls. Any touch brings them back.
func show_touch():
 if touch_ui.get_child_count()==0:return
 touch_ui.visible=page=="" and controls.pad<0
 hints.visible=controls.pad>=0

# Phone = light handset on the right. Pause and settings = dark comic panel over a dimmed street.
func dress_panel():
 var phone=skin=="phone"
 var st=panel.get_theme_stylebox("panel")
 st.bg_color=Color("f2f5ff" if phone else "0b1330f4")
 st.border_color=Color("05081a")
 st.set_border_width_all(13 if phone else 3)
 if not phone:st.border_width_left=10
 st.set_corner_radius_all(52 if phone else 6)
 panel.size=Vector2(444 if phone else 512,568)
 panel.position=Vector2(screen().x-panel.size.x-64 if phone else 48.0,40+(screen().y-648)*.5)
 var drawn=not phone and (page=="select" or page in front.MENUS) # front.gd paints behind these
 if drawn:
  st.bg_color=Color.TRANSPARENT
  st.set_border_width_all(0)
  if page=="select":panel.position=Vector2(14,screen().y-442)
 st.shadow_size=0 if drawn else 10
 for n in deco:n.visible=not phone and not drawn
 for n in icons:n.hide()
 phone_bar.visible=phone
 title.position=Vector2(40,48) if phone else Vector2(32,20)
 title.add_theme_color_override("font_color",Color("10131f" if phone else "63efff"))
 title.add_theme_constant_override("outline_size",0 if phone else 4)
 sel_bar.get_theme_stylebox("panel").bg_color=Color("2f7bff" if phone else "ffda45")
 sel_bar.get_theme_stylebox("panel").skew.x=0.0 if phone else .21
 sel_bar.get_theme_stylebox("panel").set_corner_radius_all(12 if phone else 1)
 sel_bar.size.x=404 if phone else 458
 sel_bar.position.x=20 if phone else 28
 reading.add_theme_color_override("font_color",Color("2a3350" if phone else "cfe0ff"))
 reading.position.x=40 if phone else 36
 reading.size.x=364 if phone else 438
 footer.position=Vector2(40 if phone else 32,404 if page=="select" else 528)
 footer.add_theme_color_override("font_color",Color("6b7898" if phone else "a8bcdf"))
 dim.visible=page=="city" and skin=="pause"
var zone_name=""
func change_outfit(private=false):
 set_touch_boost(false)
 hero.change_outfit(not hero.civilian)
 refresh_touch()
 save()
 notify("Streetwear equipped" if hero.civilian else "Suit equipped")
 city.on_outfit_change(private)

func back():
 if page=="door" or cutscene.asking:return
 if page in ["bind","more","assist"]:menu("settings")
 elif page=="settings":menu("pause" if incident and not from_title else "select")
 elif page=="messages":menu("phone")
 elif page=="city":menu("" if incident else "select") # naming yourself from the title screen
 elif page!="select":menu("")

var from_title=true
func _input(e):
 if not is_node_ready():return
 controls.detect(e)
 show_touch()
 if page in ["grade","cover"]:
  if e.is_pressed() and not e.is_echo() and (e is InputEventKey or e is InputEventJoypadButton or e is InputEventScreenTouch or (e is InputEventMouseButton and e.device!=InputEvent.DEVICE_ID_EMULATION)) and grade.t>1.2:grade.done()
  return
 if page=="wardrobe":
  wardrobe.input(e)
  return
 if page=="photo":
  photo.input(e)
  return
 if page=="derby":
  derby.input(e)
  return
 if page=="typing":
  typing.input(e)
  return
 if page=="cutscene":
  if e is InputEventKey or e is InputEventJoypadButton or e is InputEventScreenTouch or (e is InputEventMouseButton and e.device!=InputEvent.DEVICE_ID_EMULATION):
   if not e.is_pressed():cutscene.held=false
   elif not e.is_echo():cutscene.press()
  return
 if page=="select":from_title=true
 if page=="":from_title=false
 if page=="" and e is InputEventMouseButton and e.device!=InputEvent.DEVICE_ID_EMULATION and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
  controls.mouse_strike=true
 if e is InputEventScreenTouch and page=="":
  var p=e.position
  if e.pressed and finger==null and p.x<screen().x*.44:
   finger=e.index
   anchor=p
   if stick_ui:stick_ui.place(p,Vector2.ZERO,true)
  elif e.pressed and camera_finger==null and p.y>80 and not on_button(p) and (touch_buttons.size()>0 or p.x<805 or p.y<310):
   camera_finger=e.index
   camera_at=p
  elif not e.pressed and camera_finger==e.index:camera_finger=null
  elif not e.pressed and finger==e.index:
   finger=null
   controls.touch=Vector2.ZERO
   if stick_ui:stick_ui.place(anchor,controls.touch,false)
 if e is InputEventScreenDrag and page=="":
  if e.index==finger:
   var offset=e.position-anchor
   if offset.length()>82: # the stick base trails the thumb, so reversing direction is instant
    anchor=e.position-offset.normalized()*82
    offset=e.position-anchor
   var amount=smoothstep(6,82,offset.length())
   controls.touch=offset.normalized()*amount
   if stick_ui:stick_ui.place(anchor,controls.touch,true)
  elif e.index==camera_finger:
   # Not e.relative: the web build measures it from whichever finger moved last, which yanked the view toward the stick.
   controls.look+=(e.position-camera_at)*Vector2(1.45,1.05)
   camera_at=e.position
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
  if talk.visible:
   talk.press(e.position)
   return
  if p.x>0 and p.x<panel.size.x and p.y>=105 and p.y<105+options.size()*40:
   index=int((p.y-105)/40)
   choose()
  return
 var key=e is InputEventKey and e.pressed and not e.echo
 if key and e.physical_keycode in [KEY_W,KEY_S]:
  index=wrapi(index+(1 if e.physical_keycode==KEY_S else -1),0,options.size())
  draw_menu()
 elif key and e.physical_keycode==KEY_E:confirm()
 elif (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B) or e.is_action_pressed("ui_cancel") or e.is_action_pressed("pause") or e.is_action_pressed("phone"):back()
 elif e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):confirm()
 elif e.is_action_pressed("ui_down") or e.is_action_pressed("ui_up"):
  index=wrapi(index+(1 if e.is_action_pressed("ui_down") else -1),0,options.size())
  draw_menu()

# Pressing Use on a doorway walks through it. Everything else happens on the spot.
func use_city():
 var inside=city.inside
 if city.action.begins_with("enter:"):
  var id=city.action.get_slice(":",1)
  if id=="corner" and city.events.active=="robbery" and city.events.stage<2:return city.use()
  var point=inside.door_point(id)
  var out=Vector3(-signf(point.x),0,0)
  door.hang(point-out*.28,out)
  hero.position=Vector3(point.x+out.x*.75,hero.position.y,point.z)
  door.frame()
  door.begin(-out,city.use)
  return true
 if city.action=="exit":
  door.begin(Vector3(0,0,1),city.use)
  return true
 return city.use()

func _physics_process(dt):
 if page=="door":
  door.tick(dt)
  return
 if page=="select":hero.visual.idle(dt)
 tutorial.box.visible=page==""
 if page!="": return
 if resume_wait>0:
  resume_wait-=1
  return
 hero.carrying=block.carried!=null or city.events.hands_full()
 hero.hardness=[.5,1.0,1.6][int(profile.data.get("difficulty",1))]
 gear.tick(dt)
 if Input.is_action_just_pressed("super"):try_super()
 if touch_buttons.has("super"):touch_buttons.super.visible=super_meter>=100 and not hero.civilian
 hero.step(dt)
 if chapter.active:
  sfx.set_music(false,dt)
  sfx.set_speed(hero.velocity.length())
  chapter.tick(dt)
  return
 tutorial.tick(dt)
 if not chapter.cold:keep_place(dt)
 speed_lines.set_amount(smoothstep(30.0,50.0,Vector2(hero.velocity.x,hero.velocity.z).length()))
 speed_lines.set_pain(maxf(hero.hurt/.34,(1.0-hero.hp/35.0)*(.6+.4*sin(hero.clock*5))) if hero.hp<35 else hero.hurt/.34)
 sfx.set_speed(hero.velocity.length())
 sfx.set_music(not incident.info.closed or city.events.active!="",dt)
 if rise_label:
  var rise="RISE" if hero.flying else "JUMP"
  var fly="LAND" if hero.flying else "FLY"
  if rise!=rise_label.caption or fly!=flight_label.caption:
   rise_label.caption=rise
   flight_label.caption=fly
   rise_label.queue_redraw()
   flight_label.queue_redraw()
 city.tick(dt,incident.info.closed)
 weather.tick(dt)
 life.tick(dt)
 critters.tick(dt)
 scenes.tick(dt)
 story.tick(dt)
 campaign.tick(dt)
 tick_combo(dt)
 smash.tick(dt)
 extras.tick(dt)
 earpiece.tick(dt)
 link.tick(dt)
 var story_used=story.prompt()!="" and Input.is_action_just_pressed("use") and story.inspect()
 if not story_used and campaign.prompt()!="" and Input.is_action_just_pressed("use"):story_used=campaign.begin()
 var city_used=story_used or (city.prompt!="" and Input.is_action_just_pressed("use") and use_city())
 if page!="":return
 if not city_used and city.prompt=="" and life.prompt()!="" and Input.is_action_just_pressed("use"):
  city_used=true
  life.use()
 if not city_used and not hero.carrying and block.at_booth(hero) and Input.is_action_just_pressed("use"):change_outfit()
 ram()
 block.fly_car(dt,hero)
 loot.tick(dt)
 block.tick(dt,not incident.info.closed)
 var was=incident.info.closed
 incident.tick(dt)
 if chapter.cold:
  chapter.cold_tick(dt)
  if page!="":return
 if not was and incident.info.closed:
  campaign.first_night()
  return
 timer-=dt
 if timer<=0: message.text=""
 var goal=incident.objective()
 if incident.info.closed and city.events.active!="":goal="Take off" if chapter.cold and chapter.down() else city.events.objective()
 elif incident.info.closed and city.inside.place=="":goal="Patrol Westbrook   /   next call in %ds"%ceili(maxf(city.events.cool,1))
 if hero.civilian and incident.info.hp.max()>0:goal="Suit up at the booth"
 var car_prompt="" if city_used or city.events.hands_full() else block.lift(hero,not hero.civilian and not block.at_booth(hero) and (incident.info.rescued or hero.position.distance_to(incident.courier.position)>=3))
 if incident.info.closed and city.events.active=="" and story.tracking():goal=story.objective()
 elif campaign.tracking() and city.events.cool>0:goal=campaign.objective()
 car_prompt=car_prompt.trim_prefix("Use   /   ")
 if block.at_booth(hero) and not hero.carrying:car_prompt="Suit up" if hero.civilian else "Change into streetwear"
 if city.prompt!="":car_prompt=city.prompt
 if not incident.info.rescued and hero.position.distance_to(incident.courier.position)<3:car_prompt="Free the courier"
 if city.events.hands_full() and city.prompt=="":car_prompt=""
 if story.prompt()!="":car_prompt=story.prompt()
 elif campaign.prompt()!="":car_prompt=campaign.prompt()
 if car_prompt=="":car_prompt=life.prompt()
 var target=incident.courier.global_position+Vector3.UP*2.8
 if incident.info.hp.max()>0 and hero.position.distance_to(target)>15:target=Vector3(0,3,-13)
 var show_pin=not incident.info.closed and (not incident.info.rescued or incident.info.hp.max()>0)
 if incident.info.closed and city.events.active!="":
  target=city.events.marker()
  show_pin=true
 elif incident.info.closed and story.tracking():
  target=story.target()+Vector3.UP
  show_pin=true
 elif campaign.tracking():
  target=campaign.target()+Vector3.UP*3
  show_pin=true
 if city.inside.place!="":show_pin=false
 if incident.info.rescued and incident.info.hp.max()>0:
  target=incident.drones[0 if incident.info.hp[0]>0 else 1].position+Vector3.UP*1.3
 if goal.begins_with("Suit up") and city.inside.place=="":
  target=block.BOOTH+Vector3.UP*2.9
  show_pin=true
 if city.inside.place!="":goal=""
 if not incident.info.closed and incident.info.hp.max()==0 and incident.info.rescued:show_pin=false
 crime=city.inside.place=="" and (not incident.info.closed or city.events.active not in ["","story"] and not city.events.thanked())
 update_hud(goal,car_prompt,target,show_pin)
 if hero.at_edge and timer<=0:notify("Westbrook city limits. Nothing out there yet.")
 var c=controls
 if hero.civilian:
  hints.text="%s Jump    %s Sprint    %s Assist / change    %s Phone    %s Pause" % [c.hint("jump"),c.hint("boost"),c.hint("use"),c.hint("phone"),c.hint("pause")]
  return
 hints.text="%s Jump / rise    %s Flight    %s Crouch / down    %s Boost    %s Dodge    %s Strike    %s Blast    %s Guard    %s Assist    %s Phone    %s Pause" % [c.hint("jump"),c.hint("fly"),c.hint("descend"),c.hint("boost"),c.hint("dash"),c.hint("strike"),c.hint("blast"),c.hint("guard"),c.hint("use"),c.hint("phone"),c.hint("pause")]

static func lite():return OS.has_feature("web") or "--lite" in OS.get_cmdline_user_args()

# Browser/iPad budget: small things vanish with distance (a bin at 30 m, a car at 60, towers stay).
func lighten(node):
 for g in node.find_children("*","GeometryInstance3D",true,false):
  if hero.is_ancestor_of(g):continue
  var b=g.global_transform.basis
  var size=(g.get_aabb().size*b.get_scale()).length()
  g.visibility_range_end=clampf(size*9.0,30.0,220.0)
  g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func screen():return get_viewport().get_visible_rect().size

# Stretch aspect is "expand": layout is authored at 1152x648; bottom/right pieces follow the real edges.
func fit():
 var extra=screen()-Vector2(1152,648)
 dress_panel()
 for action in touch_buttons:
  var base=TOUCH[action][1]
  touch_buttons[action].position=base+Vector2(extra.x,extra.y if base.y>200 else 0.0)
 speech.position=Vector2(screen().x/2-260,544+extra.y)
 if stick_ui:
  stick_ui.rest=Vector2(136,508+extra.y)
  if not stick_ui.held:stick_ui.position=stick_ui.rest
 pill.position.y=476+extra.y
 hints.position.y=618+extra.y
 combo_label.position.x=880+extra.x
 combo_sub.position.x=880+extra.x
 cutscene.fit(screen())

# Metal meets anything at speed.
func crunch(car,at,speed):
 var d=at.distance_to(hero.position)
 if d>60:return
 smash.dent(car,at+Vector3.UP*.3,Vector3.UP)
 sfx.play("boom" if speed>9 else "thud",randf_range(.85,1.1),-d*.25)
 if speed<9:return
 hero.fx.impact(at,2.6)
 hero.shake=maxf(hero.shake,.9-d*.03)

# Hitting cars: your fist shoves one, a heavy hit sends it, a slam lifts everything close.
func hit_cars(kind):
 var list=[]
 var way=-hero.visual.global_basis.z
 var chest=hero.position+Vector3.UP
 if kind=="blast":
  way=-hero.pivot.global_basis.z
  var hit=hero.ray(chest,chest+way*24,5)
  if hit and smash.car_of(hit.collider):list=[[smash.car_of(hit.collider),way*6+Vector3.UP*2.4,hit.position]]
 else:
  var reach={"strike":1.3,"slam":4.5,"super":13.0}[kind]
  if kind=="strike" and foes().any(func(p):return p.distance_to(hero.position)<2.6):return
  for car in block.cars+block.parked+block.districts.kerbside+block.districts.ring.map(func(c):return c[0]):
   if not car.visible or car==block.carried or car.position.distance_to(hero.position)>reach+2.5:continue
   var at=car.nearest(chest)
   var gap=at-chest
   if gap.length()>reach or (kind=="strike" and gap.length()>.3 and gap.normalized().dot(way)<.3):continue
   var out=(car.position-hero.position)*Vector3(1,0,1)
   out=out.normalized()
   if kind=="strike":list.append([car,(way*8+Vector3.UP*4.5) if hero.combat.move in hero.combat.HEAVY else (way*2.6+Vector3.UP*.7),at])
   else:list.append([car,out*(9.0 if kind=="super" else 4.0)+Vector3.UP*(7.0 if kind=="super" else 4.0),at])
 for q in list:
  q[0].knock(q[1],q[2])
  if kind in ["strike","blast"]:
   smash.dent(q[0],q[2],-way)
   hero.fx.impact(q[2],1.1 if kind=="strike" else 1.6)
   hero.shake=maxf(hero.shake,.4)
   sfx.play("heavy",randf_range(.8,1),-2)

# Flying or sprinting straight into one.
func ram():
 for i in hero.get_slide_collision_count():
  var hit=hero.get_slide_collision(i)
  var car=smash.car_of(hit.get_collider())
  var speed=ram_v.dot(-hit.get_normal())
  if car==null or speed<11 or hero.civilian:continue
  car.knock(-hit.get_normal()*speed*.5+Vector3.UP*speed*.14,hit.get_position())
  crunch(car,hit.get_position(),speed)
 ram_v=hero.velocity
var ram_v=Vector3.ZERO
var loot=preload("res://loot.gd").new()

# A thrown car takes out drones, robbers and villains it reaches. Bystanders are never hurt.
func car_hit(car,v):
 var at=car.position
 smash.burst(at,2.6,v)
 if incident and not incident.info.closed:
  for i in incident.drones.size():
   if incident.info.hp[i]>0 and incident.drones[i].position.distance_to(at)<2.6:incident.damage(i,4)
 city.events.car_hit(at)

# He comes down like that, everyone standing there goes up.
func ground_slam():
 var ev=city.events
 var got=ev.gang!=null and ev.gang.area(hero.position,5.0,3)
 if ev.villain and ev.villain.position.distance_to(hero.position)<5 and ev.villain_hit("strike"):got=true
 if got:landed(hero.position+Vector3.UP*.8,"Slam")

func foes():
 var out=[]
 if incident and not incident.info.closed:
  for i in incident.drones.size():
   if incident.info.hp[i]>0:out.append(incident.drones[i].position)
 var ev=city.events
 if ev.active=="robbery" and ev.stage==0 and ev.robber:out.append(ev.robber.position)
 if ev.villain and not ev.untouchable:out.append(ev.villain.position)
 if ev.gang:out+=ev.gang.targets()
 if ev.job:out+=ev.job.foes()
 return out
