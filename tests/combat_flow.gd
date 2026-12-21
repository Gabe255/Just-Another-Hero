extends SceneTree
## Exercise the active patrol scene and its real attack listeners with fixed-step inputs.
var game
var h
var pair
var failed=0
var contacts=[]
var separation=0.0
var capture=OS.get_environment("COMBAT_CAPTURE")
var cam=Camera3D.new()

func _initialize():call_deferred("run")

func check(ok,label):
 print(("PASS " if ok else "FAIL ")+label)
 if not ok:failed+=1

func frames(n):
 for tick in n:await physics_frame

func press(action):
 Input.action_press(action)
 await physics_frame
 Input.action_release(action)

func ready_pair(origin):
 game.start(origin)
 game.tutorial.hide()
 pair=game.incident
 pair.timers=[8.,8.]
 h=game.hero
 h.position=Vector3(-3,0,-11.5)
 h.reset_physics_interpolation()
 await frames(4)
 contacts.clear()

func photo(label):
 if capture.is_empty():return
 var center=h.position+Vector3(0,1.19,-.63)
 cam.position=center+Vector3(3.62,.59,-1.04)
 if label.begins_with("dive"):
  center.y-=.6
  cam.position=center+Vector3(3.28,.68,-2.31)
 cam.look_at(center)
 cam.make_current()
 game.hud.hide()
 RenderingServer.render_loop_enabled=true
 await RenderingServer.frame_post_draw
 check(root.get_texture().get_image().save_png(capture.path_join(label+".png"))==OK,"capture "+label)
 h.camera.make_current()
 game.hud.show()
 RenderingServer.render_loop_enabled=false

func run():
 seed(132)
 if not capture.is_empty():RenderingServer.render_loop_enabled=false
 game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://flow-test-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 root.add_child(cam)
 cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 cam.fov=50
 game.hero.attack.connect(func(_action):
  contacts.append(h.combat.move)
  if h.combat.move in ["Jab","Counter","Comet"]:
   var hand=h.visual.hand(h.combat.hand())
   separation=hand.distance_to(pair.drones[0].position)
   print("CONTACT ",h.combat.move," separation_m=",snappedf(separation,.001)))
 for origin in 2:
  print("ORIGIN ",origin)
  await ready_pair(origin)
  await press("strike")
  await frames(5)
  check(separation<.58,"jab reaches drone")
  check(h.combat.pulse_time>0 and "PULSE" in game.visor.follow_up,"confirmed strike opens Pulse")
  await press("blast")
  await frames(9)
  check(contacts==["Jab","Pulse"] and h.fx.bolts.size()==2,"early Blast links to a dual discharge")
  check(pair.info.hp[0]==maxi(0,1-origin),"Pulse applies damage once")
  check(h.visual.hand("L").z<h.position.z-.3 and h.visual.hand("R").z<h.position.z-.3,"both palms extend")
  await photo("pulse"+str(origin))
  await ready_pair(origin)
  pair.timers[0]=.05
  Input.action_press("guard")
  await frames(6)
  check(h.combat.counter_time>0 and pair.info.hp[0]==2 and h.hp==100,"parry opens counter without taking damage")
  Input.action_release("guard")
  await press("strike")
  await frames(6)
  check(separation<.58,"counter reaches drone")
  check(contacts==["Counter"] and pair.info.hp[0]==0,"Counter finishes reflected drone")
  check(h.finish_punch>0,"finishing camera accent starts")
  await photo("counter"+str(origin))
  await frames(28)
  check(not pair.drones[0].visible and h.combat.counter_time==0 and h.finish_punch==0,"finisher shell clears and bonus is consumed")
  await ready_pair(origin)
  h.flying=true
  h.position=Vector3(-3,6.1,-8.7)
  await frames(2)
  await press("strike")
  await frames(4)
  check(h.combat.move=="Comet" and h.velocity.y< -5 and h.velocity.z< -5,"Comet dives from flight")
  await photo("dive"+str(origin))
  await frames(21)
  await photo("impact"+str(origin))
  check(separation<.58,"aerial fist reaches drone")
  check(contacts==["Comet"] and pair.info.hp[0]==2-origin,"air intercept hits once")
  check(h.flying and h.position.y>0 and h.position.y<1.2,"flight remains active above street")
  await ready_pair(origin)
  h.position=Vector3(-3,0,-7.2)
  await frames(29)
  await press("strike")
  await frames(1)
  var aim=h.lunge_to
  h.pivot.rotation.y=PI
  await press("blast")
  await frames(1)
  check(aim!=Vector3.ZERO and h.lunge_to==aim and h.combat.buffered=="blast","queued input never retargets an active swing")
  await press("dash")
  await frames(25)
  check(contacts.is_empty() and h.combat.move=="" and h.lunge_time<=0,"dash cancels approach and buffer")
 await ready_pair(0)
 h.position=Vector3(0,0,17)
 await press("strike")
 await frames(8)
 await press("blast")
 await frames(16)
 check(contacts==["Jab","Blast"],"a miss cannot earn Pulse")
 await ready_pair(0)
 pair.timers[0]=.35
 Input.action_press("guard")
 await frames(26)
 Input.action_release("guard")
 check(h.combat.counter_time==0 and pair.info.hp[0]==4,"early guard blocks without a counter")
 await ready_pair(0)
 h.controls.cfg.assists["combat targeting"]=false
 h.position=Vector3(-3,5,-9)
 h.flying=true
 await press("strike")
 await frames(9)
 check(h.position.distance_to(Vector3(-3,5,-9))<.05 and pair.info.hp[0]==4,"manual aim never forces an intercept")
 h.controls.cfg.assists["combat targeting"]=true
 await ready_pair(0)
 h.position=Vector3(-3,5,-9)
 h.flying=true
 await press("strike")
 await frames(3)
 await press("guard")
 await frames(20)
 check(contacts.is_empty() and h.combat.move=="" and pair.info.hp[0]==4,"guard cancels a dive before impact")
 await ready_pair(0)
 pair.timers[0]=.05
 Input.action_press("guard")
 await frames(66)
 Input.action_release("guard")
 await press("strike")
 await frames(7)
 check(contacts==["Jab"],"holding guard past the opportunity expires Counter")
 await ready_pair(0)
 pair.drones[1].position=pair.drones[0].position+Vector3.RIGHT*3.2
 await press("strike")
 await frames(6)
 await press("blast")
 await frames(11)
 check(pair.stun[1]>0 and pair.info.hp[1]==4 and game.combo==2,"Pulse staggers a second drone without duplicate score or damage")
 await ready_pair(0)
 h.position=Vector3(10,5,-11)
 pair.drones[0].position=Vector3(15,5,-11)
 h.pivot.rotation.y=-PI/2
 h.flying=true
 await press("strike")
 await frames(15)
 check(h.lunge_to==Vector3.ZERO and pair.info.hp[0]==4 and h.position.x<11,"opaque walls block aerial assists and damage")
 await ready_pair(0)
 h.controls.cfg.effects=false
 pair.info.hp[0]=1
 await press("strike")
 await frames(5)
 check(pair.info.hp[0]==0 and Engine.time_scale==1 and h.fx.count==0 and h.shake==0 and h.finish_punch==0,"effects off still hits without hit-stop or particles")
 game.queue_free()
 # Fixed-step headless runs can outrun the audio thread at shutdown.
 var deadline=Time.get_ticks_msec()+180
 while Time.get_ticks_msec()<deadline:
  OS.delay_msec(5)
  await process_frame
 print("FLOW FAILURES ",failed)
 quit(1 if failed else 0)
