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
 check(h.fists[1].rotation.x>1,"blast arm pose")
 var t=Time.get_ticks_usec()
 await frames(300)
 print("300 headless physics ticks wall ms ",(Time.get_ticks_usec()-t)/1000.0)
 var f=FileAccess.open(saved.path,FileAccess.WRITE)
 f.store_string('{"version":999}')
 f.close()
 check(saved.read() and saved.error!="" and not saved.write(),"unknown version retained and backup recovered")
 print("FAILURES ",failures)
 g.get_tree().quit(int(failures>0))
