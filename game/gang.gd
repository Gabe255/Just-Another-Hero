extends Node3D
## Street brawl: thugs circle, take turns swinging, and get knocked into each other.
## One attacker commits at a time and every swing has a windup, so blocks and dodges are always readable.
const NPC=preload("res://npc.gd")
const KINDS={
 "brawler":{"hp":4,"size":1.0,"model":"RobberOlive","reach":1.5,"wind":.55,"hurt":8,"clip":"Punch"},
 "kicker":{"hp":4,"size":.97,"model":"RobberTrack","reach":1.7,"wind":.5,"hurt":8,"clip":"Kick"},
 # Too heavy to interrupt with light hits. Finishers, counters and thrown friends still floor him.
 "bruiser":{"hp":8,"size":1.17,"model":"RobberBomber","reach":1.7,"wind":.75,"hurt":14,"clip":"Punch"},
 "shooter":{"hp":3,"size":.98,"model":"RobberTrack","reach":9.0,"wind":.9,"hurt":9,"clip":"Shoot"}}
const TAUNTS=["Get him!","That's a costume. He's wearing a COSTUME.","You picked the wrong street!","Everybody at once! Wait, not me!"]
var events
var hero
var thugs=[]
var turn=.9
var center=Vector3.ZERO

func setup(e,at,roster):
 events=e
 hero=e.city.hero
 center=at
 for i in roster.size():
  var k=KINDS[roster[i]]
  var n=NPC.new()
  add_child(n)
  n.setup(700+i,"Thug",1,"res://assets/street_npcs/%s.glb"%k.model)
  n.scale=Vector3(k.size*(1.12 if roster[i]=="bruiser" else 1.0),k.size,k.size*(1.12 if roster[i]=="bruiser" else 1.0))
  n.said.connect(events.city.speak)
  n.position=at+Vector3(cos(i*TAU/roster.size()),0,sin(i*TAU/roster.size()))*2.2
  if roster[i]=="shooter":n.visual.attach("res://assets/street_npcs/Pistol.glb","GunHand")
  thugs.append({"n":n,"kind":roster[i],"k":k,"hp":k.hp,"mode":"circle","t":0.0,"v":Vector3.ZERO,"slot":i*TAU/roster.size(),"spin":0.0})
 thugs[0].n.say(TAUNTS[randi()%TAUNTS.size()],3)

func standing():return thugs.filter(func(t):return t.hp>0)

func chest(t):return t.n.position+Vector3.UP*1.0

func targets():return standing().map(chest)

func play(t,clip,rate=1.0,blend=.1):
 var p=t.n.visual.player
 if p.has_animation(clip) and (p.current_animation!=clip or clip in ["Hit","Punch","Kick","Shoot"]):
  if clip in ["Hit","Punch","Kick","Shoot"]:p.stop()
  p.play(clip,blend,rate)

# Soonest swing for the danger cue: [position, seconds left] or null.
func threat():
 var best=null
 for t in thugs:
  if t.mode=="wind" and (best==null or t.t<best[1]):best=[chest(t),t.t]
 return best

func tick(dt):
 turn-=dt
 var busy=thugs.any(func(t):return t.mode in ["wind","swing"])
 var hunting=hero.position.distance_to(center)<26 and not hero.civilian and hero.position.y<9
 for t in thugs:
  t.t-=dt
  t.slot+=dt*.35
  match t.mode:
   "circle":
    var gap=hero.position-t.n.position
    gap.y=0
    if not hunting:
     play(t,"Idle")
     t.n.face(center,dt)
     continue
    t.n.face(hero.position,dt)
    var near=gap.length()
    if turn<=0 and not busy and near<(11.0 if t.kind=="shooter" else 5.5):
     busy=true
     t.mode="close"
     t.t=1.3
     turn=randf_range(.35,.8)
     continue
    var ring=7.0 if t.kind=="shooter" else 3.6
    walk(t,hero.position+Vector3(cos(t.slot),0,sin(t.slot))*ring,2.2 if near<7 else 4.6,dt)
   "close": # step in, then commit
    var way=hero.position-t.n.position
    way.y=0
    t.n.face(hero.position,dt*2)
    if way.length()>t.k.reach and t.t>0:walk(t,hero.position,4.8,dt)
    else:
     t.mode="wind"
     t.t=t.k.wind
     play(t,"Aim" if t.kind=="shooter" else "Idle")
   "wind":
    t.n.face(hero.position,dt*(1.0 if t.t>.15 else 0.0))
    if t.kind!="shooter":t.n.visual.bend("Spine",-.22*(1-t.t/t.k.wind)) # visibly loads back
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
 # Nobody stands inside anybody else.
 for i in thugs.size():
  for j in i:
   var a=thugs[i]
   var b=thugs[j]
   if a.hp<=0 or b.hp<=0 or "fly" in [a.mode,b.mode]:continue
   var d=a.n.position-b.n.position
   d.y=0
   if d.length()<.9 and d.length()>.01:
    a.n.position+=d.normalized()*(.9-d.length())*.5
    b.n.position-=d.normalized()*(.9-d.length())*.5

func walk(t,goal,pace,dt):
 var d=goal-t.n.position
 d.y=0
 if d.length()<.35:
  play(t,"Idle",1,.2)
  return
 var step=d.normalized()*minf(pace*dt,d.length())
 if hero.ray(chest(t),chest(t)+d.normalized()*.7).is_empty():t.n.position+=step
 play(t,"Run" if pace>3 else "Walk",1.0 if pace>3 else 1.3,.2)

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
 if t.kind=="shooter":
  reached=way.length()<14 and hero.ray(chest(t)+Vector3.UP*.35,hero.position+Vector3.UP*1.1).is_empty()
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
 if move=="Launcher":
  hurt(best,2,away*.12,true,9.0)
 elif move=="Spin":
  for t in standing():
   var gap=chest(t)-hero.position-Vector3.UP
   if gap.length()<2.8:hurt(t,2,Vector3(gap.x,0,gap.z).normalized(),true)
 else:hurt(best,2 if heavy else 1,away,heavy)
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
 t.hp-=amount
 t.v=away
 if launch or t.hp<=0 or t.mode=="fly":
  # Light hits keep someone in the air; heavy ones send them.
  t.v=away*(9.0 if launch else 1.6)+Vector3.UP*(lift if launch else 4.2)
  if t.mode!="fly":t.spin=randf_range(3.0,5.0)
  t.mode="fly"
  play(t,"Hit",1.0,.03)
  t.n.rotation.y=atan2(away.x,away.z)
  return
 t.v=away*3.4
 if t.kind=="bruiser":return
 t.mode="stagger"
 t.t=.42
 play(t,"Hit",1.25,.03)

func fly(t,dt):
 t.v.y-=20*dt
 var step=t.v*dt
 var side=Vector3(step.x,0,step.z)
 if side.length()>.001 and not hero.ray(chest(t),chest(t)+side.normalized()*(.45+side.length())).is_empty():
  hero.fx.impact(chest(t),.8)
  events.city.game.sfx.play("thud",1.1,-6)
  t.v=Vector3(-t.v.x*.25,t.v.y,-t.v.z*.25)
  side=Vector3.ZERO
 t.n.position+=side+Vector3.UP*step.y
 t.n.rotation.x=lerpf(t.n.rotation.x,PI/2,1-exp(-dt*t.spin))
 # Bowling: a flying thug takes his friends with him.
 if Vector2(t.v.x,t.v.z).length()>4:
  for o in standing():
   if o!=t and o.mode!="fly" and chest(o).distance_to(chest(t))<1.15:
    hero.fx.impact(chest(o),.7)
    hurt(o,1,Vector3(t.v.x,0,t.v.z).normalized()*.65,true)
 if t.n.position.y<=.12 and t.v.y<0:
  t.n.position.y=.12
  t.v=Vector3.ZERO
  t.n.rotation.x=PI/2
  events.city.game.sfx.play("thud",1.25,-8)
  if t.hp<=0:
   t.mode="out"
   play(t,"Idle",.2)
   if standing().is_empty():events.gang_down()
   else:standing()[0].n.say(["We are SO not getting paid enough.","He's down! Uh. Your turn.","Okay, new plan!"][randi()%3],2.4)
  else:
   t.mode="rise"
   t.t=.8
   play(t,"Cower",1,.3)
