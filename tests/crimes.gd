extends SceneTree
## The new wave of crimes, played start to finish. ONLY=a,b plays just those.
var g
var c
var h
var ev
var failed=0

func _initialize():call_deferred("run")
func check(ok,name):
 if ok:print("PASS ",name)
 else:
  failed+=1
  print("FAIL ",name)
func wait(k):
 for i in k:await physics_frame
# Finishers slow time down in real seconds, so wait for the thing itself.
func until(test,limit=4000):
 for i in limit:
  if test.call():return true
  await physics_frame
 return false
func put(p):
 h.position=p
 h.velocity=Vector3.ZERO
 h.reset_physics_interpolation()
# Play until the current call is over.
func ends(kind,limit=700):
 for i in limit:
  h.hp=100
  if ev.active!=kind:break
  if ev.gang and not ev.gang.quiet and i%6==0 and not ev.gang.standing().is_empty():ev.gang.hurt(ev.gang.standing()[0],30,Vector3.RIGHT,true)
  await physics_frame
 return ev.last_kind==kind and ev.last_result=="success"

func run():
 g=load("res://patrol.tscn").instantiate()
 g.profile.path="user://crimes-%d.json"%Time.get_ticks_usec()
 root.add_child(g)
 await wait(20)
 g.start(0)
 g.tutorial.hide()
 c=g.city
 h=g.hero
 ev=c.events
 g.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
 ev.cool=9999
 await wait(10)
 var only=OS.get_environment("ONLY")
 for t in ["snatch","countdown","streetrace","skyheist","turfwar","rampage","bank","endings"]:
  if only=="" or t in only.split(","):await call(t)
 print("Crime failures ",failed)
 quit(1 if failed else 0)

func snatch():
 put(Vector3(2,.1,-10))
 ev.open("snatch")
 await wait(5)
 var from=ev.job.thief.position
 await wait(120)
 check(ev.job.thief.position.distance_to(from)>8,"snatch: he skates away")
 check(not g.foes().is_empty(),"snatch: you can aim at him")
 put(ev.job.thief.position+Vector3(1,.1,0))
 check(ev.use_prompt(h)=="Grab him","snatch: grab in reach")
 ev.use(h)
 check(await ends("snatch"),"snatch: bag back")

func countdown():
 ev.open("countdown")
 await wait(3)
 check(ev.job.bombs.size()==4,"countdown: four bombs")
 for i in 4:
  var b=ev.job.todo()[0]
  put(b.n.position+Vector3(-signf(b.n.position.x)*1.2,.1,0))
  await wait(2)
  check(ev.use_prompt(h)=="Grab the bomb","countdown: bomb %d in reach"%i)
  ev.use(h)
  await wait(2)
  check(h.carrying and ev.use_prompt(h)=="","countdown: carried, too low to throw")
  h.flying=true
  put(Vector3(0,40,0))
  await wait(2)
  check(ev.use_prompt(h)=="Let it fly!","countdown: high enough")
  ev.use(h)
  await wait(4)
 h.flying=false
 check(await ends("countdown"),"countdown: city clean")
 ev.open("countdown")
 await wait(2)
 ev.job.left=.05
 await wait(10)
 check(ev.last_kind=="countdown" and ev.last_result=="fail","countdown: the clock is real")

func streetrace():
 ev.open("streetrace")
 await wait(200)
 var p=ev.job.cars[0].n.position
 await wait(60)
 check(ev.job.cars[0].n.position.distance_to(p)>8,"race: they drive")
 for i in 1500:
  for car in ev.job.cars:if absf(absf(car.n.position.x)-40)>6 and absf(absf(car.n.position.z+1)-41.5)>6:failed+=1
  if i%4==0:await physics_frame
  if ev.active!="streetrace":break
 check(failed==0,"race: they stay on the avenues")
 var c0=ev.job.racing()[0]
 h.hp=100
 Input.action_press("guard")
 for i in 90:
  put(c0.n.position+c0.way*3+Vector3.UP*.1)
  await physics_frame
  if c0.hp<=0:break
 Input.action_release("guard")
 check(c0.hp<=0 and h.hp==100,"race: planted feet stop a car")
 for car in ev.job.racing():
  for i in 12:
   if car.hp>0:
    put(car.n.position+Vector3(2.4,.4,0))
    ev.job.hit("strike")
 check(ev.job.racing().is_empty(),"race: the others wrecked by hand")
 check(await ends("streetrace"),"race: over")

func skyheist():
 ev.open("skyheist")
 await wait(3)
 for i in 12:
  if ev.job.stage>0:break
  h.flying=true
  put(ev.job.clamp_.position+Vector3(0,-1,2))
  ev.job.hit("strike")
  await wait(2)
 check(ev.job.stage==1,"sky heist: clamp broken")
 await wait(20)
 put(ev.job.vault.position+Vector3(0,-2,1))
 check(ev.use_prompt(h)=="CATCH IT","sky heist: catch in reach")
 ev.use(h)
 await wait(5)
 check(h.carrying,"sky heist: hands full of bank")
 put(Vector3(-20,.4,-52))
 h.flying=false
 for i in 200:
  if ev.job.stage==3:break
  await physics_frame
 check(ev.job.stage==3 and ev.gang!=null and h.haul==0,"sky heist: set down, the Suits object")
 check(await ends("skyheist"),"sky heist: vault home")
 ev.open("skyheist")
 await wait(3)
 ev.job.hp=1
 h.flying=true
 put(ev.job.clamp_.position+Vector3(0,-1,2))
 ev.job.hit("strike")
 put(Vector3(0,40,0))
 check(not await ends("skyheist",1200) and ev.last_result=="fail","sky heist: a dropped vault is a dropped vault")
 h.flying=false

func turfwar():
 put(Vector3(40,.1,30))
 ev.open("turfwar")
 await wait(4)
 check(ev.gang.thugs.size()==6,"turf war: two crews")
 check(await ends("turfwar",1500) and ev.job==null,"turf war: both waves down")

func rampage():
 ev.open("rampage")
 h.flying=true
 put(Vector3(40,30,-20))
 var start=ev.job.at
 await wait(260)
 var j=ev.job
 check(j.at.distance_to(start)>3,"rampage: it walks")
 for l in j.legs:check(l.foot.position.distance_to(l.plant+Vector3.UP*.7)<.6,"rampage: feet meet the ground")
 # Each attack happens and can hurt.
 h.flying=false
 put(j.legs[0].plant+Vector3(3,.1,3))
 h.invulnerable=0
 h.hp=100
 h.set_physics_process(false)
 j.wind_stomp()
 for i in 70:await physics_frame
 check(h.hp<100,"rampage: the stomp hurts up close")
 h.hp=100
 h.invulnerable=0
 put(j.at+j.ahead()*8+Vector3.UP*.1)
 j.wind_swing()
 for i in 100:await physics_frame
 check(h.hp<100,"rampage: the wrecking ball hurts")
 h.set_physics_process(true)
 var tries=0
 while j.done<=0 and tries<80:
  tries+=1
  h.hp=100
  h.invulnerable=1
  h.flying=true
  var w=j.weak()
  if not w.is_empty():
   put(w[0]+Vector3(0,-1,0)-j.ahead()*2)
   ev.hit("strike")
  await wait(3)
 check(j.done>0,"rampage: knees, then the engine")
 h.flying=false
 var out=await until(func():return ev.active!="rampage" or j.driver!=null,900)
 check(out and ev.active=="rampage","rampage: the driver gives up")
 check(await ends("rampage"),"rampage: over")

func bank():
 h.flying=false
 put(Vector3(-20,.2,38))
 ev.open("bank")
 await wait(5)
 var j=ev.job
 check(ev.gang.quiet and ev.gang.thugs.size()==5 and j.people.size()==3,"bank: a crew, three people, nobody has seen you")
 check(ev.gang.thugs.all(func(t):return h.ray(t.n.position+Vector3.UP*.4,t.n.position+Vector3.UP*1.7).is_empty()),"bank: nobody stands inside a wall")
 var from=j.chase.van.position
 await wait(60)
 check(j.chase.van.position==from,"bank: the van waits")
 for t in ev.gang.thugs:ev.gang.hurt(t,30,Vector3.RIGHT,true)
 check(await until(func():return j.stage==2,900),"bank: the last one makes a run for the van")
 await wait(150)
 check(j.chase.van.position.distance_to(from)>15 and j.bags[0].position.distance_to(j.chase.van.position)<5,"bank: it turns into a car chase, bags on the roof")
 check(not j.chase.van.position.y>1,"bank: van on the road")
 j.chase.damage(30,j.chase.van.position)
 check(await until(func():return ev.active!="bank",900) and ev.last_result=="success","bank: money back")
 # The quick way: catch him on the pavement.
 ev.open("bank")
 await wait(3)
 j=ev.job
 for t in ev.gang.thugs:ev.gang.hurt(t,30,Vector3.RIGHT,true)
 await until(func():return j.boss!=null,600)
 put(j.boss.position+Vector3(1.6,.1,0))
 check(ev.job.hit("strike"),"bank: caught on the pavement")
 check(await until(func():return ev.active!="bank",900) and ev.last_result=="success" and j==j,"bank: no chase needed")

# The second and third time a call comes in, it doesn't end where it used to.
func endings():
 put(Vector3(0,.1,14))
 c.data.done["ambush"]=1
 ev.open("ambush")
 ev.gang.wake()
 await wait(5)
 var body=ev.gang.thugs[0].n.visual.model.scene_file_path
 check(not body.contains("RobberOlive"),"street fights bring a real crew")
 while ev.job==null and ev.active=="ambush":
  h.hp=100
  if not ev.gang.standing().is_empty():ev.gang.hurt(ev.gang.standing()[0],30,Vector3.RIGHT,true)
  await wait(6)
 check(ev.active=="ambush" and ev.job.muscles.standing().size()==3 and ev.job.objective().begins_with("They brought friends"),"second time: backup turns up")
 check(await ends("ambush",1500) and int(c.data.done.ambush)==2,"and the call closes once they're down")
 put(Vector3(0,.1,14))
 c.data.done["lost_property"]=2
 ev.open("lost_property")
 await wait(3)
 var money=int(c.data.money)
 h.hp=40
 ev.finish("success","Bag returned.")
 check(ev.active=="lost_property" and ev.job.fan!=null,"third time: somebody runs up")
 check(await until(func():return ev.active=="",900) and int(c.data.money)>=money+20 and h.hp>=80,"with money and a snack")
 c.data.done["lost_property"]=2
 ev.open("lost_property")
 await wait(3)
 ev.finish("success","Bag returned.")
 put(Vector3(80,40,0))
 check(await until(func():return ev.active=="",60),"flying off closes the call too")
