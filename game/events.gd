extends Node3D
## Dynamic emergencies, each with beginning, objectives, crowd reactions, interaction, outcomes and reputation.
## Kinds: robbery (chase + return the cash), rescue (dangling window washer), accident (crash, first aid, medics, lift).
const NPC=preload("res://npc.gd")
const JOBS={"chase":preload("res://chase.gd"),"copter":preload("res://copter.gd"),"fire":preload("res://blaze.gd"),"train":preload("res://runaway.gd"),"parade":preload("res://parade.gd"),"standoff":preload("res://standoff.gd"),"blackout":preload("res://blackout.gd"),"snatch":preload("res://snatch.gd"),"countdown":preload("res://countdown.gd"),"streetrace":preload("res://streetrace.gd"),"skyheist":preload("res://skyheist.gd"),"turfwar":preload("res://turfwar.gd"),"rampage":preload("res://rampage.gd"),"bank":preload("res://bank.gd"),"hideout":preload("res://camp.gd"),"training":preload("res://training.gd"),"story":preload("res://mission.gd")}
const KINDS=["robbery","rescue","accident","lost_property","ambush","deal","chase","fire","copter","train","parade","standoff","blackout","snatch","countdown","streetrace","skyheist","turfwar","rampage","bank"]
# The night shift: small, loud, silly and enormous take turns, and no two neighbours ask for the same thing.
const ORDER=["robbery","rescue","accident","lost_property","ambush","deal","snatch","bank","fire","countdown","chase","copter","streetrace","train","skyheist","parade","turfwar","standoff","rampage","blackout"]
const BIG=["skyheist","turfwar","rampage"] # not on your first night
const GANG=preload("res://gang.gd")
const CODA=preload("res://coda.gd")
const AMBUSH_SPOTS=[Vector3(-1.5,0,20),Vector3(1.5,0,-20),Vector3(0,0,27)]
const TITLES={"villain":"Supervillain attack","robbery":"Sunrise Corner Store robbery","rescue":"Loop St. window washer","accident":"Avenue collision","lost_property":"Missing university bag","ambush":"Loop St. ambush","deal":"Iron Harbor gear deal","chase":JOBS.chase.TITLE,"fire":JOBS.fire.TITLE,"copter":JOBS.copter.TITLE,"train":JOBS.train.TITLE,"parade":JOBS.parade.TITLE,"standoff":JOBS.standoff.TITLE,"blackout":JOBS.blackout.TITLE,"snatch":JOBS.snatch.TITLE,"countdown":JOBS.countdown.TITLE,"streetrace":JOBS.streetrace.TITLE,"skyheist":JOBS.skyheist.TITLE,"turfwar":JOBS.turfwar.TITLE,"rampage":JOBS.rampage.TITLE,"bank":JOBS.bank.TITLE,"hideout":JOBS.hideout.TITLE,"training":JOBS.training.TITLE,"story":JOBS.story.TITLE}
const AVATAR=preload("res://avatar.gd")
# Supervillains appear outside the regular rotation, from day 2. Nocturnal only at night.
const VILLAINS={
 "Nocturnal":{"card":"The lights go out when he says so","hp":5,"hover":2.2,"color":"9a74ff","bolt":12,
  "lines":["The night belongs to me.","You can't hit what you can't see.","Run home, little hero."],
  "win":"Nocturnal retreats into the dark. Westbrook breathes again.","lose":"Nocturnal vanished into the night."},
 "TheDirector":{"card":"All of Westbrook is his stage","hp":7,"hover":0.0,"color":"1c1c22","bolt":10,
  "lines":["Places, everyone.","Your performance lacks... conviction.","The show must go on."],
  "win":"The Director takes a bow and melts into ink. Curtain.","lose":"The Director's show ends without you."},
 # Charges in a straight line: sidestep so he hits something, then punish while he's down.
 "Heavyweight":{"card":"Nothing has ever moved him","hp":9,"hover":0.0,"color":"ff5a4a","bolt":16,"style":"charge","tip":"Bait the charge, then dodge",
  "lines":["Is that it?","I have had harder mosquito bites.","Stand still!"],
  "win":"Heavyweight taps out. The street needs new asphalt.","lose":"Heavyweight got bored and walked home."},
 # Leaps in and slams: the ring only catches feet on the ground.
 # The polished one. Fast lunges, and he hates being ignored.
 "GoldStandard":{"card":"Number two. Not for long","hp":12,"hover":0.0,"color":"ffe080","bolt":14,"style":"charge","tip":"Sidestep the lunge, then hit back",
  "lines":["Do you know what it takes to stay number two?","I did everything RIGHT!","Stop making this look easy!"],
  "win":"Gold Standard sits down on the stage and takes off the helmet.","lose":"Gold Standard walked away."},
 "Crashout":{"card":"Perfectly calm. Ask anyone","hp":8,"hover":0.0,"color":"ffb13b","bolt":13,"style":"slam","tip":"Jump or fly over the shockwave",
  "lines":["You are making me MAD!","I'm calm! I'M CALM!","Everybody relax! Except me!"],
  "win":"Crashout is out cold. Finally, some quiet.","lose":"Crashout stormed off to yell at a mailbox."}}
const DAY_VILLAINS=["TheDirector","Heavyweight","Crashout"]
const VILLAIN_SPOTS=[Vector3(2.9,0,9.4),Vector3(-3.5,0,16),Vector3(3.3,0,2),Vector3(0,0,22)]
const PARTNERS="res://assets/supporting/%s.glb"
const LOST_SPOTS=[Vector3(10.5,0,10),Vector3(10.5,0,29),Vector3(-10.5,0,-19)]
var help=preload("res://responders.gd").new()
var city
var active=""
var stage=0
var time=0.0
var cool=25.0
var next_kind=4 # the first call of a new game is a fist fight
var gang
var job # the big emergencies run themselves
var victim
var reported=false
var start_hp=100
var low_hp=100 # the worst it got, so healing up mid-fight still counts
var report_time=0.0
var last_kind=""
var last_result=""
var last_ghost=false
var nodes=[]
var robber
var clerk
var bag
var worker
var wreck
var driver
var medic_van
var medics=[]
var carried=null
var aided=false
var freed=false
var owner_npc
var lost_bag
var search_pos=Vector3.ZERO
var assistant_name=""
var gun
var blocked=false
var villain
var villain_name=""
var villain_hp=0
var villain_spot=0
var villain_timer=0.0
var villain_cool=240.0
var villain_mode="ready" # ready, rush, leap, wave, down
var villain_way=Vector3.ZERO
var villain_from=Vector3.ZERO
var arena={} # {at, half}: where a story fight happens; empty = Loop Street
var untouchable=false
var villain_full=5
var ring
var ring_size=0.0
var ring_hit=false

func setup(c):
 city=c
 add_child(help)
 help.setup(self)

func spawn():
 var kind=ORDER[next_kind%ORDER.size()]
 next_kind+=1
 var solved=0
 for n in city.data.done.values():solved+=int(n)
 # Nobody notices a blackout at noon, and nobody hands a rookie the giant robot.
 if (kind=="blackout" and city.hour()<20 and city.hour()>=5) or (kind in BIG and solved<4):
  kind=ORDER[next_kind%ORDER.size()]
  next_kind+=1
 open(kind)

var camp=0 # which hideout the hero just walked into

func open(kind):
 clear()
 active=kind
 stage=0
 time=0.0
 reported=false
 start_hp=city.hero.hp
 low_hp=start_hp
 report_time=0.0
 aided=false
 freed=false

 if JOBS.has(active):
  job=keep(JOBS[active].new())
  add_child(job)
  job.setup(self)
  alert(job.ALERT)
 else:call("start_"+active)

func clear():
 if active=="story" and is_instance_valid(job):job.leave_lab()
 for n in nodes:
  if is_instance_valid(n):n.queue_free()
 nodes.clear()
 robber=null
 clerk=null
 bag=null
 worker=null
 wreck=null
 driver=null
 medic_van=null
 owner_npc=null
 lost_bag=null
 carried=null
 gun=null
 villain=null
 arena={}
 untouchable=false
 ring=null
 gang=null
 job=null
 victim=null
 city.hero.release()
 city.hero.cradle=false
 city.hero.haul=0.0
 blocked=false
 city.block.hazard_z=999.0
 city.hero.carrying=false
 active=""
 assistant_name=""

func keep(n):
 nodes.append(n)
 return n

func person(seed_id,name_id,p,look=-1):
 var n=keep(NPC.new())
 add_child(n)
 n.setup(seed_id,name_id,look)
 n.said.connect(city.speak)
 n.position=p
 return n

func finish(result,line,resolver="player"):
 if active=="":return
 if result=="success" and resolver=="player" and not job is CODA:
  var more=CODA.pick(self)
  if more!="":
   job=keep(CODA.new())
   add_child(job)
   job.setup(self)
   job.start(more,line)
   return
 last_kind=active
 last_result=result
 last_ghost=gang!=null and gang.ghost
 var rep=city.game.profile.data
 if result=="success" and resolver=="player":
  rep.rep+=1
  city.game.reward({"robbery":"ROBBER STOPPED!","rescue":"RESCUE COMPLETE!","accident":"CRASH HANDLED!","lost_property":"RETURNED!","villain":"VILLAIN DEFEATED!","ambush":"GANG DOWN!","deal":"NOT A SOUND!" if gang and gang.ghost else "DEAL'S OFF!"}.get(active,job.DONE if job else "CRIME STOPPED!"),time,reported,maxi(0,start_hp-low_hp))
  if assistant_name!="":city.hero_network.record_teamup(assistant_name)
  city.game.life.good_deed()
  if job:city.game.moments.print_page(job.PAGE,city.block.districts.zone(city.hero.position)+", "+city.time_text())
  elif active in ["villain","ambush","deal"]:city.game.moments.print_page(villain_name.to_upper()+" GOES DOWN" if active=="villain" else {"ambush":"SIX ON ONE" if gang.thugs.size()>5 else "BAD ODDS","deal":"NOT A SOUND" if gang.ghost else "THE HARBOR DEAL"}[active],city.block.districts.zone(city.hero.position)+", "+city.time_text())
 city.data.last=active+":"+result
 city.data.done[active]=int(city.data.done.get(active,0))+1
 city.data.event_history.push_front({"kind":active,"result":result,"day":city.data.day,"reported":reported,"assistant":assistant_name,"resolver":resolver,"invited_teamup":result=="success" and resolver=="player" and city.hero_network.accepted_teamup(assistant_name)})
 if city.data.event_history.size()>12:city.data.event_history.pop_back()
 city.game.notify(line)
 for n in city.crowd:
  if resolver=="player" and n.tier<2 and n.position.distance_to(city.hero.position)<14 and n.state!="inside":
   if result=="success":n.remember("helped")
   n.state="react"
   n.focus=city.hero.position
   n.timer=2.4
   if randf()<.5:n.say(["YES!","Thank you!!","Did you see that?","Westbrook!"][randi()%4] if result=="success" else ["That was close.","Is everyone okay?"][randi()%2],2.4)
 city.hero.carrying=false
 clear()
 cool=randf_range(30,50)+4*city.data.hideouts.size() # every crew off the map buys the city some quiet; keep the next call coming so patrol never goes quiet for long
 city.game.save()

# ---------- robbery ----------
func start_robbery():
 robber=person(901+next_kind,"Robber",Vector3(-11.4,0,0),1)
 # NPC flee state multiplies walking speed by 2.6.
 robber.speed=1.65
 robber.go([Vector3(-10.9,0,2),Vector3(-10.9,0,29)])
 robber.state="flee"
 robber.say("OUT OF MY WAY!",2.5)
 gun=robber.visual.attach("res://assets/street_npcs/Pistol.glb","GunHand")
 robber.set_meta("armed",true)
 clerk=person(321,"Mr. Okafor",Vector3(-11.3,0,-1.2))
 clerk.state="react"
 clerk.timer=1e9
 clerk.focus=Vector3(-10.9,0,10)
 clerk.say("STOP! HE TOOK THE REGISTER!",4)
 alert("ROBBERY   /   Sunrise Corner Store. Suspect fleeing south on foot.")

func tick_robbery(dt):
 match stage:
  0:
   robber.speed=1.65
   if blocked:
    robber.state="wait"
    robber.timer=1e9
    return
   if robber.path.is_empty() or robber.position.z>28.5:
    finish("fail","The robber got away down the avenue."+("  CityWatch has a description." if reported else ""))
    return
   robber.state="flee"
  1:
   robber.state="sit"
   if carried==bag:shoulder(bag)
   if time>90:
    finish("fail","Okafor closed up before you brought the cash back.")
    return

func robbery_down():
 stage=1
 robber.state="sit"
 # Knocked back a step before slumping down.
 var shove=robber.position-city.hero.position
 shove.y=0
 create_tween().tween_property(robber,"position",robber.position+shove.normalized()*1.1,.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
 robber.timer=1e9
 robber.say(["Okay! Okay! I give up!","It wasn't even my idea...","Is that... the hero? Man."][randi()%3],3)
 if gun:
  # Knocked out of his hand: the pistol lies on the pavement until the scene clears.
  var prop=gun.get_child(0)
  prop.reparent(self)
  prop.global_transform=Transform3D(Basis(Vector3.RIGHT,PI/2),robber.position+Vector3(-.5,.03,.3))
  keep(prop)
  gun.queue_free()
  gun=null
  robber.remove_meta("armed")
 bag=keep(city.block.box(self,robber.position+Vector3(.6,.18,0),Vector3(.5,.36,.32),"3a7a3a"))
 city.block.box(bag,Vector3.ZERO,Vector3(.095,.37,.33),"ffd454")
 time=0
 city.game.notify("Suspect down. Grab the cash bag and return it to Mr. Okafor.")

# ---------- street ambush ----------
func start_ambush():
 var at=AMBUSH_SPOTS[posmod(int(city.data.done.get("ambush",0)),AMBUSH_SPOTS.size())]
 city.block.hazard_z=at.z # traffic holds back while people are fighting in the road
 victim=person(611,"Delivery rider",at)
 victim.state="flee"
 victim.go([Vector3(-10.9*signf(at.x) if at.x!=0 else -10.9,0,at.z+4)])
 victim.state="flee"
 victim.say("They want my bike! It isn't even my bike!",4)
 var roster=["brawler","kicker","brawler"]
 var wins=int(city.data.done.get("ambush",0))
 if wins>=1:roster.append("bruiser")
 if wins>=2:roster.append(["shield","shooter","wall"][wins%3])
 if wins>=3:roster.append("jet")
 if city.data.nemesis:roster[0]="nemesis"
 gang=keep(GANG.new())
 add_child(gang)
 var crews=GANG.free_crews(city.data.hideouts)
 # They're all busy leaning on the rider, so their backs are to the street until somebody notices you.
 gang.focus=victim.path[-1]
 var beats=[]
 for i in roster.size():beats.append([at+Vector3(cos(i*TAU/roster.size()),0,sin(i*TAU/roster.size()))*2.2])
 gang.setup(self,at,roster,beats,[crews[(wins+2)%crews.size()]])
 greet_nemesis()
 alert("AMBUSH   /   Gang has a delivery rider cornered on Loop Street.")

func tick_ambush(dt):
 gang.tick(dt)
 if stage==1: # let the last one hit the ground and stay there a beat
  report_time+=dt
  if report_time>1.8:finish("success","Whole crew down. The rider keeps the bike.")
  return
 if victim.state!="flee" and victim.path.is_empty():
  victim.state="wait"
  victim.timer=1e9
  victim.focus=gang.center
 if time>150:finish("fail","The gang got the bike and scattered.")

# ---------- harbor deal: the stealth call ----------
# Guards walk the container lanes. Stacks on both sides are perches.
const YARD=Vector3(98,0,-19.5)
const BEATS=[
 [Vector3(88,0,-23.3),Vector3(101,0,-23.3)],[Vector3(108.6,0,-22.4),Vector3(108.6,0,-29)],
 [Vector3(94.5,0,-15.8),Vector3(94.5,0,-23)],[Vector3(108,0,-15.6),Vector3(98,0,-15.6)],
 [Vector3(87.2,0,-9.5),Vector3(87.2,0,-17)],[Vector3(101.5,0,-9.2),Vector3(92,0,-9.2)]]
func start_deal():
 var wins=int(city.data.done.get("deal",0))
 var roster=["brawler","kicker","brawler","kicker"]
 if wins>=1:roster.append("shooter")
 if wins>=2:roster.append("shield")
 for at in [Vector3(96.4,.45,-23.9),Vector3(97.5,.45,-24.1),Vector3(97,1.25,-24)]:
  var crate=keep(city.block.box(self,at,Vector3(.95,.8,.8),"3b4a63"))
  city.block.box(crate,Vector3(0,.02,.41),Vector3(.7,.16,.02),"ff8a3d")
 gang=keep(GANG.new())
 add_child(gang)
 gang.setup(self,YARD,roster,BEATS)
 alert("GEAR DEAL   /   Stolen drone parts at Iron Harbor. They don't know you're coming.")

func tick_deal(dt):
 gang.tick(dt)
 if stage==1:
  report_time+=dt
  if report_time>1.8:
   if gang.ghost:city.data.money+=50
   finish("success","Nobody saw a thing.   +$50 ghost bonus" if gang.ghost else "Loud, but it worked. The parts go back.")
 elif time>300:finish("fail","The deal went through and the trucks are gone.")

# Somebody who got away remembers it, gets a name and comes back with a grudge.
func runner_escaped(kind):
 if city.data.nemesis:return
 var known=int(city.data.get("grudges",0))
 city.data.grudges=known+1
 city.data.nemesis={"name":GANG.NAMES[known%GANG.NAMES.size()],"lost":0}
 city.game.notify("He got away. He'll be back, and he'll remember you.")

func greet_nemesis():
 if not city.data.nemesis:return
 var foe=city.data.nemesis
 var t=gang.thugs[0]
 t["tag"]=foe.name
 t.hp+=3*int(foe.lost)
 t.n.id=foe.name
 t.n.say("Remember me? You should. I practiced." if int(foe.lost)==0 else "TWO times you embarrassed me. My mom saw the video.",4)

func nemesis_down():
 if not city.data.nemesis:return
 var foe=city.data.nemesis
 foe.lost=int(foe.lost)+1
 if foe.lost<2:return
 city.data.nemesis={}
 city.data.money+=60
 city.game.notify(foe.name+" is done with crime. For real this time.   +$60")

func gang_down():
 if stage==1:return
 stage=1
 report_time=0
 if victim:victim.say("Dude. DUDE. I'm giving you five stars.",4)

# ---------- rooftop rescue ----------
const RESCUE_Z=-20.0
func rescue_height():
 return 9+(1*7+3*1+12)%17

func start_rescue():
 var h=rescue_height()
 var rig=keep(Node3D.new())
 add_child(rig)
 var plank=city.block.box(rig,Vector3(11.28,h-3.2,RESCUE_Z+1.5),Vector3(.7,.12,3.4),"9aa4b0")
 plank.rotation.x=.55
 for z in [RESCUE_Z,RESCUE_Z+3]:city.block.box(rig,Vector3(11.28,h-1.4,z),Vector3(.03,3.2 if z==RESCUE_Z else 1.6,.03),"22273a")
 worker=person(902,"Window washer",Vector3(11.1,h-2.9,RESCUE_Z))
 worker.state="react"
 worker.timer=1e9
 worker.focus=Vector3(0,h-3,RESCUE_Z)
 worker.say("HELP! THE CABLE SNAPPED!",5)
 alert("RESCUE   /   Window washer dangling from Loop St. Pharmacy roof.")

func tick_rescue(dt):
 if stage==0:
  if fmod(time,6)<dt:worker.say("I CAN'T HOLD ON!" if time>45 else "HELP!",2)
  if time>70:
   finish("fail","The fire crew's air cushion caught him. Shaken, but alive.")
 elif stage==1:
  cradle(worker)

# ---------- traffic accident ----------
const CRASH_Z=21.0
func start_accident():
 wreck=keep(city.block.vehicle(-2.4,CRASH_Z,"f2c42f"))
 wreck.reparent(self)
 wreck.rotation=Vector3(0,.6,PI/2)
 wreck.position.y=1.0
 var other=keep(city.block.vehicle(1.8,CRASH_Z+3.2,"35aaae"))
 other.reparent(self)
 other.rotation.y=-1.0
 for c in [wreck,other]:
  var smoke=CPUParticles3D.new()
  c.add_child(smoke)
  smoke.amount=24
  smoke.lifetime=2.2
  smoke.direction=Vector3.UP
  smoke.spread=25
  smoke.initial_velocity_min=.8
  smoke.initial_velocity_max=1.6
  smoke.gravity=Vector3(0,.4,0)
  smoke.scale_amount_min=.4
  smoke.scale_amount_max=1.1
  smoke.mesh=SphereMesh.new()
  smoke.mesh.radius=.25
  smoke.mesh.height=.5
  smoke.mesh.material=StandardMaterial3D.new()
  smoke.mesh.material.albedo_color=Color(.35,.37,.42,.55)
  smoke.mesh.material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 medics=[]
 driver=person(903,"Driver",Vector3(.2,0,CRASH_Z+4.6))
 driver.state="sit"
 driver.timer=1e9
 driver.focus=Vector3(1.8,0,CRASH_Z+3.2)
 driver.say("My friend's stuck in there...",4)
 city.block.hazard_z=CRASH_Z
 alert("CRASH   /   Two-car collision on the avenue. Passenger trapped.")

func tick_accident(dt):
 if not reported and time>5.0:report(false,"Another driver") # nobody waits for a hero to call an ambulance
 if is_instance_valid(medic_van):
  medic_van.position.z=minf(medic_van.position.z+dt*9,CRASH_Z-5.5)
  if medic_van.position.z>=CRASH_Z-5.6:treat()
  if medic_van.position.z>=CRASH_Z-5.6 and freed and aided:
   finish("success","Medics have both of them. Clean work, hero.")
   return
 if reported and not medic_van and time-report_time>=6.0:
  medic_van=keep(city.block.borough.prop("Ambulance"))
  add_child(medic_van)
  medic_van.position=Vector3(-5,0,-30)

 if time>150:
  finish("fail","Firefighters cut the passenger out. Everyone's okay, no thanks to us.")

# The medics get out, go to the driver and get to work. If you haven't checked on them yet, they have now.
func treat():
 if medics.is_empty():
  for i in 2:
   var m=person(870+i,["Medic Sol","Medic Bea"][i],medic_van.position+Vector3(1.7,0,1.2-i*1.6),2)
   m.go([driver.position+[Vector3(-1.0,0,-.3),Vector3(.1,0,-1.1)][i]],2.6)
   medics.append(m)
  medics[0].say("Medics! We've got the driver. Can you get that car off the other one?" if not freed else "Medics! Okay, let's have a look at you.",3.5)
 for m in medics:
  if m.path.is_empty() and m.state!="sit":
   m.state="sit" # down on one knee beside them
   m.timer=1e9
   m.focus=driver.position
   aided=true

# ---------- neighborhood assistance ----------
func start_lost_property():
 owner_npc=person(904,"University student",Vector3(11.1,0,2.5))
 owner_npc.state="wait"
 owner_npc.timer=1e9
 owner_npc.focus=Vector3(10,0,2.5)
 owner_npc.say("I left my bag somewhere near the benches.",4)
 search_pos=LOST_SPOTS[posmod(next_kind,LOST_SPOTS.size())]
 lost_bag=keep(city.block.box(self,search_pos+Vector3(0,.22,0),Vector3(.36,.44,.24),"b18448"))
 alert("ASSIST   /   Student needs help finding a missing bag.")

func tick_lost_property(_dt):
 if stage==2:
  shoulder(lost_bag)
 if time>180:
  finish("fail","The student headed home to check for a spare bag.")

# ---------- shared ----------
# A bag stays on the ground until his hand gets there, then swings up onto his back.
func shoulder(n):
 var v=city.hero.visual
 var back=city.hero.position+Vector3(0,1.25,0)+v.global_basis.z*.34
 if v.gesture.gripping():n.position=v.hand("R").lerp(back,v.gesture.hoist())
 elif v.gesture.hoist()>=1:n.position=back

# Someone rescued: sitting across both arms, head by the right shoulder.
func cradle(n):
 var h=city.hero
 h.cradle=true
 var v=h.visual.global_basis.orthonormalized()
 var spine=v.x*.72+v.y*.69
 var back=-(v.y*.72-v.x*.69)
 n.global_basis=Basis(spine.cross(back),spine,back)
 n.global_position=n.global_position.lerp(h.position+v.y*1.06-v.z*.36-spine*.45,h.visual.gesture.hoist())
 n.state="sit"
 n.timer=1e9

func put_down(n):
 city.hero.visual.gesture.start("scoop")
 city.hero.cradle=false
 n.rotation=Vector3.ZERO
 n.position=city.hero.position+city.hero.visual.global_basis.x*1.1
 n.position.y=0
 n.state="react"
 n.timer=1e9

func alert(text):
 # Jordan and the red alert already say it. The banner is only for when he's off the air.
 if city.game.link.dead():city.game.notify(text.get_slice("   /   ",1))
 else:city.game.sfx.play("alert",1.0,-4)
 city.game.alert_text=text

func thanked():return job is CODA and job.fan!=null # a fan running up is not an emergency

func hands_full():
 if job:return job.busy()
 return (gang!=null and gang.held!=null) or carried!=null or (active=="rescue" and stage==1) or (active=="lost_property" and stage==2)

func tick(dt,allowed):
 help.tick(dt)
 if active=="":
  if allowed:
   cool-=dt
   villain_cool-=dt
   if villain_cool<=0 and int(city.data.day)>=2:spawn_villain()
   elif cool<=0:spawn()
  return
 time+=dt
 low_hp=mini(low_hp,int(city.hero.hp))
 # Event actors are not part of the regular crowd loop.
 for actor in nodes:
  if is_instance_valid(actor) and not actor.is_queued_for_deletion() and actor.get_script()==NPC:
   actor.tick(dt)
 if job:job.tick(dt)
 else:call("tick_"+active,dt)

func accept_hero_help(hero_name):
 if active=="" or assistant_name!="":return false
 if active=="accident" and not aided:
  aided=true
  driver.say("Thanks for checking on me.",3)
 elif active=="rescue" and stage==0:
  # The partner coordinates a safe fictional handoff; player can still complete the rescue.
  worker.say("Another hero is here! I can hold on.",3)
 elif active=="lost_property" and stage==0:
  stage=1
  owner_npc.say("The other hero said to check the benches.",3)
 elif active=="robbery" and stage==0:
  # The partner cuts off the escape; the player still makes the stop.
  blocked=true
  robber.path=[]
  robber.focus=robber.position+Vector3(0,0,3)
  robber.say("Where did HE come from?!",3)
 else:return false
 assistant_name=hero_name
 if not reported:report(false)
 city.game.notify("HeroLink / "+hero_name+" is assisting. "+objective())
 return true

# ---------- supervillain ----------
func spawn_villain():
 clear()
 villain_cool=randf_range(420,600)
 active="villain"
 stage=0
 time=0.0
 reported=false
 start_hp=city.hero.hp
 low_hp=start_hp
 report_time=0.0
 aided=false
 freed=false
 start_villain()

func start_villain():
 var night=city.hour()>=20 or city.hour()<5
 var free=DAY_VILLAINS.filter(func(n):return n not in city.data.gone) # some of them changed their minds
 if free.is_empty() and not night:
  clear()
  return
 bring_villain("Nocturnal" if night else free[int(city.data.get("day_villain",0))%free.size()])
 if villain==null:return
 city.block.hazard_z=12.0 # no traffic through a boss fight
 alert("SUPERVILLAIN   /   %s is attacking Westbrook. Civilians, get clear."%display_name())
 if learned()!="":villain_say("I watched the tapes. Your little "+("light show" if learned()=="blast" else "punches")+" won't work twice.")

# They remember how you beat them last time and come back ready for it.
var taken={"blast":0,"strike":0}
func learned():return city.data.learned.get(villain_name,"")

func bring_villain(who,hp=0):
 villain_name=who
 villain_mode="ready"
 taken={"blast":0,"strike":0}
 var v=VILLAINS[villain_name]
 villain_hp=hp if hp>0 else v.hp
 villain_full=villain_hp
 villain_spot=0
 villain_timer=3.0
 villain=keep(AVATAR.new())
 add_child(villain)
 if not villain.equip_npc(PARTNERS%villain_name):
  clear()
  return
 villain.player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
 place_villain()
 var to=city.hero.position-villain.position
 villain.rotation.y=atan2(-to.x,-to.z)
 city.game.moments.entrance(villain,display_name(),v.card,Color(v.color) if Color(v.color).get_luminance()>.2 else Color("fbf4e2"))

func display_name():
 return {"TheDirector":"The Director","GoldStandard":"Gold Standard"}.get(villain_name,villain_name)

func place_villain():
 var v=VILLAINS[villain_name]
 var p=VILLAIN_SPOTS[villain_spot%VILLAIN_SPOTS.size()] if arena.is_empty() else arena.at+Vector3([0,-.6,.6,.2,-.3][villain_spot%5]*arena.half.x,0,[-.5,.3,.1,.6,-.2][villain_spot%5]*arena.half.y)
 villain.position=p+Vector3.UP*(0.9+v.hover)
 villain.player.play("Hover" if v.hover>0 and villain.player.has_animation("Hover") else "Idle")

func villain_say(text):
 city.game.subtitle(display_name(),text,3.4)

func clear_shot():
 return villain!=null and not city.hero.ray(villain.position+Vector3.UP*.4,city.hero.position+Vector3.UP*1.2)

func tick_villain(dt):
 if villain==null:return
 var v=VILLAINS[villain_name]
 var to_hero=city.hero.position-villain.position
 if active=="villain" and time>150 and villain_mode in ["ready","down"]:
  finish("fail",v.lose)
  return
 if v.has("style"):
  brawl(dt,v,Vector3(to_hero.x,0,to_hero.z))
  return
 villain.rotation.y=lerp_angle(villain.rotation.y,atan2(-to_hero.x,-to_hero.z),1-exp(-dt*7))
 villain_timer-=dt
 if villain_timer<=0:
  villain_timer=randf_range(3.2,4.6)
  if villain.player.has_animation("Blast"):
   villain.player.play("Blast")
   villain.player.queue("Hover" if v.hover>0 else "Idle")
  # Attacks only ever target the hero; civilians (and especially children) are never hit.
  if to_hero.length()<16 and clear_shot():
   streak(villain.position+Vector3.UP*.4,city.hero.position+Vector3.UP*.9,v.color)
   if city.hero.guard and city.hero.parry>0:
    city.hero.fx.bolt(city.hero.visual.hand("L"),villain.position,city.hero.origin==0)
    villain_hit("counter")
    return
   city.hero.hit(v.bolt)

# Heavyweight and Crashout stay put when hit and fight on foot. The timer is the windup the visor warns about.
func brawl(dt,v,gap):
 var h=city.hero
 villain_timer-=dt
 if villain_mode in ["ready","down"] and gap.length()>.3:
  villain.rotation.y=lerp_angle(villain.rotation.y,atan2(-gap.x,-gap.z),1-exp(-dt*(7 if villain_mode=="ready" else 1)))
 match villain_mode:
  "ready":
   if villain_timer<=.65 and villain_timer+dt>.65:villain_act("Cheer")
   elif villain_timer>.65 and gap.length()>5: # stalk closer between attacks
    villain.position=keep_in(villain.position+gap.normalized()*2.6*dt)
    if villain.player.current_animation!="Walk":villain.player.play("Walk",.2)
   if villain_timer>0:return
   if gap.length()>24:
    villain_timer=1.5
    return
   villain_way=gap.normalized() if gap.length()>.1 else Vector3.FORWARD
   villain_from=villain.position
   villain_mode="rush" if v.style=="charge" else "leap"
   villain_timer=1.15 if v.style=="charge" else .55
   if v.style=="charge":villain.player.play("Run",.1,1.9)
   else:
    villain.player.play("Land",.1)
    villain_way*=minf(gap.length(),11.0)
   city.game.sfx.play("dash",.7)
  "rush":
   var step=villain_way*17*dt
   var chest=villain.position-Vector3.UP*.25 # low enough to catch street barriers
   var next=villain.position+step
   villain.rotation.y=atan2(-villain_way.x,-villain_way.z)
   if gap.length()<1.7 and absf(h.position.y+.9-villain.position.y)<1.9:
    if h.guard and h.parry>0:
     villain_hit("counter")
     if villain:villain_down(3.0)
     return
    if h.invulnerable<=0:h.hit(v.bolt)
    h.velocity+=villain_way*14+Vector3.UP*5
    villain_mode="ready"
    villain_timer=2.2
    villain.player.play("Idle",.2)
   elif keep_in(next)!=next or h.ray(chest,chest+villain_way*1.3):
    h.fx.impact(chest+villain_way,2.2)
    h.shake=1.0
    city.game.sfx.play("thud",.8)
    villain_down(2.8)
   elif villain_timer<=0:villain_down(1.7) # ran out of road: winded
   else:villain.position=next
  "leap":
   var k=clampf(1-villain_timer/.55,0,1)
   villain.position=keep_in(villain_from+villain_way*k)+Vector3.UP*3.4*sin(PI*k)
   if k>=1:
    villain.position.y=base()+.9
    h.fx.impact(villain.position-Vector3.UP*.8,2.6)
    h.shake=1.0
    city.game.sfx.play("thud",.7)
    villain_mode="wave"
    villain_act("Punch")
    ring=keep(MeshInstance3D.new())
    ring.mesh=TorusMesh.new()
    ring.mesh.inner_radius=.93
    ring.mesh.outer_radius=1.0
    ring.mesh.rings=48
    ring.mesh.ring_segments=6
    ring.material_override=StandardMaterial3D.new()
    ring.material_override.albedo_color=Color(v.color)
    ring.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    ring.position=villain.position-Vector3.UP*.82
    add_child(ring)
    ring_size=.6
    ring_hit=false
  "wave":
   ring_size+=11*dt
   ring.scale=Vector3(ring_size,2.2,ring_size)
   var d=Vector2(h.position.x-ring.position.x,h.position.z-ring.position.z).length()
   if not ring_hit and absf(d-ring_size)<.55 and h.position.y<base()+.75:
    ring_hit=true
    if h.guard and h.parry>0:
     villain_hit("counter")
     if villain==null:return
    elif h.invulnerable<=0:
     h.hit(v.bolt)
     h.velocity+=gap.normalized()*7+Vector3.UP*6
   if ring_size>12:
    nodes.erase(ring)
    ring.queue_free()
    ring=null
    villain_down(1.9)
  "down":
   if villain_timer<=0:
    villain_mode="ready"
    villain_timer=1.7
    villain.player.play("Idle",.2)

func base():return 0.0 if arena.is_empty() else arena.at.y

func keep_in(p):
 if not arena.is_empty():return Vector3(clampf(p.x,arena.at.x-arena.half.x,arena.at.x+arena.half.x),p.y,clampf(p.z,arena.at.z-arena.half.y,arena.at.z+arena.half.y))
 return Vector3(clampf(p.x,-7.2,7.2),p.y,clampf(p.z,-30,30))

func villain_down(length):
 villain_mode="down"
 villain_timer=length
 villain.player.play("Cower",.12)
 city.game.notify("%s is stunned. Hit now!"%display_name())

func villain_act(clip):
 if villain.player.has_animation(clip):
  villain.player.stop()
  villain.player.play(clip,.08)
  villain.player.queue("Idle")

func streak(a,b,color):
 var trail=keep(city.block.box(self,(a+b)/2,Vector3(.16,.16,a.distance_to(b)),color))
 trail.look_at(b,Vector3.UP)
 var tween=create_tween()
 tween.tween_property(trail,"scale",Vector3(.04,.04,1),.2)
 tween.tween_callback(trail.queue_free)

func villain_hit(kind):
 if villain==null or untouchable or not clear_shot():return false
 var h=city.hero
 var delta=villain.position-h.position-Vector3.UP
 if kind=="strike" and delta.length()>3.4:return false
 if kind=="blast":
  var cone=.12 if h.controls.cfg.assists.get("combat targeting",true) else .94
  if delta.length()>18 or (delta.length()>3 and delta.normalized().dot(-h.pivot.global_basis.z)<cone):return false
  h.fx.bolt(h.visual.hand("R"),villain.position,h.origin==0)
  if h.combat.move=="Pulse":h.fx.bolt(h.visual.hand("L"),villain.position,h.origin==0)
 var action="Parry" if kind=="counter" else h.combat.move
 city.game.landed(villain.position+Vector3.UP*.4,action)
 if taken.has(kind):taken[kind]+=1
 if kind==learned() and villain_mode!="down" and action not in ["Pulse","Counter"]: # seen it before
  villain_act("Punch")
  city.game.sfx.play("clang" if city.game.sfx.sounds.has("clang") else "land",1.2)
  if randf()<.35:city.game.notify(display_name()+" has learned that move. Mix it up.")
  return true
 damage_villain((2 if action in ["Pulse","Counter"] or action in h.combat.HEAVY else 1)+int(villain_mode=="down"))
 return true

func damage_villain(amount):
 villain_hp=maxi(0,villain_hp-amount)
 var v=VILLAINS[villain_name]
 if villain_hp<=0:
  if villain_name in DAY_VILLAINS:city.data.day_villain=int(city.data.get("day_villain",0))+1
  city.data.villains_beaten=int(city.data.get("villains_beaten",0))+1
  city.data.learned[villain_name]="blast" if taken.blast>taken.strike else "strike"
  city.game.moments.finisher(villain.position)
  if active=="story":
   nodes.erase(villain)
   villain.queue_free()
   villain=null
   job.boss_down()
   return
  finish("success",v.win)
  return
 villain_say(v.lines[villain_hp%v.lines.size()])
 if v.has("style"):
  city.hero.fx.impact(villain.position,.8)
  if villain_mode=="ready":villain_act("Hit")
  return
 # Teleport away after each hit so the fight moves around the block: burst where they were, stagger where they land.
 city.hero.fx.impact(villain.position,.8)
 villain_spot+=1
 place_villain()
 if villain.player.has_animation("Hit"):
  villain.player.play("Hit")
  villain.player.queue("Hover" if v.hover>0 and villain.player.has_animation("Hover") else "Idle")
 villain_timer=2.0

# Echo can close an unclaimed property request; never steal a carried objective.
func resolve_partner_property(who):
 if active!="lost_property" or stage!=1 or assistant_name!=who or carried!=null:return false
 finish("success",who+" returned the student's missing bag.",who)
 return true

func danger():
 if job:return job.danger()
 match active:
  "villain":return [villain.position,10.0] if villain else []
  "ambush":return [gang.center,9.0]
  "deal":return [] if gang.quiet else [gang.center,16.0]
  "robbery":return [robber.position,4.0] if stage==0 else []
  "accident":return [Vector3(0,0,CRASH_Z),6.5]
 return []

func marker():
 if job:return job.marker()
 match active:
  "villain":return villain.position+Vector3.UP*1.6 if villain else null
  "ambush":return gang.targets()[0]+Vector3.UP*1.3 if gang and not gang.standing().is_empty() else gang.center+Vector3.UP*1.3
  "deal":return gang.center+Vector3.UP*9 if gang.quiet or gang.standing().is_empty() else gang.targets()[0]+Vector3.UP*1.3
  "robbery":
   if stage==0:return robber.position+Vector3.UP*2.4
   return bag.position+Vector3.UP if carried==null else clerk.position+Vector3.UP*2.4
  "rescue":return worker.position+Vector3.UP*1.2 if stage==0 else Vector3(9,0,RESCUE_Z)
  "accident":return driver.position+Vector3.UP*2 if not aided else wreck.position+Vector3.UP*2
  "lost_property":return search_pos+Vector3.UP if stage==1 else owner_npc.position+Vector3.UP*2.2
 return null

func objective():
 if job:return job.objective()
 match active:
  "villain":return "Suit up at the booth" if city.hero.civilian else ("Stunned! Hit now" if villain_mode=="down" else VILLAINS[villain_name].get("tip","Counter the attack or strike back"))
  "ambush":return "Suit up at the booth" if city.hero.civilian else ("They haven't noticed you   /   %d left" if gang.quiet else "Take down the crew   /   %d left")%gang.standing().size()
  "deal":
   if city.hero.civilian:return "Suit up at the booth"
   var left=gang.standing().size()
   if not gang.quiet:return "They saw you! Fight or break away   /   %d left"%left
   return ("Take the crew down quietly   /   %d left"%left) if city.hero.position.distance_to(YARD)<45 else "Get above the harbor container yard"
  "robbery":return ["Stop the fleeing robber","Return the cash to Mr. Okafor" if carried==bag else "Grab the dropped cash bag"][stage]
  "rescue":return "Reach the dangling worker   %ds"%max(0,int(70-time)) if stage==0 else "Set him down on solid ground"
  "accident":
   if not aided:return "Check on the driver"
   if not freed:return "Lift the wreck" if not city.hero.civilian else "Suit up to lift the wreck"
   return "Wait for the medics"
  "lost_property":return ["Talk to the student","Find the missing bag near the benches","Return the bag to the student"][stage]
 return ""

func alert_short():
 if job:return job.SHORT
 return {"villain":"supervillain attack","robbery":"robbery at Sunrise","rescue":"dangling worker","accident":"two-car crash","lost_property":"missing student bag","ambush":"street ambush","deal":"stolen gear deal at the harbor"}.get(active,"")

func report(by_player=true,who="A resident"):
 if active=="" or reported:return false
 reported=true
 var rewarded=by_player and active!="lost_property"
 if rewarded:city.data.money+=10
 var credit=" +$10 reporter credit." if rewarded else ""
 var source="Report filed." if by_player else who+" called it in."
 city.game.notify("CityWatch   /   "+source+credit+("  Medics en route." if active=="accident" else ("  %s on the way."%help.WHO[help.UNIT[active]] if help.UNIT.has(active) else "")))
 report_time=time
 help.dispatch(active)
 if not by_player and help.UNIT.has(active):city.game.earpiece.say("called",1)
 return true

func use_prompt(hero):
 if job:return job.use_prompt(hero)
 match active:
  "deal","ambush":return gang.use_prompt()
  "robbery":
   if stage==0 and hero.position.distance_to(robber.position)<1.8:return "Tackle the robber" if hero.civilian else "Strike to stop him   /   or Use to grab"
   if stage==1 and carried==null and hero.position.distance_to(bag.position)<1.6:return "Pick up the cash bag"
   if stage==1 and carried==bag and hero.position.distance_to(clerk.position)<2.0:return "Return the cash"
  "rescue":
   if stage==0 and hero.position.distance_to(worker.position)<2.4:return "Grab the worker" if not hero.civilian or hero.is_on_floor() else ""
   if stage==1 and hero.is_on_floor() and hero.position.y<1.0:return "Set him down safely"
  "accident":
   if not aided and hero.position.distance_to(driver.position)<1.8:return "Check on the driver"
   if not freed and hero.position.distance_to(wreck.global_position)<3.2:return "Too heavy   /   suit up first" if hero.civilian else "Lift the wreck"
  "lost_property":
   if stage==0 and hero.position.distance_to(owner_npc.position)<2.0:return "Ask about the missing bag"
   if stage==1 and hero.position.distance_to(lost_bag.position)<1.6:return "Pick up the bag"
   if stage==2 and hero.position.distance_to(owner_npc.position)<2.0:return "Return the bag"
 return ""

func use(hero):
 if use_prompt(hero)=="":return
 if job:
  job.use(hero)
  return
 match active:
  "deal","ambush":gang.use()
  "robbery":
   if stage==0:
    city.game.landed(robber.position+Vector3.UP*1.2,"tackle")
    robbery_down()
   elif carried==null:
    carried=bag
    hero.visual.grab(hero)
   else:
    hero.visual.gesture.start("give")
    clerk.say("You brought it back! Free noodles. Forever.",4)
    city.data["saved_corner"]=true
    finish("success","Robbery stopped. Mr. Okafor's register is back.")
  "rescue":
   if stage==0:
    if hero.civilian:
     city.game.notify("He's too high up. Suit up and get there.")
     return
    stage=1
    hero.carrying=true
    hero.visual.gesture.start("scoop")
    worker.say("Oh thank god. Don't drop me. Please don't drop me.",3)
   else:
    put_down(worker)
    finish("success","Worker safe on solid ground. The crowd is losing it.")
  "accident":
   if not aided and hero.position.distance_to(driver.position)<1.8:
    aided=true
    hero.visual.gesture.start("tend")
    driver.say("I'm okay... I think. Help him.",3)
    city.game.notify("Driver's conscious. Now get the passenger out.")
   elif not freed and not hero.civilian and hero.position.distance_to(wreck.global_position)<3.2:
    freed=true
    hero.visual.gesture.start("lift")
    wreck.rotation=Vector3(0,.6,0)
    wreck.position.y=.53
    city.game.notify("Wreck flipped upright. Passenger's free.")

  "lost_property":
   match stage:
    0:
     stage=1
     owner_npc.say("I was sitting near a bench. It is a brown bag.",4)
     city.game.notify("Check the marked bench area.")
    1:
     stage=2
     hero.visual.grab(hero)
     city.game.notify("Found it! Return the bag to the student.")
    2:
     hero.visual.gesture.start("give")
     finish("success","Bag returned. A small win for the neighborhood.")

func car_hit(at):
 if active=="robbery" and stage==0 and robber.position.distance_to(at)<2.6:robbery_down()
 elif villain and not untouchable and villain.position.distance_to(at)<3.2:damage_villain(3)
 elif job and job.car_hit(at):return
 elif gang:
  gang.noise(at)
  gang.area(at,2.6,4)

func hit(kind):
 if kind=="super": # the game deals that one out to people; machines take it here
  if job and job.foes():job.hit(kind)
  return
 if villain and villain_hit(kind):return
 if job and job.hit(kind):return
 if gang and gang.hit(kind):return
 if city.game.incident.info.closed and kind=="blast":
  var h=city.hero
  var start=h.visual.hand("R")
  var aim=-h.pivot.global_basis.z
  var wall=h.ray(start,start+aim*24)
  h.fx.bolt(start,wall.position if wall else start+aim*12,h.origin==0)
  if gang and wall: # a missed shot is bait
   h.fx.impact(wall.position,.5)
   gang.noise(wall.position)
 if active=="robbery" and stage==0 and city.hero.position.distance_to(robber.position)<3.2:
  city.game.landed(robber.position+Vector3.UP*1.2,"Blast" if kind=="blast" else city.hero.combat.move)
  robbery_down()
