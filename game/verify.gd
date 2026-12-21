extends RefCounted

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
 check(v.outfit==1 and v.rig.get_bone_count()==64 and v.rig.get_bone_pose_scale(v.ids["Wing.L"]).x>.9,"armored rig deploys wings")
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
 h.position=Vector3(0,0,-5)
 for i in 8:
  await tap("blast")
  await frames(26)
 check(g.incident.info.hp.max()==0,"Powered ranged combat first")
 h.position=Vector3(2,0,-16)
 await tap("use")
 g.incident.report()
 await frames(430)
 check(g.page=="done" and g.profile.data.rep==2,"reverse order completed")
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
 await frames(9)
 await tap("use")
 check(g.block.carried!=null and g.block.carried.position.y>2,"lift parked car")
 await tap("use")
 check(g.block.carried==null,"lower parked car")
 await tap("fly")
 Input.action_press("jump")
 await frames(35)
 check(h.position.y>4,"hold rise gains altitude")
 Input.action_release("jump")
 await tap("blast")
 check(h.visual.hand("R").z<h.position.z-.35,"blast extends rigged right hand")
 h.reset()
 h.position=Vector3(-1.4,.05,15)
 await frames(7)
 check(h.visual.outfit==0 and h.visual.rig.get_bone_count()==52,"powered rig")
 await tap("use")
 check(h.civilian and h.visual.outfit==2 and h.visual.model.scene_file_path.ends_with("Civilian.glb"),"booth switches to civilian rig")
 await tap("fly")
 check(not h.flying and saved.read() and saved.data.streetwear,"streetwear saved and flight disabled")
 g.start(0,true)
 await frames(7)
 check(h.civilian and h.visual.outfit==2,"civilian checkpoint")
 h.position=Vector3(-1.4,.05,15)
 await frames(6)
 await tap("use")
 check(not h.civilian and h.visual.outfit==0,"restore hero form")
 g.menu("select")
 g.index=g.options.find("Starting outfit")
 g.choose()
 check(g.street_start and h.visual.outfit==2 and g.portrait.current,"streetwear preview")
 g.index=g.options.find("Armored Hero    /    glide + heavy fists")
 g.choose()
 await frames(8)
 check(h.civilian and h.origin==1 and h.camera.current,"civilian start keeps selected hero and restores follow camera")
 h.position=Vector3(-1.4,.05,15)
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
 check(first<0 and first>-.102 and h.visual.gait=="Walk","simultaneous walk and filtered camera")
 await frames(10)
 check(abs(h.pivot.rotation.y+.102)<.001,"drag distance conserved")
 finger(2,Vector2(730,310),false)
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
 check(h.combat.move=="Jab","combo window expires")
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
 check(g.zone_name=="EVERGREEN PARK" and g.info.text.begins_with("EVERGREEN PARK"),"HUD names the district")
 h.position=Vector3(0,1,22)
 await frames(3)
 check(c.crowd.size()>=16 and g.block.people.is_empty() and c.crowd[0].visual.model.scene_file_path.ends_with("Civilian.glb"),"box pedestrians replaced by Civilian-rig humanoids")
 var traits={}
 var looks={}
 for n in c.crowd:
  traits[n.traits]=true
  looks[str(n.visual.model.find_children("*","MeshInstance3D",true,false)[0].get_surface_override_material(0))]=true
 check(traits.size()>=4,"crowd personalities vary")
 var outer={}
 for resident in c.crowd:
  if not resident.has_meta("district_route"):continue
  var entry=c.DISTRICT_ROUTES[int(resident.get_meta("district_route"))]
  outer[resident.home]=true
  check(dz.zone(resident.position)==resident.home,"resident stays in their assigned district")
  check(dz.zone(entry[2])==resident.home and dz.zone(entry[3])==resident.home,"district route endpoints are local")
  check(c.data.residents.has(resident.id),"outer district resident has persistent memory")
  check(not resident.path.is_empty(),"outer district resident has a walking routine")
 check(outer.size()==6 and c.crowd.size()==30,"six outer districts have twelve additional residents")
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
 check(fan.state=="react" and fan.bubble.text!="","NPC recognises the suited hero")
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
 # Robbery: stop, recover the cash, return it.
 var rep=g.profile.data.rep
 h.position=c.events.robber.position+Vector3(.8,0,0)
 c.events.hit("strike")
 check(c.events.stage==1 and c.events.robber.state=="sit","strike stops the fleeing robber")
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
 c.use()
 check(c.inside.place=="market" and h.position.z>390 and not g.block.district.visible and c.inside.cashier!=null,"Parkside Market interior loads with staff")
 await frames(20)
 check(c.inside.place=="market" and h.position.z>390,"interior stays loaded without a bounds reset")
 h.position=c.inside.spots.filter(func(x):return x.id=="shop")[0].p
 c.find_prompt()
 c.use()
 var money=c.data.money
 check(g.page=="city" and g.options[0].begins_with("Nova Cola"),"checkout opens the shop menu")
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
  check(g.chapter.stage==2 and g.city.inside.place=="","chapter apartment exit opens campus objective")
  g.hero.position=g.chapter.target()
  g.chapter.use()
  g.choose()
  check(g.chapter.stage==3 and g.chapter.target()==g.chapter.STATIONS[which],"origin-specific university assignment")
  g.hero.position=g.chapter.target()
  g.chapter.use()
  g.choose()
  check(g.chapter.lab_active and g.chapter.stage==7 and g.hero.bounds==g.cutscene.LAB,"walkable origin lab")
  g.hero.position=g.chapter.target()
  g.chapter.use()
  g.choose()
  check(g.chapter.stage==8,"fictional lab notes advance assignment")
  g.chapter.cleanup()
  check(not g.chapter.lab_active and g.hero.bounds==Vector3.ZERO,"lab cleanup restores outdoor bounds")
  g.menu("select")
  g.chapter.practice_pending=true
  g.chapter.after_origin(which)
  check(g.chapter.active and g.chapter.stage==4 and not g.hero.civilian,"origin practice starts with hero suit")
  g.hero.position=g.chapter.target()
  g.chapter.tick(.016)
  check(g.chapter.stage==5,"practice marker advances to flight prompt")
  g.chapter.end_practice()
  check(g.page=="" and not g.chapter.active and g.incident!=null,"practice hands off to first patrol")
 for which in [0,1]:
  g.page="cutscene"
  g.cutscene.play(which)
  await frames(2)
  check(g.cutscene.playing and g.get_viewport().get_camera_3d()==g.cutscene.cam and g.cutscene.layer.visible,"opening cutscene plays (origin %d)"%which)
  for i in 5:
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
  g._input(press)
  await frames(3)
  check(g.page=="" and g.incident and not g.cutscene.layer.visible and g.city.inside.place=="" and g.hero.visible and g.get_viewport().get_camera_3d()==g.hero.camera and g.hero.origin==which,"second press skips into gameplay (origin %d)"%which)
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
 for i in 3:g.story.advance()
 check(g.story.stage()==5 and g.page=="" and not g.story.scene_playing,"reveal restores gameplay and saves completion")
