extends SceneTree
## The other heroes: catching crooks on their own beat, and turning up in long fights without being asked.
var g
var c
var h
var ev
var net
var failed=0
func _initialize():call_deferred("run")
func check(ok,name):
 if ok:print("PASS ",name)
 else:
  failed+=1
  print("FAIL ",name)
func until(test,limit):
 for i in limit:
  if test.call():return true
  await physics_frame
 return false
func near(who):
 var a=net.partners[who].actor
 h.position=Vector3(a.position.x+7,.1,a.position.z+3)
 h.velocity=Vector3.ZERO
 h.reset_physics_interpolation()

func run():
 g=load("res://patrol.tscn").instantiate()
 g.profile.path="user://heroes-%d.json"%Time.get_ticks_usec()
 root.add_child(g)
 g.start(0)
 g.tutorial.hide()
 g.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
 for i in 30:await physics_frame
 if g.page!="":g.menu("")
 c=g.city
 h=g.hero
 ev=c.events
 ev.cool=9999
 net=c.hero_network
 # Left alone, somebody nearby finds work without any help from the test.
 near("Rubberband")
 net.bust.rest=0
 check(await until(func():return net.bust.who!="",900),"stand near a hero and he goes to work (%s)"%net.bust.who)
 check(await until(func():return net.bust.who=="" or net.bust.stage=="after",900) and net.partners.values().all(func(p):return p.state!="busy"),"and goes back on patrol when it's done")
 for who in net.bust.WAY:
  net.bust.clear()
  net.bust.rest=999
  near(who)
  for i in 5:await physics_frame
  var began=false
  for i in 400: # wait for him to walk past somewhere open
   began=net.bust.begin(who)
   if began:break
   near(who)
   await physics_frame
  var fought=await until(func():return net.bust.stage=="down",600)
  var crook=net.bust.crook
  var over=await until(func():return net.bust.stage=="after",400)
  check(began and fought and over and is_instance_valid(crook) and (who=="Frostbite" and is_instance_valid(net.bust.ice) or crook.state=="sit") and absf(crook.position.y-net.bust.ground_y)<.1 and net.partners[who].state=="patrol",
   "%s catches his crook (%s %s %s)"%[who,began,fought,over])
 net.bust.clear()
 # A fight that drags on.
 var came=[]
 for round in 2:
  h.position=Vector3(0,.1,10)
  ev.open("ambush")
  ev.gang.wake()
  for i in 720:
   await physics_frame
   h.hp=100
   for t in ev.gang.standing():t.hp=9
   h.position=ev.gang.center+Vector3(0,.1,5)
   if net.guest!="":break
  came.append(net.guest)
  ev.clear()
  ev.cool=9999
  await until(func():return net.guest=="",600)
 check(came.count("")==1,"a hero joins every other long fight without being called (%s)"%[came])
 print("Hero failures ",failed)
 quit(1 if failed else 0)
