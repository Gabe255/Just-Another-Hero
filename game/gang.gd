extends Node3D
## Street brawl: thugs circle, take turns swinging, and get knocked into each other.
## One attacker commits at a time and every swing has a windup, so blocks and dodges are always readable.
const NPC=preload("res://npc.gd")
const KINDS={
 "brawler":{"hp":6,"size":1.0,"model":"RobberOlive","reach":1.5,"wind":.55,"hurt":11,"clip":"Punch"},
 "kicker":{"hp":6,"size":.97,"model":"RobberPunk","reach":1.7,"wind":.5,"hurt":11,"clip":"Kick"},
 # Too heavy to interrupt with light hits. Finishers, counters and thrown friends still floor him.
 "bruiser":{"hp":11,"size":1.12,"model":"RobberHeavy","reach":1.7,"wind":.75,"hurt":14,"clip":"Punch"},
 "shooter":{"hp":4,"size":.98,"model":"RobberTrack","reach":9.0,"wind":.9,"hurt":9,"clip":"Shoot"},
 # Turns away everything from the front until something heavy breaks his guard.
 "shield":{"hp":6,"size":1.05,"model":"RobberGoalie","reach":1.6,"wind":.65,"hurt":10,"clip":"Punch"},
 # Hovers out of reach and takes shots. Alone, he makes a run for it across the rooftops.
 # Magnet boots: stands on the side of a building and shoots down. Climb, fly or blast him off.
 "wall":{"hp":3,"size":.98,"model":"RobberClimber","reach":16.0,"wind":1.1,"hurt":9,"clip":"Shoot"},
 "jet":{"hp":3,"size":.98,"model":"RobberFlyer","reach":16.0,"wind":1.0,"hurt":8,"clip":"Shoot"},
 # Runs a hideout. Never turns his back while his crew is still standing.
 "boss":{"hp":20,"size":1.18,"model":"RobberBoss","reach":1.9,"wind":.62,"hurt":16,"clip":"Kick"},
 "nemesis":{"hp":12,"size":1.1,"model":"RobberRival","reach":1.6,"wind":.5,"hurt":11,"clip":"Kick"}}
# One colour per crew, one silhouette per job, so you can read a fight from across the street. % is the crew colour.
const CREWS=["d8434a","9a4fd0","f08a2c","b8cc3a"]
const GEAR={"brawler":"Beanie:% Bandana:%","kicker":"HairCrest:%","shooter":"CapBack:% Shades -Pack","boss":"SunHat:1c1c28 Shades"}
# Hired help: the same body in every crew, wearing its color, so you know the trick before he does it.
const HIRED=["shield","wall","jet","bruiser","nemesis"]
const WRESTLERS=["The Salt Street Crew","The Neon Rats","The Understudies","The Redliners","The Frequent Flyers"]
# Every crew in town, dressed by its own idea of a good outfit. Tints keep five of them from looking like clones.
const CREW={
 "The Dockyard Kings":{"body":"RobberDocker","color":"ff8a3d","tints":[{},{"Denim_Fabric":"e8742f"},{"Shoe_Fabric":"c8433f"}]},
 "The Salt Street Crew":{"body":"RobberSurf","color":"6fe6ff","tints":[{},{"Crew_Fabric":"ffd23c"},{"Denim_Fabric":"ff4f7a","Fold_Fabric":"ff4f7a"}]},
 "The Overdues":{"body":"RobberPunk","color":"b8ff5a","tints":[{},{"Navy_Fabric":"8fd77a","Crew_Fabric":"8fd77a"},{"Denim_Fabric":"4a3b6b"}]},
 "The Night Gardeners":{"body":"RobberGarden","color":"ff6fae","tints":[{},{"Cloth_Fabric":"6b4a8a","Fold_Fabric":"513769"},{"Denim_Fabric":"8fd77a"}]},
 "The Suits":{"body":"RobberAgent","boss":"RobberBoss","color":"ffd23c","tints":[{},{"Crew_Fabric":"d8434a"},{"Denim_Fabric":"33415f","Cloth_Fabric":"33415f","Navy_Fabric":"26314a","Fold_Fabric":"26314a"}]},
 "The Neon Rats":{"body":"RobberRat","color":"b8ff3c","tints":[{},{"Crew_Fabric":"ff4fa0"},{"Crew_Fabric":"3cf0ff"}]},
 "The Understudies":{"body":"RobberMask","color":"ffd23c","tints":[{},{"Denim_Fabric":"1f3b6c"},{"Denim_Fabric":"1f5a40"}]},
 "The Redliners":{"body":"RobberRacer","color":"d8434a","tints":[{},{"Denim_Fabric":"2f6bd8","Cloth_Fabric":"2f6bd8","Fold_Fabric":"234fa0"},{"Denim_Fabric":"2fae5d","Cloth_Fabric":"2fae5d","Fold_Fabric":"218045"}]},
 "The Chrome Hounds":{"body":"RobberHeavy","color":"ff8a3d","tints":[{},{"Crew_Fabric":"ffd23c"},{"Crew_Fabric":"6fe6ff"}]},
 "The Frequent Flyers":{"body":"RobberTrack","color":"6fe6ff","tints":[{}]}}
# Crews that still have a hideout. Clear them all and they go back to working for whoever pays.
static func free_crews(cleared):
 var left=CREW.keys().filter(func(k):return not k in cleared)
 return left if not left.is_empty() else CREW.keys()
const JACKET={"RobberOlive":"5d6232","RobberTrack":"1a2751","RobberBomber":"6b1721"}
const NAMES=["Lugnut","Two-Tone","Sidewalk Sam","Dizzy","Brickhouse","Static Cling"]
const RUN=[Vector3(0,20,-30),Vector3(0,24,-84),Vector3(-40,26,-82),Vector3(-40,22,-20),Vector3(-40,20,40),Vector3(0,18,40),Vector3(40,20,40),Vector3(40,24,-40),Vector3(40,24,-82)]
const GUNS=["shooter","jet","wall"]
const OUTLINE=preload("res://assets/art/shaders/comic_rim.gdshader")
static var rims={}
const TAUNTS=["Get him!","That's a costume. He's wearing a COSTUME.","You picked the wrong street!","Everybody at once! Wait, not me!"]
var events
var hero
var thugs=[]
var turn=.9
var center=Vector3.ZERO
var posts=[] # patrol pairs; a crew with posts starts out unaware
var quiet=false
var ghost=true # nobody has raised the alarm yet
var focus=null # what a crew standing around is looking at
var nervous=false # they have found a sleeping friend
var lost=0.0
var take={} # the silent takedown being performed
var held=null # the thug in the hero's hands
var held_time=0.0
var level=1 # 0 story, 1 normal, 2 hard
var run_time=0.0
var run_leg=0

func setup(e,at,roster,beats=[],skins=[]):
 events=e
 hero=e.city.hero
 center=at
 level=int(e.city.game.profile.data.get("difficulty",1))
 for i in roster.size():
  var k=KINDS[roster[i]]
  var crew=skins[i%skins.size()] if skins else ""
  var skin=CREW.get(crew,{})
  if roster[i]=="bruiser" and (crew in WRESTLERS or (crew=="" and i%4<2)):
   k=k.duplicate()
   k.model="RobberLucha"
  if skin and not roster[i] in HIRED:
   k=k.duplicate()
   k.model=skin.get("boss",skin.body) if roster[i]=="boss" else skin.body
  var n=NPC.new()
  add_child(n)
  n.setup(700+i,"Thug",1,"res://assets/street_npcs/%s.glb"%k.model)
  n.scale=Vector3.ONE*k.size
  n.said.connect(events.city.speak)
  n.position=at+Vector3(cos(i*TAU/roster.size()),0,sin(i*TAU/roster.size()))*2.2
  if roster[i] in GUNS:n.visual.attach("res://assets/street_npcs/Pistol.glb","GunHand")
  dress(n,roster[i],skin,i)
  thugs.append({"n":n,"kind":roster[i],"k":k,"hp":maxi(2,k.hp+[-1,0,2][level]),"mode":"circle","t":0.0,"v":Vector3.ZERO,"slot":i*TAU/roster.size(),"spin":0.0,"eye":0.0,"leg":0,"goal":at,"knows":[]})
 for t in thugs:
  if t.kind!="wall":continue
  t["perch"]={}
  for way in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
   var from=at+Vector3.UP*(4.6+t.slot*.4)+way.cross(Vector3.UP)*2
   var hit=hero.ray(from,from+way*18)
   if hit and absf(hit.normal.y)<.2 and (t.perch.is_empty() or hit.position.distance_to(from)<t.perch.position.distance_to(from)):t.perch=hit
  if t.perch.is_empty():t.kind="shooter"
  else:cling(t)
 posts=beats
 quiet=not posts.is_empty()
 if not quiet:
  thugs[0].n.say(TAUNTS[randi()%TAUNTS.size()],3)
  return
 for i in thugs.size():
  thugs[i].mode="guard"
  thugs[i].n.position=posts[i][0]
  thugs[i].t=i*.7
  if focus!=null:thugs[i].n.rotation.y=atan2(posts[i][0].x-focus.x,posts[i][0].z-focus.z)

func dress(n,kind,skin={},i=0):
 var tone=CREWS[posmod(int(center.x/37)+int(center.z/41)*3,CREWS.size())]
 if skin:tone=skin.color
 var jacket=JACKET.get(KINDS[kind].model,tone)
 var dark=Color(tone).darkened(.3).to_html(false)
 if kind in HIRED:
  if kind!="nemesis":n.tint({"Crew_Fabric":tone})
 elif skin and skin.body!="RobberTrack":
  if kind!="boss":n.tint(skin.tints[i%skin.tints.size()])
 elif kind=="boss":n.tint({"Denim_Fabric":tone,"Cloth_Fabric":tone,"Fold_Fabric":dark,"Crew_Fabric":"ffd23c"})
 if not skin and kind=="kicker":n.tint({"Navy_Fabric":tone,"Crew_Fabric":tone})
 if kind in GEAR and (not skin or skin.body=="RobberTrack"):n.wear(GEAR[kind].replace("%",tone)+(" Back:"+jacket if "-Pack" in GEAR[kind] else ""))
 var b=events.city.block
 if kind=="shield":
  var plate=Node3D.new()
  n.add_child(plate)
  plate.name="Shield"
  plate.position=Vector3(0,1.02,-.52)
  # Somebody's car door. Somebody is going to be upset.
  for q in [[0,-.24,0,.94,.8,.07,tone],[0,-.3,-.03,.8,.1,.04,dark],[0,.44,0,.8,.44,.03,"9fc6e2"],[0,.68,0,.86,.07,.07,"14182a"],[-.42,.42,0,.07,.54,.07,"14182a"],[.42,.42,0,.07,.54,.07,"14182a"],
   [.3,.06,-.05,.2,.05,.05,"d9dee8"],[-.5,.24,-.09,.2,.15,.12,tone],[-.12,.5,-.02,.09,.3,.02,"e8f6ff"]]:b.box(plate,Vector3(q[0],q[1],q[2]),Vector3(q[3],q[4],q[5]),q[6])
 if kind=="jet":
  var pack=Node3D.new()
  n.add_child(pack)
  pack.name="Jet"
  pack.position=Vector3(0,.84,.23) # under the bells of the pack he wears
  for x in [-.086,.086]:
   var fire=b.box(pack,Vector3(x,0,0),Vector3(.09,.34,.09),"ffd45c")
   fire.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   fire.name="Fire%d"%(1+int(x>0))

# One color, one meaning: a red outline means "about to hit you", nothing else on the street uses it.
func rim(t,tint):
 if t.get("rim","")==tint:return
 t["rim"]=tint
 if tint!="" and not rims.has(tint):
  rims[tint]=ShaderMaterial.new()
  rims[tint].shader=OUTLINE
  rims[tint].set_shader_parameter("ink",Color(tint))
  rims[tint].set_shader_parameter("width_px",5.0)
 for m in t.n.visual.model.find_children("*","MeshInstance3D",true,false):
  m.material_overlay=rims[tint] if tint!="" else null
  if tint=="" or m.get_parent() is BoneAttachment3D or t.n.visual.worn.is_empty():continue
  m.material_overlay=rims[tint].duplicate() # the body's own palette tells the rim which clothes are off
  m.material_overlay.shader=preload("res://assets/art/shaders/people_rim.gdshader")
  m.material_overlay.set_shader_parameter("palette",t.n.visual.palette)

func standing():return thugs.filter(func(t):return t.hp>0)

func chest(t):return t.n.position+(t.n.global_basis.y.normalized() if t.kind=="wall" else Vector3.UP)

func targets():return standing().map(chest)

const ONCE=["Hit","Punch","Kick","Shoot"]
func play(t,clip,rate=1.0,blend=.1):
 var p=t.n.visual.player
 if p.has_animation(clip) and (p.current_animation!=clip or clip in ONCE):
  p.play(clip,blend,rate)
  if clip in ONCE:p.seek(0,false)

# Clips only move when told to. Feet keep pace with the ground: planted feet travel 1.58 m/s walking, 5.6 running.
# Going backwards plays backwards, and the hips turn toward where he's going while his chest stays on you.
const PACE={"Walk":1.58,"Run":5.6}
func step(t,dt):
 var p=t.n.visual.player
 if not p.is_playing():return
 var clip=p.current_animation
 var go=t.get("go",Vector3.ZERO)
 t["go"]=Vector3.ZERO
 var rate=1.0
 var hip=0.0
 if clip in PACE:
  rate=maxf(.55,go.length()/PACE[clip])
  if go.length()>.1:
   hip=wrapf(atan2(-go.x,-go.z)-t.n.rotation.y,-PI,PI)
   if absf(hip)>1.9:
    hip-=signf(hip)*PI
    rate=-rate
 t["hip"]=lerp_angle(t.get("hip",0.0),clampf(hip,-1.15,1.15),1-exp(-dt*9))
 var length=p.current_animation_length
 var to=p.current_animation_position+dt*rate*p.get_playing_speed()
 if not clip in ONCE and (to>=length or to<0):p.seek(fposmod(to,length),true)
 p.advance(dt*rate)
 if absf(t.hip)>.02:t.n.visual.hips(t.hip)

# Soonest swing for the danger cue: [position, seconds left] or null.
func threat():
 var best=null
 for t in thugs:
  if t.mode=="wind" and (best==null or t.t<best[1]):best=[chest(t),t.t]
 return best

func tick(dt):
 if not take.is_empty():tick_take(dt)
 if quiet:
  watch(dt)
  for t in thugs:step(t,dt)
  return
 # Break line of sight for long enough and the crew goes back to its rounds.
 if not posts.is_empty() and not standing().is_empty():
  var gone=hero.position.distance_to(center)>34 or standing().all(func(t):return not hero.ray(eyes(t),hero.position+Vector3.UP*1.2).is_empty())
  lost=lost+dt if gone else 0.0
  if lost>9 and thugs.all(func(t):return t.mode in ["circle","out"]):
   quiet=true
   lost=0
   for t in standing():
    t.mode="guard"
    t.eye=0.0
    t.t=randf()*2
   standing()[0].n.say("Lost him. Back to work. Nobody tell the boss.",3)
   return
 turn-=dt*[.7,1.0,1.35][level]
 if held:tick_held(dt)
 for t in thugs:rim(t,"ff4152" if t.mode=="wind" and t.t<.5 else "")
 # One at a time in story mode; a full crew sends two. Whoever the hero is not looking at goes first.
 var crowd=standing().size()
 var allowed=[1,2 if crowd>3 else 1,2][level]
 var busy=thugs.filter(func(t):return t.mode in ["close","wind","swing"]).size()>=allowed
 var order=thugs.duplicate()
 if turn<=0 and not busy:
  var look=-hero.visual.global_basis.z
  order.sort_custom(func(a,b):return look.dot((a.n.position-hero.position).normalized())<look.dot((b.n.position-hero.position).normalized()))
 var hunting=hero.position.distance_to(center)<26 and not hero.civilian and hero.position.y<9
 for t in order:
  t.t-=dt
  t.slot+=dt*.35
  if t.kind=="jet" and t.hp>0 and t.mode in ["circle","close","wind","swing","stagger"]:hover(t,dt)
  match t.mode:
   "run":flee(t,dt)
   "circle":
    var gap=hero.position-t.n.position
    gap.y=0
    if not hunting:
     play(t,"Idle")
     t.n.face(center,dt)
     continue
    t.n.face(hero.position,dt)
    var near=gap.length()
    if turn<=0 and not busy and near<{"shooter":11.0,"jet":16.0,"wall":16.0}.get(t.kind,5.5):
     busy=true
     t.mode="close"
     t.t=1.3
     turn=randf_range(.35,.8)
     continue
    var ring={"shooter":7.0,"jet":8.5}.get(t.kind,3.6)
    walk(t,hero.position+Vector3(cos(t.slot),0,sin(t.slot))*ring,2.2 if near<7 else 4.6,dt)
   "close": # step in, then commit
    var way=hero.position-t.n.position
    way.y=0
    t.n.face(hero.position,dt*2)
    if way.length()>t.k.reach and t.t>0:walk(t,hero.position,4.8,dt)
    else:
     t.mode="wind"
     t.t=t.k.wind*[1.35,1.0,.8][level]
     play(t,"Aim" if t.kind in GUNS else "Idle")
   "wind":
    t.n.face(hero.position,dt*(1.0 if t.t>.15 else 0.0))
    if t.t<=0:strike(t)
   "swing","stagger":
    slide(t,dt)
    if t.t<=0:t.mode="circle"
   "fly":fly(t,dt)
   "rise":
    t.n.rotation.x=lerpf(t.n.rotation.x,0,1-exp(-dt*9))
    if t.t<=0:
     t.n.rotation.x=0
     t.n.position.y=0
     t.mode="circle"
 for t in thugs:
  step(t,dt)
  if t.kind=="wall" and t.mode!="fly" and t.hp>0:cling(t)
  stance(t,hunting,dt)
 # Nobody stands inside anybody else.
 for i in thugs.size():
  for j in i:
   var a=thugs[i]
   var b=thugs[j]
   if a.hp<=0 or b.hp<=0 or "wall" in [a.kind,b.kind] or "fly" in [a.mode,b.mode]:continue
   var d=a.n.position-b.n.position
   d.y=0
   if d.length()<.9 and d.length()>.01:
    a.n.position+=d.normalized()*(.9-d.length())*.5
    b.n.position-=d.normalized()*(.9-d.length())*.5

# How each kind squares up: [arm raise L, R, elbow L, R, elbows out, lean, crouch, bounce]
const STANCE={
 "brawler":[-.92,-.5,-1.65,-2.1,-.42,.16,.42,.5],   # boxer
 "kicker":[-.62,-.15,-1.15,-1.7,-.16,-.04,.3,1.0],      # light on his feet, hands low
 "bruiser":[-.72,-.72,-.8,-.8,.3,.34,.55,.18],     # wrestler, arms wide
 "shield":[-.8,-.1,-1.3,-1.5,-.3,.26,.5,.15],      # tucked in behind the plate
 "boss":[-.12,-.42,-1.5,-1.75,-.2,-.06,.2,.12],       # not worried about you
 "nemesis":[-1.15,-.62,-1.05,-2.0,-.4,.1,.4,.8]}
func stance(t,hunting,dt):
 var pose=STANCE.get(t.kind,[])
 if pose.is_empty() or not t.n.visual or t.hp<=0:return
 var on=hunting and t.mode in ["circle","close","wind"]
 t["up"]=move_toward(t.get("up",0.0),1.0 if on else 0.0,dt*(5.0 if on else 9.0))
 var w=smoothstep(0,1,t.up)
 if w<=0:return
 var v=t.n.visual
 var still=v.player.current_animation=="Idle"
 var beat=sin(hero.clock*(5.2 if pose[7]>.3 else 2.4)+t.slot*3)
 var load=1.0-clampf(t.t/t.k.wind,0,1) if t.mode=="wind" else 0.0 # winding up: the back hand loads
 var set_bone=func(bone,x,z=0.0,yaw=0.0):
  var was=v.rig.get_bone_pose_rotation(v.ids[bone])
  v.bend(bone,x,z,yaw)
  v.rig.set_bone_pose_rotation(v.ids[bone],was.slerp(v.rig.get_bone_pose_rotation(v.ids[bone]),w))
 for k in 2:
  var s=[".L",".R"][k]
  var side=[1,-1][k]
  set_bone.call("UpperArm"+s,pose[k]+.07*beat*pose[7]+(1.0*load if k==1 else -.15*load),side*pose[4])
  set_bone.call("ForeArm"+s,pose[k+2]+.05*beat)
  if still:
   var sink=pose[6]*(1+.16*beat*pose[7])
   set_bone.call("UpLeg"+s,-sink*[1.25,.35][k],side*.12)
   set_bone.call("Leg"+s,sink*[1.45,1.3][k])
   set_bone.call("Foot"+s,-sink*[.2,.95][k])
 set_bone.call("Spine",pose[5]*.6+.2*load,0,-.22*(1+load))
 set_bone.call("Head",-pose[5]*.5,0,.22*(1+load))
 var low=t.get_or_add("stand",v.model.position.y)
 v.model.position.y=lerpf(v.model.position.y,low-(w*(1-cos(pose[6]))*.8 if still else 0.0),1-exp(-dt*14))

func walk(t,goal,pace,dt):
 var d=goal-t.n.position
 d.y=0
 if d.length()<.35:
  if t.kind!="jet":play(t,"Idle",1,.2)
  return
 # Slide around walls, crates and cars instead of jogging in place against them.
 for bend in [0.0,.8,-.8,1.5,-1.5]:
  var way=d.normalized().rotated(Vector3.UP,bend)
  if hero.ray(chest(t),chest(t)+way*.75).is_empty():
   t.n.position+=way*minf(pace*dt,d.length())
   t["go"]=way*pace
   break
 play(t,"Fly" if t.kind=="jet" else ("Run" if pace>3 else "Walk"),1.0,.2)

func slide(t,dt):
 var step=Vector3(t.v.x,0,t.v.z)*dt
 if step.length()>.0005 and hero.ray(chest(t),chest(t)+step.normalized()*(.4+step.length())).is_empty():t.n.position+=step
 t.v*=exp(-dt*7)

func strike(t):
 t.mode="swing"
 t.t=.75
 var way=hero.position-t.n.position
 var rise=way.y
 way.y=0
 play(t,t.k.clip,1.3,.04)
 var reached=way.length()<t.k.reach+.75 and absf(rise)<1.7
 if t.kind in GUNS:
  reached=way.length()<(14.0 if t.kind=="shooter" else 20.0) and hero.ray(chest(t)+Vector3.UP*.35,hero.position+Vector3.UP*1.1).is_empty()
  events.streak(chest(t)+Vector3.UP*.35,hero.position+Vector3.UP*1.1 if reached else chest(t)+way.normalized()*9,"ffe08a")
 else:t.v=way.normalized()*3.2
 if not reached:return
 if hero.guard and hero.parry>0:
  events.city.game.landed(chest(t),"Parry")
  hurt(t,2,way.normalized()*-1,true)
  return
 hero.hit(t.k.hurt)

# Player attack. Returns true when it connected with someone.
func hit(kind):
 if kind!="blast" and events.city.game.smash.weapon:return events.city.game.smash.sweep(self)
 var move=hero.combat.move
 var heavy=move in hero.combat.HEAVY
 var front=-hero.visual.global_basis.z
 var best=null
 var score=INF
 for t in standing():
  var gap=chest(t)-hero.position-Vector3.UP
  var d=gap.length()
  if kind=="blast":
   var cone=.12 if hero.controls.cfg.assists.get("combat targeting",true) else .94
   if d>18 or (d>3 and gap.normalized().dot(-hero.pivot.global_basis.z)<cone) or not hero.ray(hero.position+Vector3.UP*1.35,chest(t)):continue
  elif d>2.5 or (d>1.1 and gap.normalized().dot(front)<.1):continue
  var s=d+(chest(t).distance_to(hero.lunge_to)*2 if hero.lunge_to!=Vector3.ZERO else 0.0)
  if s<score:
   score=s
   best=t
 if best==null:return false
 var at=chest(best)
 if kind=="blast":
  hero.fx.bolt(hero.visual.hand("R"),at,hero.origin==0)
  if move=="Pulse":hero.fx.bolt(hero.visual.hand("L"),at,hero.origin==0)
 events.city.game.landed(at,"Blast" if kind=="blast" and move!="Pulse" else move)
 hero.fx.impact(at,.9 if heavy else .45)
 var away=at-hero.position-Vector3.UP
 away.y=0
 away=away.normalized() if away.length()>.05 else front
 var power=(2 if heavy else 1)+int(heavy and hero.origin==1) # armor hits harder, powered chains further
 if hero.wall_kick>0:
  power+=1
  heavy=true
  hero.wall_kick=0
 if shielded(best,hero.position) and not move in ["Launcher","Counter","Pulse"]:
  clang(best)
  return true
 if best.kind=="shield" and best.mode!="fly":
  best.mode="stagger"
  best.t=1.7
  best.n.get_node("Shield").rotation.y=1.2
  best.n.say("My arm! That was my SHIELD arm!",2)
 if hero.origin==0 and move in ["Hook","Spin","Counter"] or heavy and events.city.game.gear.has("chain"):arc(best,at)
 if move=="Launcher":
  hurt(best,power,away*.12,true,9.0)
 elif move=="Spin":
  for t in standing():
   var gap=chest(t)-hero.position-Vector3.UP
   if gap.length()<2.8:hurt(t,power,Vector3(gap.x,0,gap.z).normalized(),true)
 # Armor's repulsor knocks people down. Anything knocks a jetpack out of the sky.
 else:hurt(best,power,away,heavy or best.kind in ["jet","wall"] or (kind=="blast" and hero.origin==1))
 return true

# Thrown car, slam or flying friend.
func area(at,radius,amount):
 var any=false
 for t in standing():
  var gap=t.n.position-at
  gap.y=0
  if gap.length()<radius and t.mode!="fly":
   hurt(t,amount,gap.normalized() if gap.length()>.05 else Vector3.RIGHT,true)
   any=true
 return any

func hurt(t,amount,away,launch,lift=4.6):
 if t.kind=="wall": # lost his footing
  t.kind="shooter"
  t.n.rotation=Vector3.ZERO
 if quiet:
  amount+=2 # nobody expects the first one
  spotted(t)
 if t==held:held=null
 if t.mode=="run":t.hp=mini(t.hp,amount) # caught
 t.hp-=amount
 t.v=away
 if launch or t.hp<=0 or t.mode=="fly":
  # Light hits keep someone in the air; heavy ones send them.
  t.v=away*(9.0 if launch else 1.6)+Vector3.UP*(lift if launch else 4.2)
  if t.mode!="fly":t.spin=randf_range(3.0,5.0)
  t.mode="fly"
  play(t,"Hit",1.0,.03)
  t.n.rotation.y=atan2(away.x,away.z)
  if standing().is_empty():events.city.game.moments.finisher(chest(t))
  return
 t.v=away*3.4
 if t.kind in ["bruiser","boss"] or (t.mode=="wind" and t.t<.32):return # too late to talk him out of it: block, dodge or launch
 t.mode="stagger"
 t.t=.42
 play(t,"Hit",1.25,.03)

func fly(t,dt):
 t.v.y-=20*dt
 var step=t.v*dt
 var side=Vector3(step.x,0,step.z)
 if side.length()>.001 and not hero.ray(chest(t),chest(t)+side.normalized()*(.45+side.length()),5).is_empty():
  hero.fx.impact(chest(t),.8)
  events.city.game.sfx.play("thud",1.1,-6)
  if Vector2(t.v.x,t.v.z).length()>6:
   t.hp-=2 if t.get("thrown",false) else 1
   var wall=hero.ray(chest(t),chest(t)+side.normalized()*2,5)
   if wall:events.city.game.smash.against(wall,Vector2(t.v.x,t.v.z).length())
   events.city.game.charge(5)
  t.v=Vector3(-t.v.x*.25,t.v.y,-t.v.z*.25)
  side=Vector3.ZERO
 t.n.position+=side+Vector3.UP*step.y
 t.n.rotation.x=lerpf(t.n.rotation.x,PI/2,1-exp(-dt*t.spin))
 # Bowling: a flying thug takes his friends with him.
 if Vector2(t.v.x,t.v.z).length()>4:
  events.city.game.smash.burst(t.n.position,.95,t.v)
  for o in standing():
   if o!=t and o.mode!="fly" and chest(o).distance_to(chest(t))<1.15:
    hero.fx.impact(chest(o),.7)
    hurt(o,3 if t.get("thrown",false) else 1,Vector3(t.v.x,0,t.v.z).normalized()*.65,true)
    if t.get("thrown",false):events.city.game.landed(chest(o),"Throw")
 if t.n.position.y<=.12 and t.v.y<0:
  t.n.position.y=.12
  t.v=Vector3.ZERO
  t["thrown"]=false
  t.n.rotation.x=PI/2
  events.city.game.sfx.play("thud",1.25,-8)
  if t.hp<=0:
   t.mode="out"
   if events.active!="training":events.city.game.loot.drop(t.n.position,8 if t.kind=="boss" else randi_range(3,5))
   play(t,"Idle",.2)
   if t.kind=="nemesis":events.nemesis_down()
   if standing().is_empty():events.gang_down()
   elif standing().size()==1 and bolt_for_it(standing()[0]):pass
   else:standing()[0].n.say(["We are SO not getting paid enough.","He's down! Uh. Your turn.","Okay, new plan!"][randi()%3],2.4)
  else:
   t.mode="rise"
   t.t=.8
   play(t,"Cower",1,.3)

# ---------- stealth ----------
func eyes(t):return t.n.position+Vector3.UP*1.62*t.n.scale.y

func facing(t):return -t.n.global_basis.z.normalized()

# People watch the street, not the sky: anything well above eye level goes unseen.
# Up close you're in the corner of his eye. Further off he has to be looking your way.
func sees(t,p,reach=15.0,mask=1):
 var gap=p-eyes(t)
 var flat=Vector3(gap.x,0,gap.z)
 if flat.length()>reach or gap.y>1.7+flat.length()*.12:return false
 if flat.length()>.9 and flat.normalized().dot(facing(t))<lerpf(.35,.64,smoothstep(3,9,flat.length())):return false
 return hero.ray(eyes(t),p,mask).is_empty()

func wake():
 quiet=false
 ghost=false
 lost=0
 turn=.8
 for t in standing():
  t.eye=1.0
  if t.mode!="held":t.mode="circle"

func spotted(who):
 if not quiet:return
 wake()
 # Only the one who saw you is ready. The rest need a second to catch on.
 for t in standing():
  if t==who or t.mode=="held":continue
  t.mode="stagger"
  t.v=Vector3.ZERO
  t.t=randf_range(.5,1.3)
  play(t,"Idle")
 if who:who.n.say(["HEY! Up there! No, THERE!","It's the hero! Everybody up!","Intruder! I've always wanted to say that!"][randi()%3],3)
 events.city.game.sfx.play("combo",.55)
 events.city.game.earpiece.say("seen",1)

# A sound pulls the nearest guard over to look. It never gives you away by itself.
func noise(at):
 if not quiet:return
 var best=null
 for t in standing():
  if t.mode in ["guard","look"] and chest(t).distance_to(at)<22 and (best==null or chest(t).distance_to(at)<chest(best).distance_to(at)):best=t
 if best==null:return
 investigate(best,at)
 best.n.say(["What was that?","Did you hear that?","If that's another raccoon...","Hello? Boss?"][randi()%4],2.4)

# Jordan calls the phone of the guard nearest the hero: he wanders off to answer it, back turned.
func ring():
 if not quiet:return
 var up=standing().filter(func(t):return t.mode in ["guard","look"])
 if up.is_empty():return
 up.sort_custom(func(a,b):return a.n.position.distance_to(hero.position)<b.n.position.distance_to(hero.position))
 var t=up[0]
 var away=t.n.position-hero.position
 away.y=0
 t.eye=0.0
 investigate(t,t.n.position+(away.normalized() if away.length()>.2 else Vector3.RIGHT)*8)
 events.city.game.sfx.play("alert",1.9,-2)
 t.n.say(["Hold on, I gotta take this.","Mom? I'm at WORK.","Who has this number?"][randi()%3],3)

func investigate(t,at):
 t.mode="look"
 t.goal=Vector3(at.x,0,at.z)
 t.t=7.0
 t.leg=t.leg # keeps his place on the route

func watch(dt):
 var flat=Vector2(hero.velocity.x,hero.velocity.z).length()
 var near=INF
 for t in standing():
  if t.mode=="held":continue
  t.t-=dt
  var d=hero.position.distance_to(t.n.position)
  near=minf(near,d)
  # Hearing: sprinting feet or a low fast flyby makes him turn round. Only seeing you gives you away.
  var loud=flat>11 and d<7 and absf(hero.position.y-t.n.position.y)<3
  # Crouched, a parked car or a crate really hides you.
  var seen=take.is_empty() and not hero.civilian and sees(t,hero.position+Vector3.UP*(.6 if hero.crouched else 1.1),12.0 if hero.crouched else 15.0,5 if hero.crouched else 1)
  if seen:
   t.eye+=dt*(2.2 if d<4 else (.95 if d<9 else .45))*(.35 if hero.crouched else (.55 if flat<4.7 else 1.0))*(1.4 if nervous else 1.0)*[.75,1.0,1.3][level]
  elif loud:t.eye=maxf(t.eye,minf(t.eye+dt*.7,.9))
  if seen or loud:
   if t.eye>.35:t.n.face(hero.position,dt)
   if t.eye>=1:
    spotted(t)
    return
   if t.eye>.6 and t.mode=="guard":investigate(t,hero.position)
  else:t.eye=maxf(0,t.eye-dt*.3)
  for o in thugs:
   if o.mode=="out" and o not in t.knows and sees(t,o.n.position+Vector3.UP*.3,11):
    t.knows.append(o)
    nervous=true
    investigate(t,o.n.position)
    t.n.say(["Dude? Are you napping?","Uh, guys? He's asleep. He was JUST awake.","Not again."][randi()%3],3)
  var beat=posts[thugs.find(t)]
  match t.mode:
   "guard":
    var to=beat[t.leg%beat.size()]
    if t.n.position.distance_to(to)<.4:
     if t.t<-2.4:
      t.leg+=1
      t.t=0
     play(t,"Idle",1,.25)
     if focus!=null and t.eye<=.35:t.n.face(focus,dt)
    else:
     if t.t<0:t.t=0
     if t.eye<=.35:t.n.face(to,dt*.7)
     walk(t,to,1.35*(1.35 if nervous else 1.0),dt)
   "look":
    if t.n.position.distance_to(t.goal)>1.6 and t.t>3:
     if t.eye<=.35:t.n.face(t.goal,dt)
     walk(t,t.goal,2.1,dt)
    else:
     if t.t>3:t.t=3.0
     play(t,"Idle",1,.25)
     if t.eye<=.35:t.n.rotation.y+=sin(t.t*2.4)*dt*1.5 # looks around
     if t.t<=0:t.mode="guard"
 # Low and slow near a crew: the body follows the situation, no extra button.
 hero.sneak=near<15 and not hero.flying and flat<11

# The one guard you could take right now: {"t","drop","safe"}, or {}.
func pick():
 if not quiet or not take.is_empty() or hero.civilian:return {}
 var best={}
 var score=INF
 for t in standing():
  if not t.mode in ["guard","look"] or (t.kind=="boss" and standing().size()>1):continue
  var gap=hero.position-t.n.position
  var flat=Vector2(gap.x,gap.z).length()
  var drop=gap.y>2.0 and gap.y<17 and flat<7.5
  if not drop and (absf(gap.y)>1.4 or flat>2.5 or facing(t).dot(Vector3(gap.x,0,gap.z).normalized())>.25):continue
  if drop:
   var top=(hero.position+chest(t))*.5
   top.y=hero.position.y+1.5
   if hero.ray(hero.position+Vector3.UP*1.3,top) or hero.ray(top,chest(t)+Vector3.UP*.4):continue
  if flat<score:
   score=flat
   var body=chest(t)
   best={"t":t,"drop":drop,"safe":not standing().any(func(o):return o!=t and sees(o,body))}
 return best

func use_prompt():
 if not hero.act.is_empty():return ""
 if held:return "Slam him down   /   Strike to throw"
 if not quiet:return "Grab him" if hero.combat.move=="" and hero.combat.window<=0 and grab_target()!=null else "" # not between punches, it flickers
 var p=pick()
 if p.is_empty():return ""
 return ("Drop takedown" if p.drop else "Silent takedown")+("   /   clear" if p.safe else "   /   someone's watching")

func use():
 if held:
  slam()
  return
 if not quiet:
  var t=grab_target()
  if t!=null:grab(t)
  return
 var p=pick()
 if p.is_empty():return
 take=p
 var t=p.t
 t.mode="held"
 t.n.visual.player.pause()
 var gap=hero.position-t.n.position
 gap.y=0
 var side=(gap.normalized() if gap.length()>.3 else -facing(t)) if p.drop else -facing(t)
 hero.act={"from":hero.position,"to":t.n.position+side*(.95 if p.drop else .62),"look":t.n.position,"t":0.0,"travel":clampf(hero.position.distance_to(t.n.position)/16.0,.26,.6) if p.drop else .2,"hold":.5 if p.drop else .62,"drop":p.drop}
 events.city.game.sfx.play("dash",.8,-8)

func tick_take(dt):
 var t=take.t
 var act=hero.act
 if act.is_empty(): # finished
  t.mode="out"
  t.n.position.y=.12
  t.n.rotation.x=PI/2
  var safe=take.safe
  take={}
  if quiet and not safe:
   for o in standing():
    if sees(o,chest(t)) or sees(o,hero.position+Vector3.UP):
     spotted(o)
     break
  if standing().is_empty():events.gang_down()
  return
 if act.t<act.travel:return
 if t.hp>0:
  t.hp=0
  events.city.game.charge(14)
  play(t,"Hit",.8,.05)
  # A soft static pop for the powered hero, a puff of sleep foam from the gauntlet for the armored one.
  hero.fx.bolt(hero.visual.hand("R"),chest(t),hero.origin==0)
  events.city.game.sfx.play("hit",.62,-9)
  hero.controls.vibrate()
 var down=smoothstep(.12,.95,(act.t-act.travel)/act.hold)
 t.n.rotation.x=PI/2*down
 t.n.position.y=.12*down

# ---------- shields, jets, grabs and runners ----------
func shielded(t,from):
 if t.kind!="shield" or not t.mode in ["circle","close","wind","swing"]:return false
 var gap=from-t.n.position
 gap.y=0
 return gap.length()<.05 or gap.normalized().dot(facing(t))>.2

func clang(t):
 hero.fx.impact(chest(t)+facing(t)*.5,.35)
 events.city.game.sfx.play("combo",.42,2)
 if t.get("told",0)<2:
  t["told"]=t.get("told",0)+1
  events.city.game.notify("Blocked!   Launch him, get behind him, or parry")

# Powered: heavy hits jump to the next guy over.
func arc(from,at):
 for t in standing():
  if t!=from and t.mode!="fly" and chest(t).distance_to(at)<5.5 and not shielded(t,at) and not hero.ray(at,chest(t)):
   hero.fx.bolt(at,chest(t),true)
   hurt(t,1,(chest(t)-at).normalized(),false)
   return

func cling(t):
 var up=t.perch.normal
 var to=(hero.position-t.perch.position).slide(up)
 to=to.normalized() if to.length()>.3 else Vector3.DOWN
 t.n.position=t.perch.position
 t.n.basis=Basis(to.cross(up),up,-to).scaled(Vector3.ONE*t.k.size)

func hover(t,dt):
 var want=clampf(hero.position.y+3.2,4.4,40.0)
 t.n.position.y=lerpf(t.n.position.y,want+sin(hero.clock*2.2+t.slot)*.35,1-exp(-dt*2.4))
 flames(t)

func flames(t):
 for k in [1,2]:
  var fire=t.n.get_node_or_null("Jet/Fire%d"%k)
  if fire:fire.scale.y=.8+.5*randf()

# The last man standing sometimes decides this is not worth it.
# Sirens: the shakiest one still standing puts his hands up.
func give_up():
 var t=null
 for o in standing():
  if o.kind in ["nemesis","boss"] or o==held or o.mode in ["fly","run"]:continue
  if t==null or o.hp<t.hp:t=o
 if t==null:return
 t.hp=0
 t.mode="out"
 t.n.position.y=0
 t.n.rotation.x=0
 play(t,"Surrender")
 t.n.say("Cops! Nope. Nope! I'm done, I'm sitting down.",3)
 if standing().is_empty():events.gang_down()

func bolt_for_it(t):
 if events.active in ["hideout","blackout","parade","turfwar","skyheist","bank"]:return false # nowhere to run to: this is home
 if t.kind in ["bruiser","shield","nemesis","boss"] or (t.kind!="jet" and randf()>.4):return false
 t.mode="run"
 run_time=0
 run_leg=0
 if t.kind=="jet":
  for i in RUN.size():
   if RUN[i].distance_to(t.n.position)<RUN[run_leg].distance_to(t.n.position):run_leg=i
 else:t.goal=t.n.position+(t.n.position-hero.position).normalized()*200
 t.n.say(["Nope! Nope nope nope!","I have a DENTIST appointment!","You'll never catch me! Please don't catch me!"][randi()%3],3)
 events.city.game.notify("He's running!   Chase him down" if t.kind!="jet" else "He's getting away!   Fly after him and hit him")
 return true

func flee(t,dt):
 run_time+=dt
 if t.kind=="jet":
  var to=RUN[run_leg%RUN.size()]
  var d=to-t.n.position
  if d.length()<4:run_leg+=1
  t.n.position+=d.normalized()*minf(21.0*dt,d.length())
  t.n.face(to,dt*1.4)
  play(t,"Fly",1.2,.2)
  flames(t)
 else:
  t.n.face(t.goal,dt)
  walk(t,t.goal,7.6,dt)
 var gone=t.n.position.distance_to(hero.position)
 if run_time>34 or (run_time>6 and gone>75):
  t.hp=0
  t.mode="out"
  t.n.hide()
  events.runner_escaped(t.kind)
  events.gang_down()

func can_grab(t):
 return t.kind not in ["bruiser","jet","boss"] and t.mode in ["circle","close","wind","swing","stagger"] and not shielded(t,hero.position)

func grab_target():
 if quiet or held or hero.civilian or hero.position.y>2.5:return null
 var best=null
 for t in standing():
  var d=t.n.position.distance_to(hero.position)
  if d<2.1 and can_grab(t) and (best==null or d<best.n.position.distance_to(hero.position)):best=t
 return best

func grab(t):
 held=t
 held_time=0
 hero.visual.gesture.start("lift",2.2)
 t.mode="held"
 play(t,"Cower",1.4,.1)
 events.city.game.sfx.play("dash",.7,-6)
 t.n.say(["Put me DOWN!","Whoa whoa whoa!","I'm afraid of heights!","My back! My BACK!"][randi()%4],2)

func tick_held(dt):
 var t=held
 held_time+=dt
 var front=-hero.visual.global_basis.z
 t.n.rotation=Vector3(PI/2,hero.visual.rotation.y+PI/2+sin(held_time*13)*.12,0)
 # Held by the middle, not the feet.
 t.n.position=t.n.position.lerp(hero.position+Vector3.UP*2.12+front*(.1-.45*hero.visual.gesture.windup())-t.n.basis.y.normalized()*.95,(1-exp(-dt*22))*hero.visual.gesture.hoist())
 if hero.toss:
  throw(t)
  return
 if held_time>4.5 or hero.hurt>.3: # wriggles free
  held=null
  t.n.rotation=Vector3(0,hero.visual.rotation.y,0)
  t.n.position=hero.position+front*1.4
  t.n.position.y=0
  t.mode="stagger"
  t.t=.7

# Aim help: a friend of his near the middle of the view is the target.
func throw(t):
 held=null
 var aim=-hero.pivot.global_basis.z
 var way=(aim+Vector3.UP*.12).normalized()
 var best=.72
 for o in standing():
  if o==t:continue
  var to=chest(o)-t.n.position
  var match_up=Vector3(to.x,0,to.z).normalized().dot(Vector3(aim.x,0,aim.z).normalized())
  if to.length()<17 and match_up>best:
   best=match_up
   way=to.normalized()+Vector3.UP*(to.length()*.022)
 t.hp-=1
 t["thrown"]=true
 t.v=way*21
 t.spin=9.0
 t.mode="fly"
 play(t,"Hit",.6,.05)
 events.city.game.sfx.play("swing",.6)
 events.city.game.charge(5)
 hero.shake=.6

# Driven straight down: everyone close loses their feet.
func slam():
 var t=held
 if t==null:return
 held=null
 var at=hero.position-hero.visual.global_basis.z*1.1
 t.n.position=Vector3(at.x,.6,at.z)
 hurt(t,3,-hero.visual.global_basis.z*.2,true,2.5)
 events.city.game.landed(at+Vector3.UP*.6,"Slam")
 area(at,3.0,1)
 hero.fx.impact(at,2.4)
 hero.landing=.3
 events.city.game.smash.crack(Vector3(at.x,.02,at.z),Vector3.UP)
 events.city.game.smash.burst(at,2.2,Vector3.ZERO)
