extends Node3D
## Living city: district residents, city clock, interiors, Jordan, identity and emergencies.
const NPC=preload("res://npc.gd")
var inside=preload("res://interiors.gd").new()
var events=preload("res://events.gd").new()
var game
var block
var hero
var crowd=[]
var data={}
var jordan
var prompt=""
var action=""
var target_npc
var fridge_time=-999.0
var snack=-999.0
var think=0.0
var walk_light=false
var jordan_hour=-1
var hero_network=preload("res://hero_network.gd").new()
const DEFAULTS={"money":60,"pets":0,"petted":{},"items":{},"suspicion":0.0,"clock":1050.0,"day":1,"heard":[],"met":{},"visits":{},"covered":0,"last":"","bond":0,"done":{},"saved_corner":false,"event_history":[],"residents":{},"hero_met":{},"hero_network":{},"villains_beaten":0,"hero_relationships":{},"story":{},"nemesis":{},"grudges":0,"day_villain":0,"races":{},"comic_pages":[],"zones":{},"hideouts":[],"last_zone":"","fans":0,"powers":{},"look":{},"owned":[],"clothes":0,"disguised":0,"wear":{},"training":0,"gone":[],"name":"","learned":{},"grades":{},"derby":0,"plush":0,"pulse":0}
const BENCHES=[-19.0,10.0,29.0]
const DOORS=[[-1,0],[-1,1],[-1,2],[-1,3],[-1,4],[-1,6],[1,0],[1,1],[1,2],[1,3],[1,4],[1,5],[1,6]]
const NAMES=["Maya","Dev","Luis","Grace","Omar","Ines","Kofi","Hana","Pete","Zoe","Sam","Ruth","Malik","June","Arlo","Nadia","Ben","Yara"]
# Each segment lies on a clear authored walking corridor in districts.gd.
# Avoid crossing traffic, buildings, the harbor fence and park pond.
const DISTRICT_ROUTES=[
 ["CENTRAL DISTRICT","Amir",Vector3(-75.6,0,-54),Vector3(-75.6,0,-75)],
 ["CENTRAL DISTRICT","Tess",Vector3(-84.4,0,-55),Vector3(-84.4,0,-74)],
 ["THE STRIP","Jules",Vector3(72.5,0,-55),Vector3(72.5,0,-105)],
 ["THE STRIP","Rina",Vector3(87.5,0,-57),Vector3(87.5,0,-107)],
 ["IRON HARBOR","Hector",Vector3(76.8,0,-30),Vector3(76.8,0,-6)],
 ["IRON HARBOR","Dara",Vector3(77.1,0,16),Vector3(77.1,0,31)],
 ["BAYVIEW","Ellis",Vector3(86.6,0,51),Vector3(86.6,0,74)],
 ["BAYVIEW","Marisol",Vector3(77.4,0,90),Vector3(77.4,0,112)],
 ["EVERGREEN PARK","Finn",Vector3(-.8,0,57),Vector3(-.8,0,114)],
 ["EVERGREEN PARK","Leila",Vector3(-30,0,70),Vector3(-6,0,70)],
 ["UNIVERSITY DISTRICT","Imani",Vector3(-82,0,65),Vector3(-82,0,101)],
 ["UNIVERSITY DISTRICT","Noah",Vector3(-99,0,82),Vector3(-65,0,82)],
 ["CENTRAL DISTRICT","Priya",Vector3(-70,0,-76),Vector3(-52,0,-76)],
 ["CENTRAL DISTRICT","Walt",Vector3(-12,0,-53),Vector3(4,0,-53)],
 ["CENTRAL DISTRICT","Bea",Vector3(-10,0,-49),Vector3(-10,0,-60)],
 ["THE STRIP","Cam",Vector3(73.6,0,-100),Vector3(73.6,0,-60)],
 ["THE STRIP","Lola",Vector3(86.6,0,-90),Vector3(86.6,0,-62)],
 ["IRON HARBOR","Gus",Vector3(94,0,36),Vector3(110,0,36)],
 ["BAYVIEW","Theo",Vector3(108,0,52),Vector3(108,0,62)],
 ["BAYVIEW","Rosa",Vector3(77,0,112),Vector3(77,0,94)],
 ["EVERGREEN PARK","Mina",Vector3(-24,0,60),Vector3(-24,0,106)],
 ["EVERGREEN PARK","Oscar",Vector3(8,0,76),Vector3(8,0,108)],
 ["EVERGREEN PARK","Birdie",Vector3(28,0,76),Vector3(12,0,90)],
 ["UNIVERSITY DISTRICT","Sol",Vector3(-82,0,100),Vector3(-82,0,68)],
 ["UNIVERSITY DISTRICT","Wren",Vector3(-56,0,48),Vector3(-72,0,48)],
 ["UNIVERSITY DISTRICT","Kit",Vector3(-102,0,46),Vector3(-90,0,46)]
]
# Passers-by: strangers who keep whichever pavement you are near busy. [from, to]
const WAYS=[[Vector3(33.6,0,-36),Vector3(33.6,0,34)],[Vector3(45.8,0,-36),Vector3(45.8,0,34)],[Vector3(46.8,0,46),Vector3(46.8,0,74)],[Vector3(-33.6,0,-36),Vector3(-33.6,0,34)],[Vector3(-46.4,0,-36),Vector3(-46.4,0,34)],
 [Vector3(-74,0,47.9),Vector3(74,0,47.9)],[Vector3(28,0,33.8),Vector3(74,0,33.8)],[Vector3(-74,0,-48.7),Vector3(48,0,-48.7)],[Vector3(-74,0,-35.3),Vector3(-14,0,-35.3)],[Vector3(-74,0,-88.4),Vector3(42,0,-88.4)],[Vector3(-74,0,-75.6),Vector3(42,0,-75.6)],
 [Vector3(46,0,75.8),Vector3(108,0,75.8)],[Vector3(46,0,88.2),Vector3(108,0,88.2)],[Vector3(-86.4,0,-110),Vector3(-86.4,0,-48)],[Vector3(-73.6,0,-110),Vector3(-73.6,0,-48)],[Vector3(75.8,0,-33),Vector3(75.8,0,33)],[Vector3(72.2,0,-50),Vector3(72.2,0,-114)],[Vector3(87.8,0,-50),Vector3(87.8,0,-114)],
 [Vector3(6.3,0,-76),Vector3(6.3,0,-48)],[Vector3(33.6,0,-76),Vector3(33.6,0,-48)],[Vector3(-46.4,0,-76),Vector3(-46.4,0,-48)]]
const PASSERS=["Marcus","Yuki","Greta","Tomas","Anya","Deshawn","Mei","Colin","Zara","Ravi","Lena","Otis"]
const MURAL=[Vector3(45.7,0,18.5),Vector3(45.7,0,25.5)]
const DISTRICT_LINES={
 "WESTBROOK":["Busy today. I like it busy.","Good coffee on Loop Street, if you haven't tried it."],
 "EAST AVENUE":["Every time that kid in the suit does something good, I come back with more paint.","It's not finished. Neither are they."],
 "CENTRAL DISTRICT":["Everybody's in a hurry downtown.","The plaza's a good place to clear your head."],
 "THE STRIP":["The arcade is packed after class.","The whole street lights up after sunset."],
 "IRON HARBOR":["The harbor shifts start early.","It's quieter here when the cargo crews leave."],
 "BAYVIEW":["The sea breeze is nice today.","I like walking through the neighborhood before dinner."],
 "EVERGREEN PARK":["A walk through the park always helps.","I hope the bandshell has another concert soon."],
 "UNIVERSITY DISTRICT":["I'm heading toward the quad.","The library gets busy around exam season."]
}
const ITEMS={"cola":["Nova Cola",3,15],"sandwich":["Turkey sandwich",6,30],"flowers":["Sunflowers",12,0],"comic":["Volt Runners #12",5,0],
 "fog":["Harbor Fog",5,35],"latte":["Oat latte",4,20],"croissant":["Croissant",3,15],"noodles":["Instant noodles",2,10],"batteries":["Batteries",4,0],
 "patch":["First aid kit",9,60],"tea":["Ginger tea",3,20],"drops":["Throat drops",2,5],"novel":["Used detective novel",6,0]}
const MENUS={"market":["cola","sandwich","flowers","comic"],"coffee":["fog","latte","croissant"],"corner":["noodles","batteries","cola"],
 "pharmacy":["patch","tea","drops"],"books":["novel","comic","tea"]}

func setup(g):
 game=g
 block=g.block
 hero=g.hero
 add_child(inside)
 inside.block=block
 inside.game=g
 add_child(events)
 events.setup(self)
 add_child(hero_network)
 hero_network.setup(self)
 for i in NAMES.size():
  var n=NPC.new()
  add_child(n)
  n.setup(100+i,NAMES[i],-1,NPC.crowd_asset(100+i))
  n.said.connect(speak)
  var s=-1 if i%2 else 1
  n.position=Vector3(s*lane(s,1),0,-26+i*3.0)
  n.home=str(s)
  crowd.append(n)
  plan(n)
 # Keep the original Westbrook crowd indices stable for existing tests and saves.
 for i in DISTRICT_ROUTES.size():
  var entry=DISTRICT_ROUTES[i]
  var n=NPC.new()
  add_child(n)
  n.setup(200+i,entry[1],-1,NPC.crowd_asset(200+i))
  n.said.connect(speak)
  n.home=entry[0]
  n.set_meta("district_route",i)
  n.position=entry[2].lerp(entry[3],.25 if i%2==0 else .75)
  n.set_tier(2)
  crowd.append(n)
  plan(n)
 for i in PASSERS.size()+1:
  if i<PASSERS.size() and i>=6 and preload("res://patrol.gd").lite():continue
  var n=NPC.new()
  add_child(n)
  n.setup(400+i*3,PASSERS[i] if i<PASSERS.size() else "Mika",-1,"res://assets/street_npcs/%s.glb"%["PedCommuter","PedStudent","PedJogger","PedCommuter","PedElder","PedCommuter"][i%6])
  n.said.connect(speak)
  n.set_meta("district_route",-1)
  n.set_meta("way",MURAL if i==PASSERS.size() else WAYS[i])
  n.home="EAST AVENUE" if i==PASSERS.size() else "WESTBROOK"
  n.position=n.get_meta("way")[0]
  n.set_tier(2)
  crowd.append(n)
  plan(n)
 jordan=NPC.new()
 add_child(jordan)
 jordan.setup(7,"Jordan",0)
 jordan.position=Vector3(-10.9,0,-27.2)
 jordan.state="phone"
 jordan.timer=1e9

func speak(n,line,duration):
 if inside.place!="" or hero.position.distance_to(n.position)>9:return
 var rank=3 if n.state=="talk" else (1 if n.get_parent()!=self else 0)
 game.subtitle(n.id,line,maxf(duration,3),rank)

func load_state(saved):
 data=DEFAULTS.duplicate(true)
 for k in saved:
  if data.has(k) and typeof(saved[k])==typeof(data[k]) or data.has(k) and typeof(data[k]) in [TYPE_INT,TYPE_FLOAT] and typeof(saved[k]) in [TYPE_INT,TYPE_FLOAT]:
   data[k]=saved[k]
 data.money=int(data.money)
 data.day=int(data.day)
 data.covered=int(data.covered)
 data.bond=int(data.bond)
 for resident in crowd:
  var saved_memory=data.residents.get(resident.id,{})
  resident.memory=saved_memory.duplicate(true) if saved_memory is Dictionary else {}
  data.residents[resident.id]=resident.memory
 # Restore narrative context without resurrecting a completed incident.
 events.last_kind=""
 events.last_result=""
 var previous=str(data.last).split(":",false)
 if previous.size()==2 and previous[0] in events.TITLES and previous[1] in ["success","fail"]:
  events.last_kind=previous[0]
  events.last_result=previous[1]

func hour():
 return int(data.clock/60.0)%24

func time_text():
 return "DAY %d  %02d:%02d"%[data.day,hour(),int(data.clock)%60]

func lane(s,dir):
 return 10.55 if dir*s>0 else 11.3

func side_of(n):
 return -1 if n.position.x<0 else 1

func plan(n):
 if n.has_meta("district_route"):
  var entry=DISTRICT_ROUTES[int(n.get_meta("district_route"))] if not n.has_meta("way") else [0,0]+n.get_meta("way")
  var goal=entry[3] if n.position.distance_squared_to(entry[2])<n.position.distance_squared_to(entry[3]) else entry[2]
  n.go([goal])
  n.set_meta("next","district_pause")
  return
 var s=side_of(n)
 var r=randf()
 # Bias existing destinations by personality and time, rather than identical random walks.
 var h=int(data.get("clock",1050.0)/60.0)%24
 if n.traits=="busy" and h>=7 and h<10:r=lerpf(r,.38,.5)
 elif n.traits=="chatty" and h>=16 and h<21:r=lerpf(r,.25,.5)
 elif n.traits=="nervous" and h>=21:r=lerpf(r,.1,.5)
 var z=n.position.z
 n.state="walk"
 if r<.18:
  var door=DOORS[randi()%DOORS.size()]
  if door[0]==s:
   var dz=door[1]*10-30.0
   n.go(route(n,Vector3(s*11.7,0,dz)))
   n.set_meta("next","inside")
   return
 if r<.32:
  var bz=BENCHES[randi()%3]
  n.go(route(n,Vector3(s*9.6,0,bz)))
  n.set_meta("next","bench")
  return
 if r<.42 and s>0:
  n.go(route(n,Vector3(11.3,0,randf_range(17,19.5))))
  n.set_meta("next","bus")
  return
 if r<.56:
  n.go(route(n,Vector3(s*9.25,0,-3+randf_range(-1,1))))
  n.set_meta("next","curb")
  return
 var goal=clampf(z+randf_range(-26,26),-27,28)
 n.go(route(n,Vector3(s*lane(s,sign(goal-z)),0,goal)))
 n.set_meta("next","phone" if randf()<.25 else "")

func route(n,goal):
 var s=side_of(n)
 var x=s*lane(s,sign(goal.z-n.position.z))
 return [Vector3(x,0,n.position.z),Vector3(x,0,goal.z),goal]

func arrive(n):
 var next=n.get_meta("next","")
 n.set_meta("next","")
 var s=side_of(n)
 match next:
  "district_pause":
   n.state="phone" if n.traits in ["busy","chatty"] else "wait"
   n.focus=n.position+Vector3(0,0,1)
   var night=hour()>=22 or hour()<6
   n.timer=randf_range(12,22) if night else randf_range(3,9)
  "inside":
   n.state="inside"
   n.visible=false
   n.timer=randf_range(6,18)
   n.position.x=s*11.2
   n.remember("shopped")
  "bench":
   n.state="sit"
   n.position.x=s*9.62
   n.focus=Vector3(0,0,n.position.z)
   n.timer=randf_range(10,24)
  "bus":
   n.state="phone" if randf()<.5 else "wait"
   n.focus=Vector3(0,0,n.position.z)
   n.timer=randf_range(12,26)
  "curb":
   n.state="wait"
   n.focus=Vector3(-s*10,0,n.position.z)
   n.timer=40
   n.set_meta("crossing",true)
  "phone":
   n.state="phone"
   n.focus=n.position+Vector3(0,0,1)
   n.timer=randf_range(4,9)
  _:plan(n)

func walkers():
 var out=[]
 for n in crowd:
  if not n.has_meta("district_route") and absf(n.position.x)<8.9 and n.state in ["walk","flee"]:out.append(n.position)
 return out

func tick(dt,allow_events):
 data.clock+=dt
 if inside.place=="":block.daylight(data.clock)
 if data.clock>=1440:
  data.clock-=1440
  data.day+=1
 data.suspicion=maxf(0.0,data.suspicion-dt/60.0)
 walk_light=block.district.clock>=11 and block.district.clock<12.2
 var view=hero.camera.global_position
 var inside_now=inside.place!=""
 if inside_now:inside.tick(dt)
 var near=12.0 if preload("res://patrol.gd").lite() else 20.0 # browser/iPad: full animation only close up
 var far=30.0 if preload("res://patrol.gd").lite() else 42.0
 if not inside_now:restock()
 for n in crowd:
  var d=view.distance_to(n.global_position)
  n.set_tier(2 if inside_now else (0 if d<near else (1 if d<far else 2)))
  if not n.has_meta("district_route") and n.state=="wait" and n.has_meta("crossing"):
   if not walk_light:
    n.timer=maxf(n.timer,1.0)
   if walk_light:
    n.remove_meta("crossing")
    var s=side_of(n)
    n.go([Vector3(-s*9.25,0,n.position.z)],1.9)
    n.set_meta("next","crossed")
  if n.tick(dt):
   if n.get_meta("next","")=="crossed":
    n.set_meta("next","")
    n.speed=randf_range(1.15,1.6)
   if n.get_meta("next","")!="":arrive(n)
   else:plan(n)
 block.walkers=walkers()
 schedule_jordan()
 jordan.set_tier(2 if inside_now or not jordan.visible else (0 if view.distance_to(jordan.global_position)<25 else 1))
 if jordan.visible:jordan.tick(dt)
 think-=dt
 if think<=0 and not inside_now:
  think=.25
  react()
 events.tick(dt,allow_events and not inside_now or events.active!="")
 hero_network.tick(dt,allow_events and not inside_now)
 find_prompt()

func schedule_jordan():
 var at_work=hour()>=10 and hour()<17
 jordan.visible=at_work and inside.place==""
 if inside.place=="apartment" and jordan_hour!=hour():
  jordan_hour=hour()
  home_jordan()

func home_jordan():
 for n in inside.people.duplicate():
  if n.id=="Jordan":
   inside.people.erase(n)
   n.queue_free()
 var h=hour()
 if h>=10 and h<17:return
 var spot=[Vector3(-6.6,0,2.4),"wait",Vector3(-7.3,0,1.4)]
 if h>=17 and h<22:spot=[Vector3(1.5,0,4.3),"sit",Vector3(1.5,0,-.7)]
 elif h>=22:spot=[Vector3(3,0,-5.7),"sit",Vector3(3,0,-6.6)]
 elif h<7:spot=[Vector3(7,0,-5),"sleep",Vector3(7,0,-7)]
 var n=inside.person(7,"Jordan",spot[0],spot[1],spot[2],0)
 if spot[1]=="sleep":
  n.state="wait"
  n.rotation=Vector3(-PI/2,PI,0)
  n.position.y=.7
  n.set_meta("asleep",true)

# Move one stranger who is out of sight to a pavement near the hero. Never pops anybody into view.
var next_passer=0
func restock():
 next_passer=wrapi(next_passer+1,0,crowd.size())
 var n=crowd[next_passer]
 var flat=Vector3(1,0,1)
 if not n.has_meta("way") or n.home=="EAST AVENUE" or (n.position-hero.position*flat).length()<58:return
 for i in 6:
  var way=WAYS[randi()%WAYS.size()]
  var line=way[1]-way[0]
  var p=way[0]+line*clampf((hero.position-way[0]).dot(line)/line.length_squared()+randf_range(-50,50)/line.length(),0,1)
  var d=(p-hero.position*flat).length()
  if d<14 or d>56 or d<44 and hero.camera.is_position_in_frustum(p+Vector3.UP):continue
  n.position=p
  n.set_meta("way",way)
  n.home=block.districts.zone(p)
  if not DISTRICT_LINES.has(n.home):n.home="WESTBROOK"
  n.state="walk"
  n.timer=0
  plan(n)
  return

func react():
 var dangers=[]
 if events.danger().size()>0:dangers.append(events.danger())
 for car in block.wild:if car.linear_velocity.length()>2:dangers.append([car.position,7.0])
 if game.incident and not game.incident.info.closed and game.incident.info.hp.max()>0:dangers.append([Vector3(0,0,-13),9.0])
 var suit=not hero.civilian
 for n in crowd:
  if n.tier>=2 or n.state=="inside":continue
  var d=n.position.distance_to(hero.position)
  var danger=[]
  for z in dangers:
   if danger.is_empty() or n.position.distance_to(z[0])-z[1]<n.position.distance_to(danger[0])-danger[1]:danger=z
  if not n.has_meta("district_route") and danger.size()>0 and n.position.distance_to(danger[0])<danger[1] and n.state!="flee":
   var away=signf(n.position.z-danger[0].z) if n.position.z!=danger[0].z else 1.0
   var s=side_of(n)
   if n.has_meta("crossing"):n.remove_meta("crossing")
   n.state="flee"
   n.path=[Vector3(s*lane(s,away),0,n.position.z),Vector3(s*lane(s,away),0,clampf(danger[0].z+away*(danger[1]+12),-28,29))]
   n.set_meta("next","phone")
   n.remember("emergency")
   if randf()<.35:n.say(["Run!","Get back!","Somebody call CityWatch!","Oh no no no"][randi()%4],2.2)
   continue
  if danger.size()>0 and n.state in ["walk","wait"] and n.position.distance_to(danger[0])<danger[1]+9 and randf()<.08:
   n.state="phone"
   n.focus=danger[0]
   n.timer=6
   n.say(["Is everyone okay?","Someone should call CityWatch.","I hope help is coming."][randi()%3],2.5)
   continue
  if suit and d<6.5 and n.state in ["walk","wait","phone"] and Time.get_ticks_msec()-int(n.get_meta("saw_hero",-99999))>25000:
   n.set_meta("saw_hero",Time.get_ticks_msec())
   n.state="react"
   n.focus=hero.position
   n.timer=2.6
   n.remember("hero")
   n.say(cheer(n),2.6)
  elif not suit and d<2.2 and data.suspicion>=60 and n.state=="walk" and randf()<.05:
   n.state="react"
   n.focus=hero.position
   n.timer=1.8
   n.say(["Wait... aren't you...? Nah.","You look like somebody.","Huh. Never mind."][randi()%3],2)

func cheer(n):
 var rep=game.profile.data.rep
 var seen=int(data.hero_met.get(n.id,0))
 if game.life.wanted:return ["You owe me a mailbox.","Oh no. Hide the benches.","My taxes paid for that hydrant!"][randi()%3]
 if game.life.gossip()!="" and randf()<.45:return game.life.gossip()
 if seen>2 and n.traits in ["fan","chatty"]:return ["You again! Hi!","My favorite hero!","Good to see you back."][randi()%3]
 if int(n.memory.get("helped",0))>0 and n.traits!="busy":return "Thanks for helping our neighborhood earlier."
 match n.traits:
  "fan":return ["NO WAY. Can I get a picture?","You're real!","Our city's hero!"][randi()%3] if rep>0 else "Whoa, a real hero?"
  "nervous":return ["Is something happening?","Please tell me nothing's exploding."][randi()%2]
  "skeptic":return ["Nice costume.","Who pays for your suit, anyway?","Cool. Do you fix potholes?"][randi()%3]
  "brave":return ["Need a hand? I'm stronger than I look.","Go get 'em!"][randi()%2]
  "busy":return ["Sorry, late for work!","Hi hero, bye hero."][randi()%2]
 return ["Hey! You're on the news!","Thanks for keeping the block safe."][randi()%2] if rep>0 else "Hi?"

func talk_line(n):
 var ledger=data.met if hero.civilian else data.hero_met
 var met=int(ledger.get(n.id,0))
 ledger[n.id]=met+1
 if not hero.civilian:
  if met>0 and n.traits=="skeptic":return "Still not sold on the suit. But I appreciate the help."
  return cheer(n)
 if n.has_meta("district_route"):
  var local_lines=DISTRICT_LINES[n.home]
  if met>0:return "Hey, good to see you around "+n.home.capitalize()+" again."
  return local_lines[randi()%local_lines.size()]
 var lines={"fan":["Did you see the hero today? I swear they waved at me.","I'm starting a fan page. Want in?"],
  "nervous":["Drones over the crossing again... I take the long way now.","Do you ever feel like this block is cursed?"],
  "skeptic":["Superheroes. Give it a month and they'll sell sneakers.","Nobody asks who fixes the damage."],
  "brave":["If anything happens, I'm calling CityWatch first.","Somebody's gotta look out for each other."],
  "busy":["Can't talk, my bus is in four minutes.","Do you know if Harbor Coffee is open?"],
  "chatty":["Mrs. Park says the market's raising prices again.","Jordan from 4B? He's a riot. You're his roommate, right?"]}
 var pool=lines.get(n.traits,["Hey."])
 if met>0:
  if n.traits=="busy":return "Hey, neighbor. Sorry, got somewhere to be."
  if n.traits=="nervous" and int(n.memory.get("emergency",0))>0:return "I hope today is quieter than the last time we talked."
  return ["Hey, it's you again.","Back for more small talk?","Good to see you, neighbor."][met%3]
 return pool[randi()%pool.size()]

func witnesses(at,radius):
 var count=0
 for n in crowd:
  if n.state!="inside" and n.position.distance_to(at)<radius:count+=1
 return count

func suspect(amount,line):
 data.suspicion=minf(100.0,data.suspicion+amount)
 game.notify(line)

func on_outfit_change(private):
 if private:return
 var seen=witnesses(game.block.BOOTH,3.4)
 if seen>0:suspect(8*seen,"Someone saw who walked into the booth. Suspicion +%d"%(8*seen))

func find_prompt():
 prompt=""
 action=""
 target_npc=null
 if block.carried:return
 if hero.carrying or not hero.is_on_floor():
  var p=events.use_prompt(hero)
  if p!="":
   prompt=p
   action="event"
  return
 if game.smash.loose_sign():
  prompt="Rip out the sign"
  action="sign"
  return
 var p=events.use_prompt(hero)
 if p!="":
  prompt=p
  action="event"
  return
 if game.smash.brawling():return # no small talk mid-fight
 if inside.place!="":
  for s in inside.spots:
   if hero.position.distance_to(s.p)<s.r:
    prompt=s.text
    action=s.id
    if s.id=="shop" and inside.place=="corner" and events.active=="robbery":prompt="Mr. Okafor is shaken   /   Talk"
    return
  for n in inside.people:
   if n.id=="Jordan" and hero.position.distance_to(n.global_position)<2.0:
    prompt="Let him sleep" if n.has_meta("asleep") else "Talk to Jordan"
    action="jordan"
    target_npc=n
    return
  return
 for id in inside.PLACES:
  if hero.position.distance_to(inside.door_point(id))<1.6:
   prompt="Enter   /   "+inside.PLACES[id][0]
   action="enter:"+id
   return
 if jordan.visible and hero.position.distance_to(jordan.position)<2.0:
  prompt="Talk to Jordan   /   on shift at All City Records"
  action="jordan"
  target_npc=jordan
  return
 var nearby_partner=hero_network.nearby_contact()
 if nearby_partner!="":
  prompt="Talk / "+nearby_partner
  action="partner:"+nearby_partner
  return
 var stall=game.scenes.near()
 if stall:
  prompt=stall[1]
  action="scene:"+stall[0]
  return
 var dog=game.critters.near()
 if dog:
  prompt="Pet "+dog.name
  action="pet"
  return
 for n in crowd:
  if n.tier==0 and n.state!="inside" and n.state!="flee" and hero.position.distance_to(n.position)<1.7:
   prompt="Talk   /   "+n.id
   action="talk"
   target_npc=n
   return

func use():
 if action=="":return false
 if action=="sign":
  game.smash.take()
  return true
 if action=="event":
  events.use(hero)
  return true
 if action.begins_with("scene:"):
  game.scenes.use(action.get_slice(":",1))
  return true
 if action.begins_with("partner:"):
  var who=action.trim_prefix("partner:")
  if hero_network.nearby_contact()==who:
   var line=hero_network.converse(who)
   game.dialog(who.to_upper(),[line],["Back to patrol"],func(_i,_a):game.menu(""))
  return true
 if action.begins_with("enter:"):
  var id=action.get_slice(":",1)
  if id=="apartment" and not hero.civilian:
   var seen=witnesses(inside.door_point(id),10)
   if seen>0:suspect(12,"%d people saw the hero walk into Westbrook Apartments."%seen)
  if id=="corner" and events.active=="robbery" and events.stage<2:
   game.notify("The store is locked down. Chase the robber!")
   return true
  data.visits[id]=int(data.visits.get(id,0))+1
  inside.open(id,hero)
  jordan_hour=-1
  street(false)
  schedule_jordan()
  game.notify(inside.PLACES[id][0])
  return true
 match action:
  "exit":
   if inside.place=="apartment" and not hero.civilian:
    var seen=witnesses(inside.door_point("apartment"),10)
    if seen>0:suspect(10,"Neighbors spotted the hero leaving 4B.")
   inside.leave(hero)
   street(true)
  "pet":game.critters.pet(game.critters.near())
  "talk":
   target_npc.state="talk"
   target_npc.focus=target_npc.get_parent().to_local(hero.global_position)
   target_npc.timer=4
   target_npc.say(talk_line(target_npc),4)
  "jordan":
   if target_npc.has_meta("asleep"):
    game.notify("Jordan's asleep. He mumbles something about pancakes.")
   else:jordan_menu()
  "shop","order":shop_menu()
  "sit":
   var rumor=["\"My cousin swears the hero's just some college kid.\"","\"The corner store got robbed last spring. Cops took forever.\"","\"They're filming a news segment on the crossing tomorrow.\"","\"Window washers on Loop St. never use harnesses. It's terrifying.\""]
   if data.suspicion>=50:rumor.append("\"Somebody said the hero lives on this block. In 4B, maybe?\"")
   game.dialog("OVERHEARD",[rumor[randi()%rumor.size()]],["Keep listening","Get up"],func(i,_a):
    if i==0:use()
    else:game.menu(""))
  "closet":
   game.change_outfit(true)
  "bed":
   var night=hour()>=20 or hour()<6
   if night:
    if hour()>=20:data.day+=1
    data.clock=8*60.0
   else:data.clock=fmod(data.clock+180,1440)
   hero.hp=100
   game.gear.patch_up()
   game.save()
   game.notify("Slept. Day %d, checkpoint saved."%data.day if night else "Power nap. +3 hours, checkpoint saved.")
   jordan_hour=-1
  "tv":game.dialog("WESTBROOK NEWS",news(),["Keep watching","Turn it off"],func(i,_a):
   if i==0:use()
   else:game.menu(""))
  "derby":game.derby.open()
  "claw":
   if data.money<2:game.notify("Two dollars. You do not have two dollars.")
   else:
    data.money-=2
    game.sfx.play("charge",1.2)
    if randf()<.3:
     data.plush+=1
     game.sfx.play("success")
     game.notify("It HELD! Plush #%d. That one goes on the shelf at home."%data.plush)
    else:game.notify(["It had it. It HAD it.","The claw closes like it's tired.","So close that a kid behind you says \"ohhh\"."][randi()%3])
  "sample":
   if data.clock-snack<60 and data.clock>=snack:game.notify("Rosa is watching. One per person.")
   else:
    snack=data.clock
    hero.hp=mini(100,hero.hp+8)
    game.notify(["An orange slice. +8 HP. Best part of the day.","A cube of cheese on a toothpick. +8 HP."][randi()%2])
  "cat":
   game.sfx.play("land",1.9,-10)
   game.notify(["It lets you. High honor.","Purring. Very loud. Slightly judgmental.","It rolls over. This is a trap.","The cat opens one eye. You may continue."][randi()%4])
  "pulse":
   data.pulse+=1
   game.dialog("PULSE CHECK",[["The needle goes all the way around. Twice.","The screen prints a tiny lightning bolt and shuts off."][hero.origin^1] if data.pulse%2 else "\"SEE A DOCTOR,\" it says. Then: \"OR AN ELECTRICIAN.\"","Nia: That machine's been broken since you walked in. Weird, right?"],["Yeah. Weird."],func(_i,_a):game.menu(""))
  "comics":game.campaign.journal()
  "sergeant":sergeant_menu()
  "lecture":preload("res://campus.gd").listen(game)
  "board":game.story.journal() if game.story.stage()>0 else game.dialog("CASE BOARD",["Red string everywhere. Half of it leads to a photo of a goose.","Sir Duck-a-lot has an alibi."],["Step back"],func(_i,_a):game.menu(""))
  "cell":
   game.dialog("THE CELL",[["\"I'm innocent. The bag was full when I found it.\"","\"You hit really hard, for somebody nobody's heard of.\"","\"Tell the Dockyard Kings I said nothing. Or tell them hi.\""][data.day%3]],["Walk away"],func(_i,_a):game.menu(""))
  "trophies":shelf_menu()
  "fridge":
   if data.clock-fridge_time<60 and data.clock>=fridge_time:
    game.notify("You just ate. The fridge judges you.")
   else:
    fridge_time=data.clock
    hero.hp=mini(100,hero.hp+20)
    game.notify("Cold pizza. +20 HP. Jordan will notice.")
 return true

func street(show):
 if show:block.daylight(data.clock)
 else:block.env.ambient_light_energy=.34
 for c in block.get_children():
  if c is Node3D and not c is Light3D:c.visible=show
 for n in crowd:n.visible=show and n.state!="inside"
 if game.incident:game.incident.visible=show
 events.visible=show
 hero_network.visible=show

func sergeant_menu():
 var camps=game.life.CAMP.CAMPS.filter(func(c):return c.crew not in data.hideouts)
 var line="Park: %d villains in a van because of you. I still have to fill out the forms."%data.villains_beaten if not hero.civilian else "Park: You here to report something, or is it the air conditioning again?"
 game.dialog("SGT. PARK   /   4TH PRECINCT",[line,"%d crew hideouts still open."%camps.size()],["Any leads?","Who's most wanted?","Bye"],func(i,_a):
  if i==0:
   if camps.is_empty():game.dialog("SGT. PARK",["Park: Every crew in the city is gone. I went home at five yesterday. FIVE."],["Nice"],func(_j,_b):game.menu(""))
   else:
    var c=camps[0]
    var where=block.districts.zone(c.at).capitalize()
    game.dialog("SGT. PARK",["Park: %s. They're holed up in %s. We can't get a warrant."%[c.crew,where],"Park: You don't need a warrant. I didn't say that."],["Didn't hear it"],func(_j,_b):
     game.menu("")
     game.notify("Lead: %s, %s"%[c.crew,where]))
  elif i==1:
   var names=events.VILLAINS.filter(func(v):return v in data.learned)
   game.dialog("MOST WANTED",["Park: %s. They remember your moves now. So change them."%", ".join(names) if not names.is_empty() else "Park: Somebody stole forty street signs. That's what I've got. Forty.","Park: And whoever is running that theater."] if game.campaign.finished()<8 else ["Park: The Director's in the cell upstate. Asks for a spotlight every night."],["Thanks"],func(_j,_b):game.menu(""))
  else:game.menu(""))

func shelf_menu():
 var lines=[]
 var n=game.campaign.finished()
 lines.append("Issues on the wall: %d of 8.   Crew flags: %d.   Race medals: %d."%[mini(n,8),data.hideouts.size(),data.races.size()])
 lines.append(["Empty shelf. Jordan already labeled the spots.","It's starting to look like somebody lives here who does things.","Jordan dusts it when you're out. You've never brought it up."][clampi(int(n/3),0,2)])
 game.dialog("THE SHELF",lines,["Comic pages","Leave it"],func(i,_a):
  if i==0:game.moments.shelf()
  else:game.menu(""))

func shop_menu():
 var place=inside.place
 var staff={"market":"ROSA   /   PARKSIDE MARKET","coffee":"THEO   /   HARBOR COFFEE","corner":"MR. OKAFOR   /   SUNRISE","pharmacy":"NIA   /   LOOP ST PHARMACY","books":"INES   /   NIGHT OWL BOOKS"}[place]
 var visits=int(data.visits.get(place,0))
 var greeting={"market":["Find everything okay?","Back again? I'll start a tab.","My favorite regular. Don't tell the others."],
  "coffee":["What can I get you?","Hey, the usual Harbor Fog?","Your usual's already brewing."],
  "corner":["Welcome to Sunrise.","Good to see you, friend.","For you, the good noodles."],
  "pharmacy":["Another 'fell down the stairs'?","You have a LOT of stairs, huh.","I put a kit aside for you. Don't tell me why."],
  "books":["Everything on the left is sad. Everything on the right is sadder.","You read that in ONE night?","The cat asked about you. In her way."]}[place][mini(2,visits/3)]
 if not hero.civilian:
  greeting={"market":"Uh... we don't get many superheroes. Bags are five cents.","coffee":"A hero! Hero-friendly seating's by the window.","corner":"Hero! You saved my store!" if data.get("saved_corner",false) else "A hero in my store? Please don't break anything.",
   "pharmacy":"You're bleeding on my clean floor. Sit. Tea first.","books":"Capes get caught in the ladder. Walk slowly."}[place]
  if visits>=3 and randf()<.5:
   greeting+="\nWeird... you sound just like one of my regulars."
   data.suspicion=minf(100.0,data.suspicion+4)
 var ids=MENUS[place]
 var opts=[]
 for id in ids:opts.append("%s    $%d"%[ITEMS[id][0],ITEMS[id][1]])
 if place=="coffee":opts.append("Ask Theo what's new")
 opts.append("Done")
 game.dialog(staff,[greeting,"Wallet $%d"%data.money],opts,func(i,a):
  if a=="Done":
   game.menu("")
   return
  if a.begins_with("Ask"):
   game.dialog("THEO",[theo_news()],["Thanks"],func(_i,_a):shop_menu())
   return
  var id=ids[i]
  if data.money<ITEMS[id][1]:
   game.notify("Not enough cash.")
   return
  data.money-=ITEMS[id][1]
  data.items[id]=int(data.items.get(id,0))+1
  game.save()
  game.notify("Bought %s. $%d left."%[ITEMS[id][0],data.money])
  shop_menu())

func hero_link(page=0):
 var lines=hero_network.status_lines()
 var page_count=maxi(1,ceili(float(lines.size())/3.0))
 var current=posmod(page,page_count)
 var options=["Request backup","Next page","Relationships","Group chat","Invitations (%d)"%hero_network.invitation_count(),"Back to CityWatch"]
 game.dialog("HEROLINK",lines.slice(current*3,current*3+3),options,func(_i,a):
  if a=="Request backup":
   game.notify(hero_network.request())
   hero_link(current)
  elif a=="Next page":hero_link(current+1)
  elif a=="Relationships":hero_contacts()
  elif a=="Group chat":hero_chat()
  elif a.begins_with("Invitations"):hero_invitations()
  else:game.menu("phone"))

func hero_invitations():
 var options=["Back to HeroLink"]
 if hero_network.invitation_available():options=["Accept team-up","Decline","Back to HeroLink"]
 game.dialog("HEROLINK INVITATIONS",hero_network.invitation_lines(),options,func(_i,a):
  if a=="Back to HeroLink":hero_link()
  else:
   game.notify(hero_network.answer_invitation(a=="Accept team-up"))
   hero_invitations())

func hero_contacts(page=0):
 var lines=hero_network.relationship_lines()
 var current=posmod(page,maxi(1,ceili(float(lines.size())/4.0)))
 game.dialog("HERO RELATIONSHIPS",lines.slice(current*4,current*4+4),["Next page","Back to HeroLink"],func(_i,a):
  if a=="Next page":hero_contacts(current+1)
  else:hero_link())

func hero_chat(page=0):
 var lines=hero_network.chat_lines()
 var current=posmod(page,maxi(1,ceili(float(lines.size())/4.0)))
 game.dialog("HEROLINK GROUP CHAT",lines.slice(current*4,current*4+4),["Next page","Back to HeroLink"],func(_i,a):
  if a=="Next page":hero_chat(current+1)
  else:hero_link())

func incident_archive():
 var lines=news()
 game.dialog("WESTBROOK NEWS",lines,["Back to CityWatch"],func(_i,_a):game.menu("phone"))

func theo_news():
 if events.last_kind!="":return {"robbery":"Mr. Okafor won't stop talking about the robbery.","rescue":"Half my customers saw that window washer dangling. Somebody caught him.","accident":"That crash on the avenue? Traffic's still weird.","lost_property":"A student was asking around about a missing bag."}.get(events.last_kind,"Quiet day so far.")
 return "Open mic Thursday. Jordan from 4B signed up again. Bring earplugs."

func bag_menu():
 var opts=[]
 var ids=[]
 for id in data.items:
  if int(data.items[id])>0:
   ids.append(id)
   opts.append("%s  x%d%s"%[ITEMS[id][0],data.items[id],"   +%d HP"%ITEMS[id][2] if ITEMS[id][2]>0 else "   gift"])
 opts.append("Back")
 game.dialog("BAG   /   $%d"%data.money,["Snacks restore HP. Gifts are for Jordan."],opts,func(i,a):
  if a=="Back":
   game.menu("phone")
   return
  var id=ids[i]
  if ITEMS[id][2]==0:
   game.notify("Save that for Jordan.")
   return
  data.items[id]-=1
  hero.hp=mini(100,hero.hp+ITEMS[id][2])
  game.notify("%s. HP %d."%[ITEMS[id][0],hero.hp])
  bag_menu())

func jordan_line():
 var h=hour()
 var c=[]
 if not hero.civilian:c.append(["suit","Dude. The suit. Curtains are OPEN.","Could you not wear the hero pajamas in the living room?"])
 if events.last_kind!="":c.append([events.last_kind+events.last_result,
  {"robberysuccess":"Okafor gave me free noodles for 'my roommate's friend the hero.' I said I'd pass it on.","robberyfail":"Robber got away, huh? Hey. You can't catch everyone. Even you.",
  "ambushsuccess":"Five on one? The rider posted the whole thing. You have FANS now.","ambushfail":"They got the bike. Rider's fine though. Bikes are replaceable, you're not.",
  "dealsuccess":"Six guys asleep in a container yard and nobody knows why. The internet thinks it was a gas leak.","dealfail":"The harbor thing got away. We'll find the next one.",
  "rescuesuccess":"You caught a window washer out of the sky and I burned toast. We both had a day.","rescuefail":"Fire crew got him. He's fine. You're allowed to be late sometimes.",
  "accidentsuccess":"The news showed the crash. You flipped a car like a pancake. Do pancakes next.","accidentfail":"I saw the crash on CityWatch. Everybody made it. Don't do the brooding thing."}.get(events.last_kind+events.last_result,"Long day?")])
 if data.suspicion>=50:c.append(["sus","Mrs. Park asked if you're 'that hero.' I told her you get winded climbing stairs. You're welcome.","Your secret identity is held together by tape and my lying skills."])
 if game.profile.data.rep>=3:c.append(["rep","My group chat thinks the hero is hot. I'm choosing not to process that."])
 if h>=7 and h<10:c.append(["morning","I made eggs. They're mostly eggs.","Morning. You look like you fought crime in your sleep."])
 elif h>=17 and h<22:c.append(["evening","Rocket Derby? I've been practicing. That's a threat.","Grab a controller. Loser does dishes."])
 elif h>=22 or h<7:c.append(["night","Working on a beat. Don't judge the cowbell.","Go to bed, hero. The city has a night shift."])
 elif jordan.visible:c.append(["work","I'm on the clock. Buy a record or let me pretend to work.","Customer asked if we sell the hero's playlist. I made one up."])
 c.append(["idle","Who keeps leaving one sip of milk in the carton? Oh right. You.","Rent's due Friday. Your secret job pays in thank-yous, right?","If you ever need an alibi, I'm extremely available.","My mom asked about you. I said you're 'doing great, sort of, mostly.'","I got the open mic slot. You're coming. Hero duty can wait one night."])
 for group in c:
  for i in range(1,group.size()):
   var key=group[0]+str(i)
   if not key in data.heard:
    data.heard.append(key)
    return group[i]
 var idle=c[-1]
 return idle[1+randi()%(idle.size()-1)]

func cover():
 data.covered=data.day
 data.suspicion=maxf(0.0,data.suspicion-35)
 game.save()
 return "Already on it. I'm posting a pic of 'us' at the arcade right when the hero was downtown. Suspicion down."

func jordan_menu(line=""):
 if line=="":line=jordan_line()
 var opts=["Talk"]
 if data.suspicion>=20 and data.covered!=data.day:opts.append("Cover for me?")
 for id in ["flowers","comic","croissant","latte"]:
  if int(data.items.get(id,0))>0:opts.append("Give "+ITEMS[id][0])
 if inside.place=="apartment" and hour()>=17 and hour()<22:opts.append("Play Rocket Derby")
 opts.append("Later")
 game.dialog("JORDAN",[line,"Bond %d"%data.bond],opts,func(_i,a):
  if a=="Talk":jordan_menu()
  elif a.begins_with("Cover"):
   jordan_menu(cover())
  elif a.begins_with("Give"):
   var id=""
   for k in ITEMS:if ITEMS[k][0]==a.trim_prefix("Give "):id=k
   data.items[id]-=1
   data.bond+=1
   game.save()
   jordan_menu({"flowers":"Sunflowers? For me? ...Are you dying? Okay. They're going in the good jar.","comic":"Volt Runners #12! This is the one where Static betrays everybody. I love you. Platonically.","croissant":"Carbs. The way to my heart is literally through carbs.","latte":"Oat milk. You remembered. I'm not crying, it's the steam."}[id])
  elif a=="Play Rocket Derby":
   data.bond+=1
   data.clock+=30
   game.derby.open(func():jordan_menu("%d?! That's a GLITCH. I want to see your hands."%int(game.derby.score) if game.derby.score>=4200 else "%d. I had 4200 with a cold. Dishes are yours, hero."%int(game.derby.score)))
  else:game.menu(""))

func texts():
 var out=["Jordan: That was my delivery. Forget the food. Is the courier okay?"]
 if events.last_kind!="":out.append("Jordan: "+jordan_line())
 if data.suspicion>=50:out.append("Jordan: People are asking questions. Lay low or let me cover.")
 return out

func news():
 var rep=game.profile.data.rep
 var lines=["Westbrook News: Reputation index for the local hero: %d."%rep]
 for entry in data.event_history.slice(0,4):
  if not entry is Dictionary:continue
  var kind=str(entry.get("kind",""))
  if not events.TITLES.has(kind):continue
  var outcome="Resolved." if entry.get("result","")=="success" else "Closed without player assistance."
  var resolver=str(entry.get("resolver","player"))
  if entry.get("result","")=="success" and resolver!="player":outcome="Resolved by "+resolver+"."
  lines.append("Day %d | %s: %s"%[int(entry.get("day",1)),events.TITLES[kind],outcome])
 if data.event_history.is_empty() and events.last_kind!="":
  lines.append(events.TITLES.get(events.last_kind,"Neighborhood incident")+": "+("Resolved." if events.last_result=="success" else "Closed."))
 if data.suspicion>=60:lines.append("Residents claim the hero lives 'somewhere on this block.' More at eleven.")
 lines.append(["Weather: clear skies, light breeze off the harbor.","Sports: Westbrook Hawks lose again, fans cautiously optimistic.","Traffic: delays near the Westbrook crossing."][data.day%3])
 return lines
