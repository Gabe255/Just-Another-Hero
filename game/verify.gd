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
 Input.action_press("swing")
 await frames(25)
 check(h.cable.visible and h.position.y>1 and h.position.z<13,"swing lifts and travels")
 Input.action_release("swing")
 await frames(2)
 check(not h.cable.visible and h.velocity.length()>5,"release carries momentum")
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
  press.position=Vector2(864,432)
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
 finger(1,Vector2(880,440),true)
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
