extends Node3D
## 911 for Westbrook. Someone who can really see the trouble phones it in, then police, medics or the fire
## engine drive to the scene, take a little weight off the hero, and leave when it is over.
const NPC=preload("res://npc.gd")
const UNIT={"sos":"Police","robbery":"Police","ambush":"Police","deal":"Police","villain":"Police","chase":"Police","train":"Police","rescue":"FireTruck","fire":"FireTruck","copter":"Ambulance","parade":"Police","standoff":"Police","blackout":"FireTruck","snatch":"Police","countdown":"FireTruck","streetrace":"Police","skyheist":"Police","turfwar":"Police","rampage":"Police","bank":"Police","fine":"Police"}
const WHO={"Police":"Police are","FireTruck":"The fire engine is","Ambulance":"An ambulance is"}
const CALLS={
 "robbery":["Yes, hello, he just robbed the Sunrise store! He's RUNNING!"],
 "ambush":["There's like six guys on one delivery rider! Loop Street! Hurry!","911? It's a gang. A whole gang. Please come quick."],
 "deal":["There's fighting at the harbor containers! I can hear it from here!"],
 "villain":["It's a supervillain. No, a REAL one. Loop Street!","Send everybody. I mean everybody."],
 "chase":["A van just went through a red light. And a mailbox. It's still going!"],
 "rescue":["A man is hanging off the building! By a strap!"],
 "accident":["Two cars, bad crash, somebody's stuck inside!"],
 "fire":["Apartments on Loop Street, there's smoke everywhere, people are still up there!"],
 "copter":["A helicopter is falling. Yes. A helicopter. I'm looking at it."],
 "parade":["Somebody just jumped the parade! They cut the big balloon loose!"],
 "snatch":["Kid on a skateboard just took a lady's bag! He WAVED at me!"],
 "countdown":["There's a barrel on my corner and it's ticking. And it has EARS."],
 "streetrace":["Three race cars just went through the crosswalk! I was IN the crosswalk!"],
 "skyheist":["The bank is... there's a hole where the bank was. They took the VAULT. It's FLYING."],
 "bank":["They're robbing Westbrook Savings! One of them BOWED at me!"],
 "turfwar":["It's a gang fight. No, two gangs. No, they're fighting EACH OTHER."],
 "rampage":["There's a robot. A big one. It's bigger than my building. I'm looking UP at it."],
 "standoff":["A man's got somebody outside the market. Please hurry. Please."],
 "blackout":["The whole street just went dark! Everything! Is it just us?"],
 "train":["The elevated isn't stopping! It just went through the station!"]}
const ARRIVE={"Police":["Westbrook PD! Everybody back up!","Hero's got it. Hold the line."],"FireTruck":["Engine 9 on scene. Get that hose up!"],"Ambulance":["Medics here. Who's hurt?"]}
const LEAVE={"success":["We'll take it from here. Nice work.","You make us look bad, you know that?"],"fail":["We've got it. Everyone go home."]}
# Lens positions on each light bar: height, z, bar width.
const BARS={"Police":[1.73,-.2,1.22],"Ambulance":[2.74,.55,1.7],"FireTruck":[2.87,3.1,1.8]}
const SPEED=17.0
var events
var caller=null
var call_time=0.0
var look=0.0
var rig=null
var kind=""
var unit=""
var way=Vector3.BACK
var goal=Vector3.ZERO
var stage="" # drive, tail, scene, leave
var clock=0.0
var crew=[]
var lens=[]
var siren
var hose
var shift=0.0
var sos=false # Jordan called them for the hero, not for the crime

func setup(e):events=e

func reset():
 hang_up()
 clear()

func hang_up():
 caller=null
 call_time=0.0

func clear():
 for n in crew:if is_instance_valid(n):n.queue_free()
 crew.clear()
 lens.clear()
 if is_instance_valid(hose):hose.queue_free()
 hose=null
 if is_instance_valid(rig):
  events.city.block.districts.blockers.erase(rig)
  events.city.block.districts.sirens.erase(rig)
  rig.queue_free()
 rig=null
 stage=""
 sos=false

func tick(dt):
 watch(dt)
 if rig:drive(dt)

# ---------- the phone call ----------
func watch(dt):
 if events.active=="" or events.reported or not CALLS.has(events.active):
  hang_up()
  return
 # Nobody got a call out? The city still notices. Help never waits for the hero to ask.
 if events.time>14 and UNIT.has(events.active) and not (events.gang and events.gang.quiet):
  hang_up()
  events.report(false,"The city")
  return
 if caller:
  if not is_instance_valid(caller) or caller.state!="phone": # had to run: somebody else will have to call
   hang_up()
   look=1.0
   return
  call_time-=dt
  if call_time<=0:
   caller.remember("reported")
   caller.remember("emergency")
   var who=caller.id
   hang_up()
   events.report(false,who)
  return
 look-=dt
 if look>0 or events.time<2.0 or (events.gang and events.gang.quiet and events.active!="ambush"):return
 look=.7
 var at=events.marker()
 if at==null:return
 var best=null
 for n in events.city.crowd:
  if n.child or not n.visible or n.has_meta("crossing") or not n.state in ["walk","wait","phone","react"]:continue
  if (best==null or n.position.distance_squared_to(at)<best.position.distance_squared_to(at)) and sees(n,at):best=n
 if best:ring(best,at)

func sees(n,at):
 var eye=n.position+Vector3.UP*1.6
 if eye.distance_to(at)>(75.0 if events.job else 36.0):return false
 var wall=events.city.hero.ray(eye,at)
 return wall.is_empty() or wall.position.distance_to(at)<5.0

func ring(n,at):
 caller=n
 call_time=3.2
 n.path=[]
 n.set_meta("next","")
 n.set_meta("saw_hero",Time.get_ticks_msec())
 n.state="phone"
 n.focus=at
 n.timer=9.0
 var lines=CALLS[events.active]
 n.say(lines[randi()%lines.size()],3.6)

# ---------- the drive ----------
# Nearest stretch of road to the trouble: [point to stop at, direction, where to start].
func route(at):
 if absf(at.x)<16 and absf(at.z)<34:return [Vector3(-4.9,0,clampf(at.z-8.5,-20,24)),Vector3.BACK,Vector3(-4.9,0,-33)]
 var best=null
 for r in [[0,-40.0,-110,110],[0,40.0,-110,110],[0,82.0,-100,110],[1,40.0,-110,112],[1,-42.0,-110,112],[1,-82.0,-110,34]]:
  var along=clampf(at.z if r[0]==0 else at.x,r[2]+12,r[3]-12)
  var p=Vector3(r[1],0,along) if r[0]==0 else Vector3(along,0,r[1])
  if best==null or p.distance_squared_to(Vector3(at.x,0,at.z))<best[0].distance_squared_to(Vector3(at.x,0,at.z)):best=[p,r]
 var r=best[1]
 var axis=Vector3.BACK if r[0]==0 else Vector3.RIGHT
 var spot=best[0].dot(axis)
 var d=axis if spot-r[2]>r[3]-spot else -axis # come from the longer side
 var side=Vector3(-d.z,0,d.x)*3.1
 var run=minf(80.0,(spot-r[2]) if d==axis else (r[3]-spot))
 return [best[0]-d*7+side,d,best[0]-d*run+side]

# The hero is going down. Whoever is on the way, or already here, comes for him.
func backup():
 if stage=="scene":
  rally()
  return
 dispatch("sos",events.city.hero.position)
 kind=events.active
 sos=true

# Two crooks quit, the rest flinch, a villain loses his footing, and the hero gets his breath back.
func rally():
 var h=events.city.hero
 h.hp=maxi(h.hp,50)
 if events.villain and events.villain_mode!="down" and events.villain.visible:events.villain_down(3.0)
 if events.gang:
  for i in 2:if events.gang:events.gang.give_up()
 if not crew.is_empty():crew[0].say(["Westbrook PD! Get away from the hero!","We got you! Stay behind the car!"][randi()%2],3)

func dispatch(what,at=null):
 if not UNIT.has(what):return
 clear()
 kind=what
 unit=UNIT[what]
 var plan=route(at if at!=null else events.marker())
 goal=plan[0]
 way=plan[1]
 rig=AnimatableBody3D.new()
 rig.sync_to_physics=false
 add_child(rig)
 var body=MeshInstance3D.new()
 rig.add_child(body)
 var kit=events.city.block.borough
 body.mesh=kit.library[unit]
 body.material_override=kit.enamel()
 var box=body.mesh.get_aabb()
 var c=CollisionShape3D.new()
 c.shape=BoxShape3D.new()
 c.shape.size=Vector3(box.size.x*.84,box.size.y*.8,box.size.z*.96)
 c.position=Vector3(0,box.size.y*.42,box.get_center().z)
 rig.add_child(c)
 rig.position=plan[2]
 rig.rotation.y=atan2(way.x,way.z)
 for s in [-1,1]:
  var b=BARS[unit]
  var l=events.city.block.box(rig,Vector3(s*b[2]*.29,b[0],b[1]),Vector3(b[2]*.4,.18,.3),"ff3b46" if s<0 else "4a86ff")
  l.material_override=events.city.game.smash.paint("ff5a5f" if s<0 else "6aa2ff",true)
  l.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if not events.city.game.lite():
   var o=OmniLight3D.new()
   l.add_child(o)
   o.position=Vector3(0,.5,0)
   o.omni_range=9
   o.light_energy=1.6
   o.light_color=Color("ff3b46" if s<0 else "3b78ff")
  lens.append(l)
 siren=AudioStreamPlayer3D.new()
 rig.add_child(siren)
 siren.stream=events.city.game.sfx.sounds.siren
 siren.volume_db=-7
 siren.unit_size=11
 siren.max_distance=130
 siren.play()
 stage="tail" if what=="chase" else "drive"
 events.city.block.districts.sirens.append(rig)

func drive(dt):
 clock+=dt
 # Two and a half swaps a second: reads as an emergency, stays below photosensitive flash rates.
 var beat=fmod(clock*(1.25 if events.city.game.controls.cfg.get("effects",true) else .4),1.0)<.5
 lens[0].visible=beat
 lens[1].visible=not beat
 for n in crew:
  if n.tick(dt) and n.state=="walk":
   n.state="wait"
   n.timer=1e9
 match stage:
  "drive":
   var left=(goal-rig.position).dot(way)
   rig.position+=way*clampf(minf(SPEED,left*1.6),0.0,SPEED)*dt
   if left<.6:arrive()
  "tail": # right behind the getaway van, keeping the pressure on
   if events.active!=kind:leave()
   else:
    var v=events.job.van
    var to=v.position-events.job.way*10.5
    var step=(to-rig.position).limit_length((events.job.pace+7)*dt)
    rig.position+=step
    if step.length()>.01:rig.rotation.y=lerp_angle(rig.rotation.y,atan2(step.x,step.z),1-exp(-dt*6))
    events.job.pressure=.86
  "scene":
   if absf(rig.position.x)<9 and events.city.block.hazard_z>900:events.city.block.hazard_z=rig.position.z
   if events.active!=kind:
    shift-=dt
    if shift<=0:leave()
   else:
    shift=5.0
    help(dt)
  "leave":
   rig.position+=way*minf(SPEED,(clock-shift)*7)*dt
   if clock-shift>9 or rig.position.distance_to(events.city.hero.position)>120 or absf(rig.position.x)>118 or absf(rig.position.z)>118:clear()
   elif absf(rig.position.x)<9 and rig.position.z>32:clear()

func arrive():
 stage="scene"
 shift=5.0
 clock=0.0
 siren.stop()
 var d=events.city.block.districts
 d.sirens.erase(rig)
 d.blockers.append(rig)
 var side=Vector3(-way.z,0,way.x)
 var at=events.marker()
 for i in 2:
  var n=NPC.new()
  add_child(n)
  n.setup(870+i,["Officer Reyes","Officer Lind"][i] if unit=="Police" else (["Captain Moss","Firefighter Ito"][i] if unit=="FireTruck" else ["Medic Sol","Medic Bea"][i]),{"Police":3,"FireTruck":4,"Ambulance":2}[unit])
  n.said.connect(events.city.speak)
  n.position=rig.position+way*(3.0+i*.8)+side*(1.9 if i==0 else -1.9)
  n.state="wait"
  n.timer=1e9
  n.focus=at if at!=null else rig.position+way*20
  crew.append(n)
  if at==null:continue
  var off=Vector3(at.x-rig.position.x,0,at.z-rig.position.z).normalized()
  if unit=="Police": # car between them and the trouble
   n.position=rig.position-off*1.9+Vector3(-off.z,0,off.x)*(1.1 if i==0 else -1.1)
  elif at.y<4: # everyone else goes to where it hurts
   n.go([Vector3(at.x,0,at.z)-off*(2.6+i*.7)+Vector3(-off.z,0,off.x)*(.9 if i==0 else -.9)],2.8)
 crew[0].say(ARRIVE[unit][randi()%ARRIVE[unit].size()],3)
 if sos:
  rally()
  return
 match kind:
  "ambush","deal","parade","turfwar","bank":if events.gang:events.gang.give_up()
  "robbery":
   if events.stage==0:
    events.blocked=true
    events.robber.path=[]
    events.robber.focus=rig.position
  "rescue":
   events.time-=25
   events.worker.say("Is that a fire truck?! I can hold on for a fire truck!",3)
  "train":
   events.job.top=18.0
   events.city.game.notify("Dispatch cut half the power. The train is slowing")

# The engine crew keeps a hose on the worst window; the hero still does the carrying.
func help(dt):
 if kind!="fire" or events.job.held or events.job.done>0:return
 var hot=events.job.spots.filter(func(s):return s.state=="trapped" and s.heat>0)
 if hot.is_empty():
  if is_instance_valid(hose):hose.hide()
  return
 var at=hot[-1].at+Vector3(-.4,.7,0)
 if hose==null:
  hose=CPUParticles3D.new()
  add_child(hose)
  hose.amount=110
  hose.lifetime=1.1
  hose.spread=2.5
  hose.gravity=Vector3.DOWN*9
  hose.scale_amount_min=.5
  hose.scale_amount_max=1.3
  hose.mesh=SphereMesh.new()
  hose.mesh.radius=.05
  hose.mesh.height=.1
  hose.mesh.radial_segments=6
  hose.mesh.rings=3
  hose.mesh.material=events.city.game.smash.paint("bfe6ff",true)
 hose.show()
 hose.position=rig.position+Vector3.UP*3.2
 var gap=at-hose.position
 var v=gap/1.0+Vector3.UP*4.5
 hose.direction=v.normalized()
 hose.initial_velocity_min=v.length()*.97
 hose.initial_velocity_max=v.length()*1.03
 if fmod(clock,8.0)<dt and clock>1:events.job.cool_down(hot[-1])

func leave():
 var talk=LEAVE.get(events.last_result,LEAVE.fail)
 if not crew.is_empty():crew[0].say(talk[randi()%talk.size()],3)
 for n in crew:n.visible=false
 if is_instance_valid(hose):hose.hide()
 if stage=="tail":way=rig.basis.z
 else:rig.rotation.y=atan2(way.x,way.z)
 stage="leave"
 shift=clock
 var b=events.city.block
 b.districts.blockers.erase(rig)
 if absf(rig.position.x)<9 and events.active=="":b.hazard_z=999.0
