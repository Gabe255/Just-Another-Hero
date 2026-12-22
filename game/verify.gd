extends RefCounted
const GANG_KINDS=preload("res://gang.gd").KINDS

var g
var failures=0
func check(condition,title):
 print(("PASS " if condition else "FAIL ")+title)
 if not condition: failures+=1

func frames(n):
 for i in n: await g.get_tree().physics_frame

func tap(action):
 Input.action_press(action)
 await frames(2)
 Input.action_release(action)
 await frames(2)

func button(code):
 var e=InputEventJoypadButton.new()
 e.button_index=code
 e.pressed=true
 Input.parse_input_event(e)
 await frames(2)
 e=e.duplicate()
 e.pressed=false
 Input.parse_input_event(e)
 await frames(2)

func run(game):
 g=game
 await frames(3)
 await button(JOY_BUTTON_DPAD_DOWN)
 await button(JOY_BUTTON_A)
 check(g.page=="" and g.hero.origin==1,"synthetic pad selects Armored")
 if not g.incident:g.start(1)
 g.connection(0,false)
 check(g.page=="pause","disconnect pause")
 g.menu("")
 await frames(4)
 var h=g.hero
 await frames(5)
 await tap("jump")
 check(h.velocity.y>0,"jump")
 await tap("fly")
 check(h.flying,"flight toggle")
 Input.action_press("forward")
 Input.action_press("boost")
 await frames(18)
 check(h.velocity.z < -15,"boost in flight")
 var v=h.visual
 check(v.outfit==1 and v.rig.get_bone_count()==68 and v.ids.has("FaceMouth") and v.rig.get_bone_pose_scale(v.ids["Wing.L"]).x>.9,"armored rig deploys wings")
 g.menu("pause")
 g.index=3
 g.choose()
 await frames(43)
 check(v.rig.get_bone_pose_scale(v.ids["Helmet"]).x<.01 and v.rig.get_bone_pose_scale(v.ids["Wing.L"]).x>.9,"helmet animation independent of wings")
 Input.action_release("forward")
 Input.action_release("boost")
 h.position.y=-10
 await frames(2)
 check(h.position.distance_to(h.spawn)<1,"fall reset")
 await frames(10)
 Input.action_press("forward")
 var crossed=false
 for i in 78:
  await frames(1)
  if h.position.y>.7:crossed=true
 Input.action_release("forward")
 check(crossed and h.position.z<8,"automatic hurdle")
 await button(JOY_BUTTON_BACK)
 check(g.page=="phone","controller opens CityWatch")
 await button(JOY_BUTTON_A)
 check(g.incident.info.reported,"controller dispatch")
 g.menu("")
 await frames(4)
 h.position=Vector3(2,0,-16)
 h.velocity=Vector3.ZERO
 await tap("use")
 check(g.incident.info.rescued,"courier rescue before combat")
 var saved=preload("res://profile.gd").new()
 saved.path=g.profile.path
 check(saved.read() and saved.data.incident.rescued and saved.data.incident.reported,"save checkpoint")
 g.start(1,true)
 await frames(4)
 check(g.incident.info.rescued,"resume rescue")
 for i in 2:
  h.position=g.incident.drones[i].position+Vector3(0,-1,1.6)
  await tap("strike")
  await frames(12)
  await tap("strike")
  await frames(18)
 check(g.incident.info.hp.max()==0,"two melee takedowns")
 await frames(380)
 check(g.page=="done" and g.profile.data.rep==1,"medics close incident once")
 g.start(0)
 await frames(4)
 var dr=g.incident.drones[0]
 var home=dr.position
 dr.position=Vector3(0,1.6,8)
 h.position=Vector3(4.2,0.05,9)
 h.pivot.rotation.y=atan2(4.2,1.0)
 await tap("strike")
 await frames(24)
 check(g.incident.info.hp[0]==3 and Vector2(h.position.x,h.position.z-8).length()<2,"strike dashes in from 4 m and connects")
 dr.position=home
 await frames(30)
 h.position=Vector3(0,0,-5)
 for i in 8:
  await tap("blast")
  await frames(26)
 check(g.incident.info.hp.max()==0,"Powered ranged combat first")
 h.position=Vector3(2,0,-16)
 await tap("use")
 g.incident.report()
 await frames(430)
 check(g.page=="done" and g.profile.data.rep==1,"reverse order completed, replay gives no extra rep")
 g.start(0)
 await frames(8)
 Input.action_press("forward")
 await frames(269)
 Input.action_release("forward")
 check(h.position.z < -12,"cross both obstacles from spawn with movement input")
 h.invulnerable=0
 Input.action_press("guard")
 await frames(2)
 var health=h.hp
 h.hit(15)
 check(h.hp==health and h.parry>0,"guard and parry window")
 Input.action_release("guard")
 await frames(2)
 h.hit(15)
 check(h.hp==health-15,"unguarded hit")
 g.menu("assist")
 g.choose()
 check(saved.read() and not saved.data.assists["auto vault"],"individual assist persists")
 g.menu("")
 await frames(4)
 h.reset()
 await frames(8)
 check(not "swing" in g.controls.bindings and not h.has_method("attach"),"swinging removed from the ability roster")
 h.reset()
 h.position=Vector3(5,.1,14)
 for i in 6:g.block.cars[i].position.z=-(33-6*(i%3))*g.block.cars[i].lane # nobody drives under it on the way down
 await frames(9)
 await tap("use")
 await frames(40)
 check(g.block.carried!=null and g.block.carried.position.y>2,"lift parked car")
 await tap("use")
 check(g.block.carried==null,"lower parked car")
 await frames(40)
 check(g.block.thrown==null and absf(g.block.parked[1].position.y-.53)<.2,"car settles on the street (%s, %.1f m/s)"%[g.block.parked[1].position,g.block.parked[1].linear_velocity.length()])
 h.position=g.block.parked[1].position+Vector3(-2,-.4,0)
 await frames(3)
 await tap("use")
 h.pivot.rotation=Vector3(.1,0,0)
 var from=h.position
 await tap("strike")
 await frames(150)
 check(g.block.carried==null and g.block.thrown==null and g.block.parked[1].position.distance_to(from)>9,"strike throws the car")
 g.controls.use_on_fly(true)
 check(g.controls.hint("use")!=g.controls.hint("descend") and InputMap.action_get_events("use").size()==3,"face button talks while a prompt is up")
 g.controls.use_on_fly(false)
 g.dialog("JORDAN",["You: One.","Jordan: Two."],["Okay"],func(_i,_a):g.menu(""))
 check(g.talk.visible and not g.panel.visible and g.talk.who=="YOU","conversation uses the speech box")
 for i in 4:g.confirm()
 check(g.page=="" and not g.talk.visible,"speech box advances and closes without a pointless choice")
 h.position=Vector3(0,.05,24)
 h.velocity=Vector3.ZERO
 await frames(4)
 await tap("fly")
 Input.action_press("jump")
 await frames(35)
 check(h.position.y>4,"hold rise gains altitude")
 Input.action_release("jump")
 await tap("blast")
 check(h.visual.hand("R").z<h.position.z-.35,"blast extends rigged right hand")
 h.reset()
 h.position=g.block.BOOTH+Vector3(1.4,.05,-1.3)
 await frames(7)
 check(h.visual.outfit==0 and h.visual.rig.get_bone_count()==53 and h.visual.ids.has("MaskLenses"),"powered rig")
 await tap("use")
 check(h.civilian and h.visual.outfit==2 and h.visual.model.scene_file_path.ends_with("Civilian.glb"),"booth switches to civilian rig")
 await tap("fly")
 check(not h.flying and saved.read() and saved.data.streetwear,"streetwear saved and flight disabled")
 g.start(0,true)
 await frames(7)
 check(h.civilian and h.visual.outfit==2,"civilian checkpoint")
 h.position=g.block.BOOTH+Vector3(1.4,.05,-1.3)
 await frames(6)
 await tap("use")
 check(not h.civilian and h.visual.outfit==0,"restore hero form")
 g.menu("select")
 g.index=g.options.find("Starting outfit")
 g.choose()
 check(g.street_start and h.visual.outfit==2 and g.portrait.current,"streetwear preview")
 g.index=g.options.find("▶  PLAY   Armored Hero")
 g.choose()
 await frames(8)
 check(h.civilian and h.origin==1 and h.camera.current,"civilian start keeps selected hero and restores follow camera")
 h.position=g.block.BOOTH+Vector3(1.4,.05,-1.3)
 await frames(6)
 await tap("use")
 check(not h.civilian and h.visual.outfit==1,"booth restores armor")
 var previous=saved.data.duplicate(true)
 previous.erase("streetwear")
 var old_file=FileAccess.open(saved.path+".legacy",FileAccess.WRITE)
 old_file.store_string(JSON.stringify(previous))
 old_file.close()
 var legacy=saved.decode(saved.path+".legacy")
 check(legacy!=null and not legacy.streetwear,"pre-integration saves default to suited")
 await motion_checks()
 await city_checks()
 await intro_checks()
 await pose_checks()
 await hud_checks()
 await traversal_checks()
 var t=Time.get_ticks_usec()
 await frames(300)
 print("300 headless physics ticks wall ms ",(Time.get_ticks_usec()-t)/1000.0)
 var f=FileAccess.open(saved.path,FileAccess.WRITE)
 f.store_string('{"version":999}')
 f.close()
 check(saved.read() and saved.error!="" and not saved.write(),"unknown version retained and backup recovered")
 street_checks()
 print("FAILURES ",failures)
 g.get_tree().quit(int(failures>0))

func finger(id,point,down):
 var e=InputEventScreenTouch.new()
 e.index=id
 e.position=point
 e.pressed=down
 g._input(e)

func drag(id,point,delta):
 var e=InputEventScreenDrag.new()
 e.index=id
 e.position=point
 e.relative=delta
 g._input(e)

func motion_checks():
 g.profile.data.assists["auto vault"]=true
 g.street_start=false
 g.start(0)
 var h=g.hero
 await frames(10)
 g.controls.pad=-1
 g.show_touch()
 if g.stick_ui:
  var press=InputEventScreenTouch.new()
  press.position=g.touch_buttons.boost.position
  press.index=3
  for down in [true,false]:
   press.pressed=down
   g.get_viewport().push_input(press.duplicate(),true)
   await frames(1)
  check(g.controls.touch_boost and h.combat.move=="","tap boost stays active after release")
  g.menu("pause")
  g.menu("")
  await frames(5)
  check(not g.controls.touch_boost,"pause clears boost latch")
 finger(0,Vector2(126,502),true)
 drag(0,Vector2(126,500),Vector2(0,-2))
 check(g.controls.touch.is_zero_approx(),"touch dead zone rejects tremor")
 drag(0,Vector2(126,470),Vector2(0,-30))
 finger(1,g.touch_buttons.strike.position if g.touch_buttons.has("strike") else Vector2(952,590),true)
 drag(1,Vector2(700,240),Vector2(-180,-200))
 check(g.controls.look.is_zero_approx(),"button drag cannot hijack camera")
 finger(1,Vector2(700,240),false)
 finger(2,Vector2(680,310),true)
 drag(2,Vector2(730,310),Vector2(50,0))
 await frames(2)
 var first=h.pivot.rotation.y
 check(first<0 and first>-.2176 and h.visual.gait=="Walk","simultaneous walk and filtered camera")
 await frames(10)
 check(abs(h.pivot.rotation.y+.2175)<.001,"drag distance conserved")
 finger(2,Vector2(730,310),false)
 # iPad: negative finger ids, and the web build reports relative motion measured from the other finger.
 finger(-9,Vector2(700,300),true)
 drag(-9,Vector2(700,300),Vector2(574,-170))
 check(g.controls.look.is_zero_approx() and g.controls.touch.length()>.1,"a still camera finger never jumps toward the stick")
 finger(-9,Vector2(700,300),false)
 finger(0,Vector2(126,470),false)
 var mouse=InputEventMouseButton.new()
 mouse.device=InputEvent.DEVICE_ID_EMULATION
 mouse.pressed=true
 mouse.button_index=MOUSE_BUTTON_LEFT
 g._input(mouse)
 check(not g.controls.mouse_strike and g.controls.touch.is_zero_approx(),"touch release stops without ghost attack")
 h.reset()
 await frames(7)
 Input.action_press("forward")
 await frames(10)
 check(h.visual.gait=="Run","full input breaks into run")
 Input.action_press("boost")
 await frames(18)
 check(h.velocity.z< -13 and h.visual.gait in ["Boost","Jump"] and h.fx.mode=="lightning" and h.fx.count>0,"super speed with electric trails")
 var slowed=false
 var cleared=[false,false]
 for i in 60:
  await frames(1)
  for j in 2:
   if abs(h.position.z-(8-16*j))<.27 and h.position.y>[.8,1.28][j]:cleared[j]=true
  if h.velocity.z> -13:slowed=true
 check(cleared[0] and cleared[1] and not slowed,"boost clears both barrier heights without losing speed")
 Input.action_release("boost")
 Input.action_release("forward")
 h.reset()
 h.position=Vector3(0,2,14)
 h.velocity=Vector3.DOWN*15
 await frames(13)
 check(h.visual.gait=="Landing" and h.fx.pulses.size()==1,"hard stop produces superhero landing")
 await tap("jump")
 check(h.velocity.y>0 and h.landing==0,"jump cancels landing")
 g.start(0)
 await frames(10)
 h.position=Vector3(-3,0,-11.2)
 await tap("strike")
 await frames(3)
 check(h.combat.move=="Jab" and g.incident.info.hp[0]==3,"jab connects exactly once")
 await tap("strike")
 await frames(11)
 check(h.combat.move=="Cross" and g.incident.info.hp[0]==2,"buffered cross connects with other hand")
 await tap("strike")
 await frames(19)
 check(h.combat.move=="Launcher" and g.incident.info.hp[0]==0,"third strike finishes drone")
 await frames(44)
 await tap("strike")
 check(h.combat.move=="Backfist" and h.combat.chain==1,"combo window expires and the next one opens differently")
 await frames(17)
 Input.action_press("strike")
 await frames(2)
 Input.action_release("strike")
 await tap("dash")
 check(h.combat.move=="" and h.visual.gait=="Dodge" and h.invulnerable>0,"dodge cancels attack before contact")
 g.start(1)
 await frames(10)
 await tap("fly")
 await frames(30)
 check(h.fx.mode=="thrusters" and h.fx.count>=6 and h.visual.wing_time>.95,"hover with wing and jet effects")
 g.menu("settings")
 g.index=g.options.find("Power effects")
 g.choose()
 g.menu("")
 await frames(5)
 check(h.fx.count==0 and h.flying,"disable power effects independently")
 g.menu("settings")
 g.index=g.options.find("Power effects")
 g.choose()
 g.menu("")
 await frames(6)
 check(h.fx.mode=="thrusters","re-enable effects during flight")
 await tap("fly")
 h.velocity.y=-4
 Input.action_press("jump")
 await frames(3)
 check(h.state=="Glide" and h.visual.wing_time>.9,"glide keeps wings extended")
 Input.action_release("jump")
 h.reset()
 await frames(6)
 Input.action_press("forward")
 Input.action_press("boost")
 var passed=true
 for i in 90:
  await frames(1)
  if i>22 and h.velocity.z> -13:passed=false
 check(passed and h.position.z< -9,"armor clears both obstacles under boost")
 Input.action_release("forward")
 Input.action_release("boost")
 h.reset()

func street_checks():
 var block=g.block
 block.walkers=[]
 block.hazard_z=999.0
 var street=block.district
 street.clock=11.1
 street.advance(0)
 for i in 6:
  var s=sign(block.cars[i].position.x)
  block.cars[i].position.z=-3-s*(5+6*(i%3))
 var start_x=street.train.position.x
 for i in 150:block.tick(1.0/60,true)
 var stopped=true
 var spaced=true
 for i in 6:
  var car=block.cars[i]
  if i%3==0:
   stopped=stopped and absf(absf(car.position.z+3)-4.35)<.01
  else:
   spaced=spaced and absf(car.position.z-block.cars[i-1].position.z)>=5.19
 check(stopped,"both lanes stop before the crossing on red")
 check(spaced,"queued cars preserve bumper clearance")
 check(absf(street.train.position.x-start_x-20)<.01,"elevated train moves during an incident")
 for i in 300:block.tick(1.0/60,true)
 check(block.cars[0].position.z < -5 and block.cars[3].position.z > -1,"traffic resumes on green during rescue")

func city_checks():
 var c=g.city
 var h=g.hero
 g.start(0)
 await frames(4)
 c.events.cool=1e9
 var dz=g.block.districts
 check(dz.zone(Vector3(0,0,0))=="WESTBROOK" and dz.zone(Vector3(-20,0,-80))=="CENTRAL DISTRICT" and dz.zone(Vector3(80,0,-80))=="THE STRIP" and dz.zone(Vector3(90,0,0))=="IRON HARBOR" and dz.zone(Vector3(90,0,90))=="BAYVIEW" and dz.zone(Vector3(0,0,90))=="EVERGREEN PARK" and dz.zone(Vector3(-80,0,40))=="UNIVERSITY DISTRICT","seven districts are mapped")
 var probe=PhysicsRayQueryParameters3D.create(Vector3(-82,30,82),Vector3(-82,-5,82))
 var hit=h.get_world_3d().direct_space_state.intersect_ray(probe)
 check(not hit.is_empty() and hit.position.y>-.1,"far districts have solid ground")
 h.position=Vector3(0,1,90)
 await frames(3)
 check(g.zone_name=="EVERGREEN PARK" and g.visor.area=="EVERGREEN PARK","HUD names the district")
 h.position=Vector3(0,1,22)
 await frames(3)
 check(c.crowd.size()>=16 and g.block.people.is_empty() and c.crowd.all(func(n):return n.visual.model.scene_file_path.ends_with("Civilian.glb") or n.visual.model.scene_file_path.begins_with("res://assets/street_npcs/Ped")),"box pedestrians replaced by rigged humanoids")
 var traits={}
 var looks={}
 for n in c.crowd:
  traits[n.traits]=true
  looks[str(n.visual.model.find_children("*","MeshInstance3D",true,false)[0].get_surface_override_material(0))]=true
 check(traits.size()>=4,"crowd personalities vary")
 var outer={}
 for resident in c.crowd:
  if not resident.has_meta("district_route") or resident.has_meta("way"):continue
  var entry=c.DISTRICT_ROUTES[int(resident.get_meta("district_route"))]
  outer[resident.home]=true
  check(dz.zone(resident.position)==resident.home,"resident stays in their assigned district")
  check(dz.zone(entry[2])==resident.home and dz.zone(entry[3])==resident.home,"district route endpoints are local")
  check(c.data.residents.has(resident.id),"outer district resident has persistent memory")
  check(not resident.path.is_empty() or resident.state in ["wait","phone"],"outer district resident has a walking routine")
 check(outer.size()==6 and c.crowd.size()==18+c.DISTRICT_ROUTES.size()+c.PASSERS.size()+1,"six outer districts have their own residents")
 await frames(30)
 c.crowd[5].position=Vector3(11.3,0,-31)
 c.crowd[5].state="wait"
 c.crowd[5].timer=99
 await frames(3)
 var near=false
 var far=false
 for n in c.crowd:
  var d=h.camera.global_position.distance_to(n.global_position)
  if d<18:near=near or n.tier==0
  if d>45:far=far or (n.tier==2 and not n.visual.visible)
 check(near and far,"near NPCs fully simulated, distant ones hidden but tracked")
 var walker=c.crowd[0]
 var moved=walker.position
 walker.set_tier(2)
 walker.state="walk"
 walker.path=[walker.position+Vector3(0,0,5)]
 walker.tick(.5)
 check(walker.position.distance_to(moved)>.3,"distant tier keeps routine logic running")
 # Cars yield to pedestrians on the crosswalk even on green.
 g.block.district.clock=1.0
 var car=g.block.cars[0]
 var s=sign(car.position.x)
 car.position.z=-3-s*9
 for i in 90:
  g.block.walkers=[Vector3(0,0,-3)]
  g.block.tick(1.0/60,false)
 check(absf(absf(car.position.z+3)-4.35)<.05,"traffic stops for pedestrians on the crossing")
 g.block.walkers=[]
 # Reactions: suited hero, emergencies, memory.
 var fan=c.crowd[1]
 fan.position=h.position+Vector3(1.5,0,0)
 fan.state="walk"
 fan.set_tier(0)
 fan.remove_meta("saw_hero")
 c.react()
 check(fan.state=="react" and fan.last_line!="","NPC recognises the suited hero")
 var before=int(c.data.hero_met.get(fan.id,0))
 c.talk_line(fan)
 check(int(c.data.hero_met.get(fan.id,0))==before+1,"NPC remembers suited encounters")
 c.events.next_kind=0
 c.events.spawn()
 var robber_start:Vector3=c.events.robber.position
 c.events.tick(.2,true)
 check(c.events.robber.position.distance_to(robber_start)>.1,"event actor advances along its route")
 var old_model=c.events.robber.visual.model
 check(not c.events.robber.visual.equip_npc("res://assets/nonexistent-test.glb") and c.events.robber.visual.model==old_model,"missing NPC asset leaves current rig intact")
 var runner=c.crowd[2]
 runner.position=c.events.robber.position+Vector3(0,0,1.5)
 runner.state="walk"
 runner.set_tier(0)
 c.react()
 check(runner.state=="flee","bystanders flee an active robbery")
 check(c.events.gun!=null and c.events.gun.bone_name=="GunHand","robber carries a separate pistol in his hand")
 var kids=c.crowd.filter(func(n):return n.child)
 check(kids.size()>0 and kids.all(func(n):return n.visual.model.scene_file_path.ends_with("PedKid.glb")),"crowd includes children on the kid rig")
 # Robbery: stop, recover the cash, return it.
 var rep=g.profile.data.rep
 h.position=c.events.robber.position+Vector3(.8,0,0)
 c.events.hit("strike")
 check(c.events.stage==1 and c.events.robber.state=="sit","strike stops the fleeing robber")
 check(c.events.gun==null and c.events.nodes.any(func(n):return is_instance_valid(n) and n.get_parent()==c.events and n.name.begins_with("Pistol")),"pistol is knocked to the pavement")
 h.position=c.events.bag.position
 c.find_prompt()
 c.use()
 check(c.events.carried==c.events.bag,"pick up the dropped cash")
 h.position=c.events.clerk.position+Vector3(.8,0,0)
 c.find_prompt()
 c.use()
 check(c.events.active=="" and g.profile.data.rep==rep+1 and c.events.last_result=="success","robbery resolves with reputation")
 # Rooftop rescue: grab in the air, set down on the ground.
 c.events.next_kind=1
 c.events.spawn()
 h.flying=true
 h.position=c.events.worker.position+Vector3(-1.2,0,0)
 h.velocity=Vector3.ZERO
 c.find_prompt()
 check(c.prompt.begins_with("Grab"),"rescue prompt at the dangling worker")
 c.use()
 check(c.events.stage==1 and h.carrying,"worker grabbed")
 h.flying=false
 h.position=Vector3(9.8,.1,-16)
 await frames(12)
 c.find_prompt()
 c.use()
 check(c.events.active=="" and c.events.last_kind=="rescue" and c.events.last_result=="success","worker set down safely")
 # Traffic accident: first aid, CityWatch report, lift, medics arrive.
 c.events.next_kind=2
 c.events.spawn()
 for i in 120:g.block.tick(1.0/60,false)
 var clear=true
 for k in g.block.cars:
  var ks=sign(k.position.x)
  var gap=(c.events.CRASH_Z-k.position.z)*ks
  if gap>0 and gap<5.9:clear=false
 check(clear,"traffic holds back from the crash")
 h.position=c.events.driver.position+Vector3(.6,0,0)
 c.find_prompt()
 c.use()
 g.menu("phone")
 g.index=g.options.find("Report: "+c.events.alert_short())
 g.choose()
 h.position=c.events.wreck.global_position+Vector3(0,0,-2.4)
 c.find_prompt()
 c.use()
 check(c.events.aided and c.events.reported and c.events.freed,"crash: first aid, CityWatch report and lift")
 for i in 120:c.events.tick(.1,true)
 check(c.events.active=="" and c.events.last_kind=="accident" and c.events.last_result=="success","medics arrive and the crash resolves")
 check(c.events.medic_van==null and c.events.wreck==null,"completed incident clears cached node references")
 # Repeat the accident before the previous queued nodes are freed.
 c.events.next_kind=2
 c.events.spawn()
 c.events.time=20.0
 var elapsed=c.events.time
 check(c.events.report() and c.events.time==elapsed,"late dispatch preserves incident deadline")
 c.events.tick(5.0,true)
 check(c.events.medic_van==null,"dispatch delay starts at report time")
 c.events.tick(1.1,true)
 check(is_instance_valid(c.events.medic_van),"repeat incident creates a fresh responder")
 c.events.freed=true
 c.events.medic_van.position.z=c.events.CRASH_Z-5.5
 c.events.tick(.1,true)
 check(c.events.active=="accident","accident cannot complete before driver check")
 c.events.aided=true
 c.data.done.erase("accident") # the plain ending; crimes.gd plays the other two
 c.events.tick(.1,true)
 check(c.events.active=="","repeat accident completes after all objectives")
 # Neighborhood assistance works without combat or powers.
 c.events.next_kind=3
 c.events.spawn()
 h.change_outfit(true)
 h.position=c.events.owner_npc.position+Vector3(.5,0,0)
 c.events.use(h)
 check(c.events.stage==1,"student gives missing bag objective")
 h.position=c.events.lost_bag.position
 c.events.use(h)
 check(c.events.stage==2,"civilian can retrieve missing bag")
 h.position=c.events.owner_npc.position+Vector3(.5,0,0)
 c.events.use(h)
 check(c.events.active=="" and c.events.last_kind=="lost_property","lost property resolves without combat")
 check(c.data.event_history[0].kind=="lost_property","incident history records outcome")
 var resident=c.crowd[0]
 resident.remember("helped")
 check(int(c.data.residents[resident.id].get("helped",0))>0,"resident memory is linked to persistent state")
 var civilian_meets=int(c.data.met.get(resident.id,0))
 h.change_outfit(false)
 c.talk_line(resident)
 check(int(c.data.met.get(resident.id,0))==civilian_meets and int(c.data.hero_met.get(resident.id,0))>0,"civilian and hero recognition remain separate")
 h.change_outfit(true)
 c.events.next_kind=2
 c.events.spawn()
 var wallet_before=c.data.money
 check(c.events.report(false) and c.data.money==wallet_before,"resident reports do not award player cash")
 check(not c.events.report(),"duplicate incident report rejected")
 c.events.clear()
 g.menu("phone")
 check(g.options.has("Westbrook News"),"phone exposes city news")
 g.index=g.options.find("Westbrook News")
 g.choose()
 check(g.title.text=="WESTBROOK NEWS","news opens from phone")
 g.menu("")
 check(c.news().any(func(line):return line.contains("Missing university bag")),"news reflects neighborhood assistance")
 c.events.next_kind=2
 c.events.spawn()
 var assistance_before=int(c.data.hero_network.get("Overkill",0))
 check(c.hero_network.partners.size()==8,"eight physical hero patrol actors")
 check(c.hero_network.status_lines().any(func(line):return line.contains("Flashpoint") and line.contains("Strip")),"outer district hero status")
 var partner=c.hero_network.partners["Overkill"]
 var patrol_start=partner.actor.position
 c.hero_network.tick(.2,true)
 check(partner.actor.position.distance_to(patrol_start)>.01,"partner moves independently on patrol")
 c.hero_network.request()
 check(c.hero_network.assigned=="Overkill","HeroLink assigns matching responder")
 check(not c.events.aided,"assistance waits for physical arrival")
 for _step in range(300):
  if c.hero_network.assigned=="":break
  c.hero_network.tick(.1,true)
 check(partner.state=="assisting" and partner.actor.position.distance_to(c.events.driver.position)<4.0,"partner physically arrives at incident")
 check(c.events.aided and c.events.reported and c.events.active=="accident","partner assists without completing player objectives")
 check(int(c.data.hero_network.get("Overkill",0))==assistance_before+1,"partner assistance persists")
 c.events.clear()
 c.hero_network.tick(.1,true)
 check(partner.state=="patrol","partner resumes patrol after incident closes")
 c.hero_network.reset_dispatch()
 c.events.next_kind=3
 c.events.spawn()
 var rep_before_partner=g.profile.data.rep
 c.hero_network.request()
 for _step in range(500):
  if c.events.active=="":break
  c.hero_network.tick(.1,true)
 check(c.events.active=="" and g.profile.data.rep==rep_before_partner,"Echo independently resolves missing property without player reputation")
 check(c.data.event_history[0].get("resolver","")=="Echo","independent resolution is attributed to Echo")
 check(c.news().any(func(line):return line.contains("Resolved by Echo")),"news credits independent hero")
 c.hero_network.reset_dispatch()
 c.events.clear()
 c.hero_network.reset_dispatch()
 # Street ambush: turns, windups, launches, bowling, and a clean finish.
 var had=c.data.done.duplicate()
 c.data.done.ambush=2
 c.events.next_kind=4
 c.events.spawn()
 var gang=c.events.gang
 check(c.events.active=="ambush" and gang.thugs.size()==5 and g.foes().size()>=5,"ambush brings a five-man crew you can target")
 check(not c.events.victim.child,"the rider is an adult")
 # Walk up behind the whole crew in the open street, and one of them is yours before anyone looks round.
 h.civilian=false
 h.flying=false
 var behind=(gang.center-gang.focus).normalized()
 h.position=gang.center+behind*12+Vector3(0,.05,0)
 var ready=false
 for i in 240:
  gang.tick(1/60.0)
  if gang.use_prompt().begins_with("Silent"):
   ready=true
   break
  h.position-=behind*4.4/60
  h.velocity=-behind*4.4
 check(gang.quiet and ready,"a street crew can be snuck up on")
 gang.use()
 for i in 90:
  h.step(1/60.0)
  gang.tick(1/60.0)
 check(gang.standing().size()==4,"and one of them goes down before the fight starts")
 c.events.clear()
 c.events.next_kind=4
 c.events.spawn()
 gang=c.events.gang
 gang.wake()
 h.civilian=false
 h.hp=100
 h.position=gang.center+Vector3(0,.05,0)
 var most=0
 for i in 420:
  h.invulnerable=1
  gang.tick(1/60.0)
  most=maxi(most,gang.thugs.filter(func(t):return t.mode in ["wind","swing"]).size())
 check(most in [1,2],"a full crew sends two at most (%d)"%most)
 var one=gang.thugs[0]
 h.hp=100
 h.invulnerable=0
 h.guard=false
 one.n.position=h.position+Vector3(1.2,0,0)
 gang.strike(one)
 check(h.hp==100-one.k.hurt,"a thug's punch lands")
 h.invulnerable=0
 h.guard=true
 h.parry=.2
 var tough=one.hp
 gang.strike(one)
 check(h.hp==100-one.k.hurt and one.hp==tough-2 and one.mode=="fly","a timed block floors the attacker")
 h.guard=false
 for t in gang.thugs:
  t.mode="circle"
  t.n.rotation.x=0
  t.n.position=gang.center+Vector3(0,0,30+gang.thugs.find(t)*3)
 gang.thugs[0].n.position=gang.center+Vector3(-3,0,0)
 gang.thugs[1].n.position=gang.center+Vector3(-1,0,0)
 var pal=gang.thugs[1].hp
 gang.hurt(gang.thugs[0],1,Vector3.RIGHT,true)
 for i in 20:gang.fly(gang.thugs[0],1/60.0)
 check(gang.thugs[1].hp==pal-1 and gang.thugs[1].mode=="fly","a launched thug bowls over his friend")
 var big=gang.thugs[3]
 gang.hurt(big,1,Vector3.RIGHT,false)
 check(big.kind=="bruiser" and big.mode=="circle","light hits do not stop the bruiser")
 for t in gang.thugs:gang.hurt(t,20,Vector3.RIGHT,true)
 for i in 260:
  if c.events.active=="ambush":c.events.tick(1/60.0,true)
 check(c.events.active=="" and c.events.last_kind=="ambush" and c.events.last_result=="success","ambush ends when the crew is down")
 c.data.done=had
 c.events.clear()
 # Harbor deal: unaware guards, blind spots, both takedowns, being noticed, and losing them again.
 c.data.done.deal=0
 c.events.next_kind=5
 c.events.spawn()
 gang=c.events.gang
 h.flying=false
 h.position=Vector3(98,20,-19.5)
 check(c.events.active=="deal" and gang.quiet and gang.thugs.size()==4,"a harbor deal starts with nobody looking")
 check(gang.thugs.all(func(t):return t.n.position.y==0 and h.ray(t.n.position+Vector3.UP*30,t.n.position+Vector3.UP*2).is_empty()),"guards start in the open lanes")
 var was_at=gang.thugs.map(func(t):return t.n.position)
 for i in 300:gang.tick(1/60.0)
 check(gang.quiet and range(4).any(func(i):return gang.thugs[i].n.position.distance_to(was_at[i])>2),"guards walk their rounds and never look up")
 one=gang.thugs[0]
 for t in gang.thugs:
  t.mode="held" if t!=one else "guard"
  t.n.position=Vector3(108.6,0,-29) if t!=one else Vector3(95,0,-23.3)
 one.n.rotation.y=0
 one.eye=0.0
 h.position=Vector3(95,.05,-24.9)
 check(gang.sees(one,h.position+Vector3.UP) and gang.pick().is_empty(),"a guard sees what is in front of him")
 h.position=Vector3(95,.05,-21.4)
 check(not gang.sees(one,h.position+Vector3.UP) and gang.use_prompt()=="Silent takedown   /   clear","behind his back is safe")
 h.civilian=true
 check(gang.use_prompt()=="","no takedowns in street clothes")
 h.civilian=false
 gang.use()
 for i in 90:
  h.step(1/60.0)
  gang.tick(1/60.0)
 check(one.hp==0 and one.mode=="out" and h.act.is_empty() and gang.quiet and gang.ghost,"silent takedown puts one out and keeps the rest unaware")
 var two=gang.thugs[1]
 two.mode="guard"
 two.n.position=Vector3(95,0,-15.7)
 two.n.rotation.y=0
 h.position=Vector3(95,7,-14.4)
 check(gang.use_prompt()=="Drop takedown   /   clear","a perch offers a drop takedown (%s)"%gang.use_prompt())
 gang.use()
 for i in 100:
  h.step(1/60.0)
  gang.tick(1/60.0)
 check(two.mode=="out" and h.position.y<.4,"drop takedown lands beside him")
 var three=gang.thugs[2]
 three.mode="guard"
 three.n.position=Vector3(95,0,-23.3)
 three.n.rotation.y=0
 three.knows=[one,two]
 gang.noise(Vector3(90,0,-23.3))
 check(three.mode=="look" and gang.quiet,"noise draws a guard without raising the alarm")
 three.mode="guard"
 three.n.rotation.y=0
 h.velocity=Vector3.ZERO
 for i in 60:
  h.position=three.n.position-three.n.global_basis.z*3
  gang.tick(1/60.0)
 check(not gang.quiet and not gang.ghost,"standing in front of a guard gets you noticed")
 for t in gang.standing():t.mode="circle"
 h.position=Vector3(0,.05,15)
 for i in 700:gang.tick(1/60.0)
 check(gang.quiet and not gang.ghost,"stay out of sight and they go back to work")
 h.hp=100
 for t in gang.standing():
  gang.quiet=false
  gang.hurt(t,20,Vector3.RIGHT,true)
 for i in 260:
  if c.events.active=="deal":c.events.tick(1/60.0,true)
 check(c.events.last_kind=="deal" and c.events.last_result=="success" and not c.events.last_ghost,"deal ends when the crew is down")
 c.data.done=had
 c.events.clear()
 # Grabs, throws, walls, shields, jetpacks, runners and grudges.
 c.data.nemesis={}
 c.data.done.ambush=3
 c.events.next_kind=4
 c.events.spawn()
 gang=c.events.gang
 gang.wake()
 var kinds=gang.thugs.map(func(t):return t.kind)
 check("shield" in kinds or "shooter" in kinds,"later crews bring specialists")
 check("jet" in kinds,"the fourth crew brings a jetpack")
 h.civilian=false
 h.origin=0
 h.position=gang.center+Vector3(0,.05,0)
 h.hurt=0
 for t in gang.thugs:
  t.mode="swing"
  t.t=99.0
  t.n.position=gang.center+Vector3(0,0,40)
 one=gang.thugs[0]
 one.n.position=h.position+Vector3(0,-.05,-1.2)
 check(c.events.use_prompt(h)=="Grab him","a thug in reach can be grabbed")
 c.events.use(h)
 check(gang.held==one and c.events.hands_full(),"holding a thug fills your hands")
 h.pivot.rotation=Vector3.ZERO
 two=gang.thugs[1]
 two.n.position=h.position+Vector3(.8,-.05,-7)
 h.toss=true
 gang.tick(1/60.0)
 h.toss=false
 var pal_hp=two.hp
 for i in 40:gang.tick(1/60.0)
 check(gang.held==null and two.hp<=pal_hp-3,"a thrown thug takes his friend out (%d to %d)"%[pal_hp,two.hp])
 for t in gang.thugs:
  t.hp=8
  t.mode="swing"
  t.t=99.0
  t.n.rotation=Vector3.ZERO
  t.n.position=gang.center+Vector3(0,0,40)
 one.n.position=h.position+Vector3(0,-.05,-1.2)
 c.events.use(h)
 c.events.use(h)
 check(gang.held==null and one.hp==5,"slam drives him into the ground")
 var hide=GANG_KINDS.shield
 var guard={"n":one.n,"kind":"shield","k":hide,"hp":5,"mode":"circle","t":0.0,"v":Vector3.ZERO}
 one.n.rotation=Vector3.ZERO
 one.n.position=Vector3(0,0,20)
 check(gang.shielded(guard,Vector3(0,0,17)) and not gang.shielded(guard,Vector3(0,0,23)),"a shield stops the front and not the back")
 var flyer=gang.thugs.filter(func(t):return t.kind=="jet")[0]
 flyer.mode="circle"
 for i in 120:gang.hover(flyer,1/60.0)
 check(flyer.n.position.y>3.5,"jetpack hovers out of reach")
 check(gang.bolt_for_it(flyer) and flyer.mode=="run","the last jetpack runs for it")
 var run_from=flyer.n.position
 for i in 60:gang.flee(flyer,1/60.0)
 check(flyer.n.position.distance_to(run_from)>15,"he really flies away")
 gang.hurt(flyer,1,Vector3.RIGHT,true)
 check(flyer.hp<=0,"one hit ends the chase")
 c.events.clear()
 c.events.runner_escaped("jet")
 check(not c.data.nemesis.is_empty(),"somebody who escapes gets a name")
 c.events.next_kind=4
 c.events.spawn()
 check(c.events.gang.thugs[0].get("tag","")==c.data.nemesis.name,"and comes back with the next crew")
 c.events.nemesis_down()
 c.events.nemesis_down()
 check(c.data.nemesis.is_empty(),"two losses and he retires")
 # The super: earned, spent once, hits everyone near, spares everyone else.
 gang=c.events.gang
 gang.wake()
 for t in gang.thugs:
  t.hp=6
  t.mode="circle"
  t.n.position=h.position+Vector3(randf_range(-6,6),0,-6)
 var ped_state=c.crowd.map(func(n):return n.state)
 g.super_meter=0
 g.try_super()
 check(h.act.is_empty(),"no meter, no super")
 g.charge(500)
 check(g.super_meter==100,"the meter tops out")
 g.try_super()
 check(h.act.has("super") and g.super_meter==0,"the super spends the meter")
 for i in 90:h.step(1/60.0)
 check(h.act.is_empty() and gang.standing().is_empty(),"one storm takes the whole crew")
 Engine.time_scale=1.0
 h.origin=0
 # Air tricks pay less every time you spam them.
 g.super_meter=0
 g.trick_worth=8.0
 g.on_trick(1)
 var first_trick=g.super_meter
 g.on_trick(2)
 check(first_trick>0 and g.super_meter-first_trick<first_trick,"tricks charge the meter with diminishing returns")
 # The street breaks and heals; the sign is a weapon; the fight becomes a page.
 var sm=g.smash
 sm.reset()
 check(sm.spots.size()>60,"the street has %d breakable things"%sm.spots.size())
 var plug=sm.spots.filter(func(s):return s.id=="Hydrant")[0]
 h.position=Vector3(0,0,-60)
 check(sm.burst(plug.pose.origin,.5,Vector3.FORWARD*6)==1 and plug.down>0 and sm.jets.size()==1,"a hydrant bursts and sprays")
 check(sm.burst(plug.pose.origin,.5,Vector3.FORWARD)==0,"nothing breaks twice")
 sm.tick(sm.REGROW+1)
 check(plug.down<=0,"the street heals while you are away")
 c.events.clear()
 c.events.next_kind=4
 c.events.spawn()
 gang=c.events.gang
 gang.wake()
 var post=sm.spots.filter(func(s):return s.id=="Sign")[0]
 h.position=post.pose.origin+Vector3(0,.05,.8)
 h.civilian=false
 h.velocity=Vector3.DOWN
 h.move_and_slide()
 check(sm.loose_sign()==post,"a street sign can be ripped out mid-fight")
 sm.take()
 check(sm.weapon!=null and post.down>0,"the sign is in hand and out of the ground")
 for t in gang.thugs:
  t.hp=9
  t.mode="swing"
  t.t=99.0
  t.n.position=h.position-h.visual.global_basis.z*3.0
 gang.hit("strike")
 check(gang.thugs.all(func(t):return t.hp==6),"one swing clears everyone in front")
 for i in 9:
  for t in gang.thugs:
   t.hp=9
   t.mode="swing"
   t.n.position=h.position-h.visual.global_basis.z*3.0
  gang.hit("strike")
 check(sm.weapon==null,"the sign bends and breaks")
 g.moments.clear()
 g.moments.rest=0
 check(g.moments.moment(h.position+Vector3(0,1,-2),4.0),"a big hit is worth a picture")
 check(not g.moments.moment(h.position+Vector3(0,1,-2),4.0),"but not two at once")
 for i in 9:
  g.moments.rest=0
  g.moments.moment(h.position+Vector3(0,1,-2),5.0+i)
 check(g.moments.slots.map(func(s):return s.weight).min()>=9,"only the best five are kept")
 for style in ["side","face","back","high"]:
  var view=g.moments.angle(h.position+Vector3(0,1,-2),style)
  check(view[0].y>0 and view[0].distance_to(view[1])>1,"the %s camera has room"%style)
 g.moments.finisher(h.position+Vector3(0,1,-2),true)
 check(g.moments.show_age>=0 and Engine.time_scale<.5,"the last hit slows the world")
 g.moments.end_finisher()
 check(Engine.time_scale==1.0,"and lets it go")
 g.moments.entrance(h.visual,"Test","line",Color.RED,true)
 check(g.moments.star!=null and Engine.time_scale<.5,"a villain gets an entrance card")
 g.moments.star_age=2.0
 g.moments._process(0)
 check(g.moments.star==null and Engine.time_scale==1.0 and g.moments.slots[4].port.size==g.moments.SHOT,"and the fight goes on")
 g.moments.clear()
 sm.reset()
 h.position=Vector3(0,.05,0)
 # New settings must survive a save on top of an older file.
 var book=load("res://profile.gd").new()
 book.path="user://keep-%d.json"%Time.get_ticks_usec()
 book.data.city={}
 check(book.write(),"a fresh save writes")
 book.data.difficulty=2
 book.data.comics=4
 check(book.write() and book.write(),"new settings save over an older file")
 var again=load("res://profile.gd").new()
 again.path=book.path
 check(again.read() and int(again.data.difficulty)==2 and int(again.data.comics)==4,"and load back")
 # Difficulty changes what a hit costs.
 h.invulnerable=0
 h.guard=false
 h.hp=100
 h.hardness=.5
 h.hit(10)
 check(h.hp==95,"story mode halves damage")
 h.hardness=1.0
 h.hp=100
 h.invulnerable=0
 g.super_meter=0
 c.data.done=had
 c.data.grudges=0
 c.events.clear()
 # Every parked car sits on asphalt, never on a sidewalk.
 var rolling=[]
 for lot in g.block.parked+g.block.districts.kerbside:
  if lot.has_meta("home"):continue
  var along=absf(cos(lot.rotation.y))>.5
  var foot=Rect2(lot.position.x-(.9 if along else 1.9),lot.position.z-(1.9 if along else .9),1.8 if along else 3.8,3.8 if along else 1.8)
  if not g.block.districts.roads.any(func(r):return r.encloses(foot)):rolling.append(lot.position)
 check(rolling.is_empty(),"parked cars stay off the sidewalk %s"%str(rolling))
 # Supervillain: Nocturnal at night, teleports after each hit, attacks only the hero.
 var clock_before=c.data.clock
 c.data.clock=22*60.0
 c.events.spawn_villain()
 check(c.events.active=="villain" and c.events.villain_name=="Nocturnal" and c.events.villain!=null,"Nocturnal attacks at night")
 var spot=c.events.villain.position
 var hp_before=h.hp
 h.invulnerable=0
 h.guard=false
 h.position=spot+Vector3(0,-1.5,1)
 c.events.villain_timer=0
 c.events.tick(.1,true)
 check(h.hp<hp_before,"villain attacks the hero")
 for i in 5:
  h.position=c.events.villain.position+Vector3(0,-1.5,1)
  c.events.hit("strike")
  if i==0:check(c.events.active=="" or c.events.villain.position!=spot,"villain teleports after a hit")
 check(c.events.active=="" and c.events.last_kind=="villain" and c.events.last_result=="success" and int(c.data.villains_beaten)>=1,"Nocturnal is defeated")
 c.data.clock=12*60.0
 c.events.spawn_villain()
 check(c.events.villain_name=="TheDirector","The Director attacks by day")
 c.events.clear()
 var ev=c.events
 # Heavyweight: a missed charge into something solid leaves him open; a caught one hurts.
 c.data.day_villain=1
 ev.spawn_villain()
 check(ev.villain_name=="Heavyweight","Heavyweight takes the second daytime slot")
 ev.villain.position=Vector3(-3,.9,29)
 h.position=Vector3(-3,.05,21)
 h.velocity=Vector3.ZERO
 h.hp=100
 h.invulnerable=0
 ev.villain_timer=.01
 ev.tick(.02,true)
 check(ev.villain_mode=="rush","Heavyweight commits to a charge")
 for i in 60:
  if ev.villain_mode=="rush":ev.tick(1/60.0,true)
 check(h.hp==84,"the charge connects if you stand still")
 ev.villain_mode="ready"
 ev.villain.position=Vector3(0,.9,13)
 h.position=Vector3(0,.05,10)
 ev.villain_timer=.01
 ev.tick(.02,true)
 h.position=Vector3(5,.05,14)
 h.hp=100
 for i in 60:
  if ev.villain_mode=="rush":ev.tick(1/60.0,true)
 check(ev.villain_mode=="down" and h.hp==100,"dodging sends him into the barrier and stuns him")
 var before_hp=ev.villain_hp
 ev.damage_villain(1)
 check(ev.villain_hp==before_hp-1 and ev.villain_mode=="down","a stunned Heavyweight stays down when hit")
 ev.clear()
 # Crashout: the ring misses airborne heroes and hits grounded ones once.
 c.data.day_villain=2
 for airborne in [true,false]:
  ev.spawn_villain()
  check(ev.villain_name=="Crashout","Crashout takes the third daytime slot")
  ev.villain.position=Vector3(-2,.9,20)
  h.position=Vector3(-2,3.0 if airborne else .05,14)
  h.hp=100
  h.invulnerable=0
  ev.villain_timer=.01
  for i in 110:
   ev.tick(1/60.0,true)
   if ev.villain_mode=="wave" and not airborne and h.hp==100:h.position=Vector3(-2,.05,ev.villain.position.z-4)
  check(h.hp==(100 if airborne else 87) and ev.ring==null,"shockwave %s"%("passes under a jump" if airborne else "hits once on the ground"))
  ev.clear()
 c.data.day_villain=0
 c.data.clock=clock_before
 h.hp=100
 g.menu("phone")
 check(g.options.has("HeroLink"),"phone exposes HeroLink")
 g.index=g.options.find("HeroLink")
 g.choose()
 check(g.title.text=="HEROLINK","HeroLink opens from phone")
 check(g.options.has("Relationships") and g.options.has("Group chat"),"HeroLink social menus are available")
 g.index=g.options.find("Group chat")
 g.choose()
 check(g.title.text=="HEROLINK GROUP CHAT" and g.dialog_lines.size()<=4,"group chat opens with bounded page")
 check(c.hero_network.chat_lines().size()>=8,"group chat includes all eight partners")
 g.menu("")
 var was_civilian=h.civilian
 h.change_outfit(false)
 var social=c.hero_network.relationship("Frostbite")
 var old_trust=int(social.trust)
 c.hero_network.converse("Frostbite")
 check(social.trust==mini(100,old_trust+5),"first suited conversation builds trust")
 c.hero_network.converse("Frostbite")
 check(social.trust==mini(100,old_trust+5),"repeat same-day conversation cannot farm trust")
 h.change_outfit(true)
 c.hero_network.converse("Frostbite")
 check(social.trust==mini(100,old_trust+5),"civilian chat does not reveal hero identity")
 c.hero_network.record_teamup("Frostbite")
 check(social.trust==mini(100,old_trust+15),"successful team-up builds trust")
 var saved_social=JSON.parse_string(JSON.stringify(c.data.hero_relationships))
 check(saved_social is Dictionary and int(saved_social.Frostbite.trust)==int(social.trust),"relationship data survives JSON serialization")
 h.change_outfit(was_civilian)
 # Invitations must be tied to the live incident and must not award trust on acceptance.
 c.events.next_kind=3
 c.events.spawn()
 c.events.report(false)
 c.events.time=9.0
 c.hero_network.reset_dispatch()
 check(c.hero_network.offer_invitation() and c.hero_network.invitation_available(),"reported incident creates team-up invitation")
 check(not c.hero_network.offer_invitation(),"only one invitation per incident")
 var echo_trust=int(c.hero_network.relationship("Echo").trust)
 c.hero_network.answer_invitation(false)
 check(not c.hero_network.invitation_available(),"decline closes invitation")
 check(int(c.hero_network.relationship("Echo").trust)==echo_trust,"declining does not cost trust")
 c.events.time=25.0
 c.hero_network.tick(.1,true)
 check(c.hero_network.assigned=="Echo","declined invitation does not prevent independent response")
 c.events.clear()
 c.hero_network.reset_dispatch()
 check(c.hero_network.current_invitation().is_empty(),"ended incident clears invitation")
 c.events.next_kind=3
 c.events.spawn()
 c.events.report(false)
 c.events.time=9.0
 check(c.hero_network.offer_invitation(),"next incident can offer new invitation")
 c.hero_network.answer_invitation(true)
 check(c.hero_network.accepted_teamup("Echo") and c.hero_network.assigned=="Echo","accept assigns matching partner")
 check(int(c.hero_network.relationship("Echo").trust)==echo_trust,"acceptance alone grants no trust")
 check(not c.hero_network.invitation_available(),"accepted invitation cannot be repeated")
 for _invite_step in range(300):
  if c.hero_network.assigned=="":break
  c.hero_network.tick(.1,true)
 check(c.events.assistant_name=="Echo","accepted partner physically arrives")
 # Complete through the existing outcome path, not by awarding invitation-specific XP.
 c.data.done.erase("lost_property")
 c.events.finish("success","Verification: shared neighborhood assistance.")
 check(int(c.hero_network.relationship("Echo").trust)==mini(100,echo_trust+10),"completed shared objective grants normal team-up trust")
 check(c.data.event_history[0].get("invited_teamup",false),"completed invitation recorded in history")
 c.hero_network.reset_dispatch()
 c.events.cool=1e9
 # Interiors: enter, shop with a controller, leave.
 g.menu("")
 h.change_outfit(true)
 g.refresh_touch()
 h.position=c.inside.door_point("market")+Vector3(0,.05,0)
 c.find_prompt()
 check(c.action=="enter:market","storefront door prompt")
 var page_was=g.page
 g.menu("")
 var drones=g.incident.info.duplicate(true)
 g.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
 h.velocity=Vector3.ZERO
 h.position=c.inside.door_point("market")+Vector3(-.6,.05,0)
 await frames(3)
 for leg in ["market",""]:
  await tap("use")
  check(g.page=="door","use on a door starts a walk-through")
  await frames(110)
  check(g.page=="" and c.inside.place==leg and g.get_viewport().get_camera_3d()==h.camera and h.velocity.length()<.5,"walked through the door to '%s'"%leg)
  if leg=="market":
   c.tick(.02,false)
   check(c.action=="exit","arrives beside the way out")
 h.reset()
 h.position=c.inside.door_point("market")+Vector3(-.6,.05,0)
 g.page=page_was
 g.incident.info.merge(drones,true)
 c.tick(.02,false)
 c.use()
 check(c.inside.place=="market" and h.position.z>390 and not g.block.district.visible and c.inside.cashier!=null,"Parkside Market interior loads with staff")
 await frames(20)
 check(c.inside.place=="market" and h.position.z>390,"interior stays loaded without a bounds reset")
 h.position=c.inside.spots.filter(func(x):return x.id=="shop")[0].p
 c.find_prompt()
 c.use()
 var money=c.data.money
 check(g.page=="city" and g.options[0].begins_with("Nova Cola"),"checkout opens the shop menu")
 for i in g.talk.pages.size()*2-1:g.confirm()
 await button(JOY_BUTTON_A)
 check(c.data.money==money-3 and int(c.data.items.get("cola",0))>=1,"controller buys an item")
 g.menu("")
 h.position=c.inside.spots[0].p
 c.find_prompt()
 c.use()
 check(c.inside.place=="" and h.position.distance_to(c.inside.door_point("market"))<2 and g.block.district.visible,"leave back onto the street")
 # Apartment: Jordan's evening routine, conversation, private change, cover story, save.
 c.data.clock=19*60.0
 h.change_outfit(false)
 for n in c.crowd:n.position.z=-27
 var sus=c.data.suspicion
 c.crowd[3].position=c.inside.door_point("apartment")+Vector3(1,0,1)
 c.crowd[3].state="wait"
 h.position=c.inside.door_point("apartment")
 c.find_prompt()
 c.use()
 check(c.data.suspicion>sus,"seen entering 4B in the suit raises suspicion")
 await frames(2)
 var jordan=c.inside.people.filter(func(x):return x.id=="Jordan")
 check(jordan.size()==1 and jordan[0].state=="sit","Jordan games on the couch in the evening")
 h.position=jordan[0].global_position+Vector3(0,0,-1)
 c.find_prompt()
 c.use()
 var first=g.dialog_lines[0]
 check(g.page=="city" and g.title.text=="JORDAN" and first!="","talk to Jordan")
 g.index=0
 g.choose()
 check(g.dialog_lines[0]!=first,"Jordan doesn't repeat himself")
 c.data.suspicion=60.0
 c.jordan_menu()
 g.index=g.options.find("Cover for me?")
 g.choose()
 check(c.data.suspicion<=25.0,"Jordan covers for the secret identity")
 g.menu("")
 sus=c.data.suspicion
 h.position=c.inside.spots.filter(func(x):return x.id=="closet")[0].p
 c.find_prompt()
 c.use()
 check(h.civilian and c.data.suspicion==sus,"private closet change draws no suspicion")
 h.position=c.inside.spots.filter(func(x):return x.id=="bed")[0].p
 c.find_prompt()
 c.use()
 var disk=preload("res://profile.gd").new()
 disk.path=g.profile.path
 check(disk.read() and int(disk.data.city.money)==c.data.money and disk.data.city.items.has("cola"),"bed saves city state")
 c.data.clock=12*60.0
 c.schedule_jordan()
 check(c.inside.people.filter(func(x):return x.id=="Jordan").is_empty(),"Jordan is out at work midday")
 h.position=c.inside.spots[0].p
 await frames(3)
 c.find_prompt()
 c.use()
 await frames(3)
 check(c.inside.place=="" and c.jordan.visible,"Jordan works his shift at the record store")
 var bad=FileAccess.open(disk.path+".city",FileAccess.WRITE)
 bad.store_string(JSON.stringify(disk.data.merged({"city":5},true)))
 bad.close()
 check(disk.decode(disk.path+".city")==null,"malformed city save rejected, not erased")
 # Keyboard menu navigation.
 c.shop_menu() if false else c.jordan_menu()
 var k=InputEventKey.new()
 k.physical_keycode=KEY_S
 k.pressed=true
 g._input(k)
 check(g.index==1,"keyboard S moves the menu cursor")
 g.menu("")
 c.events.cool=60.0
 g.combo_time=0
 g.landed(h.position+Vector3(0,1,-2),"Jab")
 g.landed(h.position+Vector3(0,1,-2),"Cross")
 check(g.combo==2 and g.combo_label.visible and g.combo_label.text=="2","hits count the combo")
 g.landed(h.position+Vector3(0,1,-2),"Blast")
 check(g.combo_moves.size()==3 and g.combo_sub.text=="STYLE / VARIETY","distinct fictional moves receive cosmetic style feedback")
 for i in 200:await frames(1)
 check(g.combo==0 and not g.combo_label.visible,"combo times out")

# A new game opens on a crew fight, asks for one take-off, then backs up to that morning.
func cold_open():
 var held=g.city.data.duplicate(true)
 var saved=JSON.stringify(g.profile.data.get("incident",{}))
 g.city.data.name=""
 g.chapter.cold_open(1)
 await frames(3)
 var ev=g.city.events
 check(g.chapter.cold and g.page=="" and ev.active=="ambush" and ev.gang.thugs.size()>=3 and not g.hero.civilian,"a new game opens in the middle of a fight")
 g.save()
 check(JSON.stringify(g.profile.data.get("incident",{}))==saved,"the opening fight is never saved over a real game")
 g.hero.hp=5
 await frames(2)
 check(g.hero.hp>=40,"nobody loses the first page")
 for t in ev.gang.thugs:ev.gang.hurt(t,99,Vector3.FORWARD,true)
 await frames(90)
 check(g.chapter.down() and g.page=="","the crew goes down and the sky is next")
 g.hero.flying=true
 await frames(150)
 check(g.page=="city" and g.title.text=="YOUR NAME","taking off asks who you are")
 g.choose()
 await frames(2)
 check(g.page=="cutscene" and g.cutscene.act=="morning" and not g.chapter.cold and g.city.data.name!="","then the story backs up to that morning")
 check(g.city.data.opening=="home" and int(g.profile.data.origin)==1,"quitting here comes back to that morning")
 # One stray tap changes nothing. Two turn the page. Holding skips.
 var panel_at=g.cutscene.shot
 g.cutscene.press()
 g.cutscene.held=false
 check(g.cutscene.shot==panel_at,"a stray tap skips nothing")
 g.cutscene.press()
 g.cutscene.held=false
 check(g.cutscene.shot==panel_at+1,"a second tap turns the page")
 g.cutscene.stop()
 g.chapter.cleanup()
 g.city.data.merge(held,true)

func intro_checks():
 for which in [0,1]:
  g.chapter.begin(which)
  await frames(3)
  check(g.chapter.active and g.hero.civilian and g.city.inside.place=="apartment","playable civilian apartment opening (origin %d)"%which)
  g.hero.position=g.chapter.target()
  check(g.chapter.use() and g.title.text=="JORDAN","chapter Jordan conversation opens")
  g.choose()
  check(g.chapter.stage==1,"Jordan advances apartment objective")
  g.hero.position=g.chapter.target()
  g.chapter.use()
  check(g.chapter.lab_active and g.city.inside.place=="" and g.hero.bounds==g.cutscene.LAB,"the apartment door leads to the walkable lab")
  g.hero.position=g.chapter.target()
  check(g.chapter.prompt()=="Run the test" and g.chapter.objective().begins_with("UNIVERSITY LAB"),"one thing to do in the lab")
  g.chapter.cleanup()
  check(not g.chapter.lab_active and g.hero.bounds==Vector3.ZERO,"lab cleanup restores outdoor bounds")
  g.menu("select")
 await cold_open()
 g.play_origin(0,"morning")
 await frames(2)
 check(g.page=="cutscene" and g.cutscene.act=="morning" and g.cutscene.playing,"prologue plays before chapter one")
 for i in 2:g.cutscene.next_shot()
 await frames(3)
 check(g.cutscene.page.panels.size()==3 and g.get_viewport().disable_3d,"three live comic panels replace the full view")
 g.cutscene.stop()
 await frames(2)
 check(g.chapter.active and g.chapter.stage==0 and not g.get_viewport().disable_3d and g.cutscene.page.panels.is_empty(),"prologue hands over to the apartment")
 g.chapter.cleanup()
 for which in [0,1]:
  g.page="cutscene"
  g.cutscene.play(which)
  await frames(2)
  check(g.cutscene.playing and g.get_viewport().get_camera_3d()==g.cutscene.cam and g.cutscene.layer.visible,"opening cutscene plays (origin %d)"%which)
  for i in (7 if which==0 else 6):
   g.cutscene.shot=i
   g.cutscene.t=0.0
   g.cutscene.shots[i].get("enter",func():pass).call()
   await g.get_tree().create_timer(.4).timeout
  check(g.city.inside.place=="apartment" and g.city.inside.people.any(func(n):return n.id=="Jordan"),"cutscene stages Jordan in the apartment (origin %d)"%which)
  var press=InputEventKey.new()
  press.physical_keycode=KEY_SPACE
  press.pressed=true
  g._input(press)
  check(g.page=="cutscene","one press only arms skip")
  await frames(60) # still holding it
  check(g.page=="" and g.incident and not g.cutscene.layer.visible and g.city.inside.place=="" and g.hero.visible and g.get_viewport().get_camera_3d()==g.hero.camera and g.hero.origin==which,"second press skips into gameplay (origin %d)"%which)
  # Continue puts you back where you were, not at the start of the street.
  g.hero.position=Vector3(0,.1,-20)
  await frames(20)
  var left=g.hero.position
  g.save()
  g.menu("select")
  await frames(2)
  g.resume()
  await frames(3)
  check(g.page=="" and g.hero.position.distance_to(left)<.5 and g.hero.position.distance_to(g.hero.spawn)>5,"continue puts you back where you were (%.1f off)"%g.hero.position.distance_to(left))
 # Isolated story progression assertions on the test profile.
 g.incident.info.closed=true
 g.city.events.clear()
 g.hero.change_outfit(false)
 g.city.data.story={"ink_case":4,"ink_cues":0}
 for i in 2:
  g.hero.position=g.story.target()
  check(g.story.inspect() and g.story.cue_index()==i+1,"rehearsal cue advances once")
 g.hero.position=g.story.target()
 check(g.story.inspect() and g.story.scene_playing,"final cue opens reveal cinematic")
 check(g.cutscene.cast.has("THE DIRECTOR") or g.cutscene.shots.size()==2,"the reveal is a comic scene")
 g.cutscene.stop()
 check(g.story.stage()==5 and g.page=="" and not g.story.scene_playing,"reveal restores gameplay and saves completion")

func pose_checks():
 g.start(0)
 await frames(7)
 var h=g.hero
 var v=h.visual
 var contacts=[]
 var foot_heights=[]
 var sample=func(_kind):
  contacts.append(v.hand(h.combat.hand())-h.position)
  foot_heights.append(v.joint("Toes.L").y-h.position.y)
  print("CONTACT ",h.combat.move," ",contacts.back()," foot ",foot_heights.back())
 h.attack.connect(sample)
 await tap("strike")
 check(v.rig.get_bone_pose_scale(v.ids.MaskLenses).y<.8,"mask focuses during jab")
 await frames(7)
 await tap("strike")
 await frames(12)
 await tap("strike")
 await frames(33)
 h.attack.disconnect(sample)
 check(contacts.size()==3 and contacts[0].z<-.5 and contacts[1].z<-.5 and absf(contacts[0].x)<.08 and absf(contacts[1].x)<.08 and contacts[2].y>contacts[0].y+.19,"jab and cross reach forward and launcher rises on contact ticks")
 check(foot_heights.size()==3 and foot_heights.min()>=0 and foot_heights.max()<.09,"lead foot stays grounded through the combo")
 check(is_equal_approx(v.rig.get_bone_pose_scale(v.ids.MaskLenses).y,1),"lenses relax after combo")
 h.position=Vector3(0,.05,27)
 await tap("fly")
 check(v.flight_mix>0 and v.flight_mix<1 and v.lift_time>0,"takeoff blends into flight")
 Input.action_press("forward")
 await frames(30)
 check(absf(v.hand("L").z-v.hand("R").z)<.45,"easy flight keeps the arms loose")
 h.position=Vector3(0,14,27) # over the roadworks
 Input.action_press("boost")
 await frames(30)
 Input.action_release("forward")
 Input.action_release("boost")
 check(v.hand("L").z<v.hand("R").z-.55,"boosted flight leads with one fist (%.2f %.2f at %.0f, %s)"%[v.hand("L").z,v.hand("R").z,h.velocity.length(),h.position])
 h.reset()
 check(v.flight_mix==0 and v.lift_time==0 and v.smooth.is_empty(),"reset clears flight and joint smoothing")
 var actor=preload("res://npc.gd").new()
 g.add_child(actor)
 actor.setup(7,"Jordan",0)
 actor.state="sit"
 actor.timer=5
 actor.focus=Vector3(2,0,1)
 var face=actor.visual
 face.face_clock=.075
 face.update_face(0)
 check(face.rig.get_bone_pose_scale(face.ids.FaceEyes).y<.2,"blink closes eyes")
 actor.say("You’re floating again.",.85)
 var mouth=1.0
 var lift=0.0
 for i in 60:
  actor.tick(1.0/60)
  mouth=maxf(mouth,face.rig.get_bone_pose_scale(face.ids.FaceMouth).y)
  var b=face.ids.FaceBrowL
  lift=maxf(lift,face.rig.get_bone_pose_position(b).y-face.rig.get_bone_rest(b).origin.y)
 check(mouth>1.6 and lift>.005,"Jordan moves mouth and brows during dialogue")
 check(face.voice==0 and face.rig.get_bone_pose_scale(face.ids.FaceMouth).is_equal_approx(Vector3.ONE),"mouth relaxes at line end")
 check(face.position.y<.5 and (-actor.basis.z).dot(actor.focus.normalized())>.99,"seated speaker faces conversation partner")
 actor.free()
 for who in ["PedStudent","PedJogger","PedElder","PedCommuter"]:
  var adult=preload("res://avatar.gd").new()
  g.add_child(adult)
  var ok=adult.equip_npc("res://assets/street_npcs/"+who+".glb")
  check(ok and adult.ids.has_all(["FaceBrowL","FaceBrowR","FaceEyes","FaceMouth"]),"facial controls on "+who)
  adult.free()

func hud_checks():
 g.start(0)
 await frames(6)
 var h=g.hero
 var ui=g.visor
 var c=g.city
 check(ui.opacity>.9 and ui.meters.ends_with(" m") and ui.arrow.is_zero_approx(),"objective distance and on-screen waypoint")
 ui.navigate(h,h.camera.to_global(Vector3(14,0,9)),true)
 check(ui.arrow.x>0 and ui.arrow.y>0 and Rect2(Vector2.ZERO,g.screen()).has_point(ui.pin),"off-screen cue stays in viewport")
 ui.navigate(h,h.position+Vector3.UP,true)
 check(ui.opacity==0,"waypoint fades at objective")
 # Jordan is in the ear for both heroes.
 check(c.events.KINDS.all(func(k):return k in g.earpiece.LINES.Jordan) and c.events.VILLAINS.keys().all(func(k):return k in g.earpiece.LINES.Jordan),"every call and villain has a briefing")
 var was_origin=h.origin
 var was_civil=h.civilian
 h.civilian=false
 for o in [0,1]:
  h.origin=o
  g.voice_time=0
  g.earpiece.reset()
  g.earpiece.say("hurt")
  check(g.sfx.syllables>0 and g.spoken.text.begins_with("JORDAN"),"Jordan talks to origin %d"%o)
  check(not g.earpiece.say("hurt"),"a warning is not repeated back to back")
 h.origin=was_origin
 h.civilian=was_civil
 g.voice_time=0
 g.subtitle("Jordan","Keep the receipt.",3.0)
 g.subtitle("Bystander","Hey!",2.5,0)
 check(g.spoken.text.contains("Keep the receipt."),"ambient speech cannot overwrite dialogue")
 check(h.visual.find_children("*","Label3D").is_empty() and c.crowd[0].find_children("*","Label3D").is_empty(),"no floating character labels")
 g.menu("pause")
 if g.touch_buttons.size()>0:
  check(g.legend.visible and g.legend.get_child_count()==18 and not g.touch_ui.visible,"pause shows nine touch controls and captions")
 g.menu("")
 await frames(5)
 h.position=Vector3(-3,0,-10)
 h.velocity=Vector3.ZERO
 g.incident.active=true
 g.incident.timers=[.55,1.4]
 await frames(3)
 check(ui.warning<.65 and ui.pips==4 and ui.opacity==0,"drone windup replaces waypoint with combat cues")
 var assist=g.profile.data.assists.get("combat targeting",true)
 g.profile.data.assists["combat targeting"]=false
 h.aim_at_foe("strike")
 check(h.lunge_to==Vector3.ZERO,"turning off targeting disables automatic melee lunge")
 g.profile.data.assists["combat targeting"]=assist
 g.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
 c.data.clock=12*60
 c.events.spawn_villain()
 var ev=c.events
 h.position=Vector3(2.9,0,15)
 h.pivot.rotation=Vector3(-.08,0,0)
 h.velocity=Vector3.ZERO
 h.invulnerable=0
 ev.villain_timer=.16
 await frames(2)
 check(ui.boss=="THE DIRECTOR" and ui.pips==7 and ui.warning<.2,"boss meter and parry window")
 Input.action_press("guard")
 await frames(16)
 Input.action_release("guard")
 check(h.hp==100 and ev.villain_hp==6,"timed guard reflects a boss attack")
 h.position=ev.villain.position+Vector3(0,-.9,8)
 h.pivot.rotation=Vector3(-.08,0,0)
 h.velocity=Vector3.ZERO
 await frames(3)
 await tap("blast")
 await frames(12)
 check(ev.villain_hp==5,"blast hits a visible boss outside melee range")
 h.position=Vector3(16,1,2)
 check(not ev.villain_hit("blast") and ev.villain_hp==5,"wall blocks boss targeting")
 ev.clear()
 h.reset()

# Finds the nearest tall wall from spawn instead of hard-coding one, so city layout changes don't break these.
func nearest_wall(h):
 var best=null
 for k in 16:
  var d=Vector3.FORWARD.rotated(Vector3.UP,TAU*k/16)
  var a=h.ray(h.position+Vector3.UP,h.position+Vector3.UP+d*45)
  var high=h.ray(h.position+Vector3.UP*7,h.position+Vector3.UP*7+d*45)
  # Same face at both heights, or it is a car parked in front of a building.
  if a and high and Vector2(a.position.x-high.position.x,a.position.z-high.position.z).length()<.6 and (best==null or a.position.distance_to(h.position)<best.position.distance_to(h.position)):best=a
 return best

func traversal_checks():
 for origin in [0,1]:
  g.street_start=false
  g.start(origin)
  var h=g.hero
  g.city.events.clear()
  g.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
  await frames(5)
  var wall=nearest_wall(h)
  check(wall!=null,"traversal: tall wall near spawn")
  if wall==null:return
  var n=wall.normal
  h.position=Vector3(wall.position.x,.05,wall.position.z)+n*6
  h.pivot.rotation=Vector3(-.19,atan2(n.x,n.z),0)
  h.velocity=Vector3.ZERO
  await frames(3)
  Input.action_press("forward")
  Input.action_press("boost")
  var seen={}
  var top=0.0
  var leapt=false
  for i in 420:
   await frames(1)
   seen[h.state]=true
   top=maxf(top,h.position.y)
   leapt=leapt or (seen.has("Mantle") and h.state=="Air" and h.velocity.y>9)
  check(seen.has("Climb") and seen.has("Mantle") and top>8,"traversal %d: sprint into a wall climbs it and mantles over the top"%origin)
  check(leapt,"traversal %d: sprinting off the roof edge leaps"%origin)
  # Wall run: sprint parallel to the same wall, jump, then kick off it.
  var along=Vector3(-n.z,0,n.x)
  h.reset()
  h.position=Vector3(wall.position.x,.05,wall.position.z)+n*1.1-along*14
  h.pivot.rotation=Vector3(-.19,atan2(-along.x,-along.z),0)
  await frames(40)
  await tap("jump")
  var ran=false
  for i in 30:
   await frames(1)
   ran=ran or h.state=="WallRun"
  var before=h.position.distance_to(Vector3(wall.position.x,h.position.y,wall.position.z))
  await tap("jump")
  await frames(15)
  check(ran,"traversal %d: wall run while sprinting beside a wall"%origin)
  check(h.position.distance_to(Vector3(wall.position.x,h.position.y,wall.position.z))>before+1,"traversal %d: jump kicks off the wall"%origin)
  Input.action_release("forward")
  Input.action_release("boost")
  h.reset()
