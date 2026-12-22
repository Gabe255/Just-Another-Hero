extends Node3D
## What the other heroes do all day: whoever is near you is out catching somebody, each in their own way.
const NPC=preload("res://npc.gd")
const CROOKS=["RobberTrack","RobberPunk","RobberRat","RobberRacer","RobberBomber"]
# reach: how close they need to be. hits: how many it takes.
const WAY={
 "Daybreak":{"reach":1.2,"hits":2,"line":"Sit down. Breathe. Nobody else gets hurt today."},
 "Echo":{"reach":4.5,"hits":3,"line":"Bass drop."},
 "Overkill":{"reach":1.4,"hits":1,"line":"SORRY! Was that too hard? That was too hard."},
 "Flashpoint":{"reach":1.2,"hits":2,"line":"You ran six blocks. I took one step."},
 "Frostbite":{"reach":3.5,"hits":1,"line":"Chill. He'll thaw by the time the cops park."},
 "Astra":{"reach":4.0,"hits":1,"line":"Up you go. And down. Gently. This time."},
 "Gold Standard":{"reach":1.4,"hits":1,"line":"One punch. Did somebody get that? Tell me somebody got that."},
 "Rubberband":{"reach":4.6,"hits":3,"line":"Reach for the sky! No? Okay. I'll reach for you."}}
const BEGS=["Not you! Anybody but you!","It's just a BAG, man!","Why are there so MANY of you?!","I picked the wrong city!"]
const FANS=["Did you SEE that?!","That's OUR hero!","I got it on video. I got my thumb on video.","Every. Single. Day. I love it here."]
var net
var who=""
var crook
var bag
var ice
var stage=""
var t=0.0
var hits=0
var way=Vector3.ZERO
var rest=5.0
var serial=0

func setup(network):net=network

func ground(p):
 var hit=net.city.hero.ray(p+Vector3.UP*1.5,p+Vector3.DOWN*12)
 return hit.position if hit else null

# A straight run of open street next to them, as long as there is, or nothing.
func lane_for(from):
 for far in [13.0,8.0]:
  for k in 16:
   var d=Vector3.FORWARD.rotated(Vector3.UP,k*PI/8+serial)
   var a=from+Vector3.UP*.8
   if not net.city.hero.ray(a,a+d*far,5).is_empty():continue
   var end=ground(from+d*far)
   if end!=null and absf(end.y-from.y)<.3:return d*far
 return null

func pick():
 var best=""
 var near=48.0
 for entry in net.ROSTER:
  var p=net.partners[entry.name]
  if p.state!="patrol" or not net.available(entry.name) or p.actor.tier>1:continue
  var d=p.actor.position.distance_to(net.city.hero.position)
  if d>5 and d<near:
   near=d
   best=entry.name
 return best

func begin(name_of):
 var p=net.partners[name_of]
 var from=ground(p.actor.position)
 if from==null:return false
 var d=lane_for(from)
 if d==null:return false
 serial+=1
 who=name_of
 var far=d.length()
 d=d.normalized()
 way=d
 ground_y=from.y
 stage="chase"
 t=0.0
 hits=0
 p.state="busy"
 p.route=[]
 crook=NPC.new()
 add_child(crook)
 crook.setup(720+serial%40,"Thief",-1,"res://assets/street_npcs/%s.glb"%CROOKS[serial%CROOKS.size()])
 crook.position=from+d*minf(4.5,far*.45)
 crook.go([from+d*(far-.5)],4.6)
 crook.said.connect(net.city.speak)
 bag=net.city.block.box(crook,Vector3(.3,.75,.05),Vector3(.3,.38,.2),"b18448")
 crook.say(BEGS[serial%BEGS.size()],2.4)
 if name_of=="Flashpoint": # no point running from him
  net.portal(p.actor.position)
  p.actor.position=from+d*(far-2.5)
  net.portal(p.actor.position)
 return true

func play(a,clip,blend=.08):
 var player=a.visual.player
 if player.has_animation(clip) and (player.current_animation!=clip or clip in ["Punch","Kick","Blast","Hit"]):
  if clip in ["Punch","Kick","Blast","Hit"]:player.stop()
  player.play(clip,blend)

func noise(kind,at):
 var d=at.distance_to(net.city.hero.position)
 if d<32:net.city.game.sfx.play(kind,1.0,-4-d*.5)

# One hero, one crook. Returns to the patrol by itself.
func tick(dt,enabled):
 rest-=dt
 if who=="":
  var ev=net.city.events
  var calm=ev.active=="" or ev.active=="hideout" and ev.gang and ev.gang.quiet # walking past a hideout isn't a fight yet
  if rest<=0 and enabled and net.guest=="" and calm and not net.city.game.chapter.cold:
   rest=1.0
   var next=pick()
   if next!="":begin(next)
  return
 if stage=="after": # the hero is back on patrol, the crook is still sitting there
  linger(dt)
  return
 var p=net.partners[who]
 if p.state!="busy" or not is_instance_valid(crook): # called away to something bigger
  clear()
  return
 var a=p.actor
 var style=WAY[who]
 var view=net.city.hero.camera.global_position.distance_to(a.global_position)
 a.set_tier(0 if view<30 else 1)
 crook.set_tier(a.tier)
 t+=dt
 a.visual.idle(dt)
 match stage:
  "chase":
   crook.tick(dt)
   var gap=crook.position-a.position
   if gap.length()<=style.reach or t>5:
    stage="fight"
    t=.3
    a.position.y=crook.position.y if who!="Astra" else a.position.y
    crook.state="wait"
    crook.timer=1e9
    crook.focus=a.position
   else:
    a.position+=gap.normalized()*minf(9.5*dt,gap.length()-style.reach*.9)
    a.face(crook.position,dt)
    play(a,("FlyForward" if a.visual.player.has_animation("FlyForward") else "Fly") if a.position.y-crook.position.y>.5 else "Run",.15)
  "fight":
   a.face(crook.position,dt)
   if crook.visual.player.current_animation=="Hit":crook.visual.idle(dt)
   else:crook.tick(dt)
   if t>=.38 and t-dt<.38:play(a,"Blast" if style.reach>2 and who!="Rubberband" else ("Kick" if hits%2 and who!="Rubberband" else "Punch"),.05)
   if who=="Rubberband":stretch(a,maxf(smoothstep(.4,.55,t),1-smoothstep(0,.18,t) if hits else 0.0))
   if t>=.55:
    t=0.0
    hits+=1
    land(a)
  "down":
   if who=="Rubberband" and t<.4:stretch(a,1-smoothstep(0,.18,t))
   if is_instance_valid(crook):fall(dt)
   if t>.7:play(a,"Cheer",.2)
   if t>3.0:
    net.patrol_route(net.ROSTER.filter(func(e):return e.name==who)[0],p)
    stage="after"
    t=0.0

# His arm is as long as it needs to be: straight at him, then the forearm makes up the distance.
func stretch(a,k):
 var v=a.visual
 if not v.ids.has("ForeArm.R"):return
 v.rig.set_bone_pose_scale(v.ids["ForeArm.R"],Vector3.ONE)
 v.rig.set_bone_pose_scale(v.ids["Hand.R"],Vector3.ONE)
 if k<=0:return
 var shoulder=v.joint("UpperArm.R")
 var to=crook.position+Vector3.UP*1.2-shoulder
 v.grip("UpperArm.R","ForeArm.R","Hand.R",shoulder+to.normalized()*2,Vector3.DOWN,smoothstep(0,.25,k))
 var fore=v.joint("ForeArm.R").distance_to(v.joint("Hand.R"))
 var far=1+maxf(to.length()-.25-shoulder.distance_to(v.joint("Hand.R")),0)/fore*k
 v.rig.set_bone_pose_scale(v.ids["ForeArm.R"],Vector3(1,far,1))
 v.rig.set_bone_pose_scale(v.ids["Hand.R"],Vector3(1+.7*k,(1+.7*k)/far,1+.7*k))

func land(a):
 var chest=crook.position+Vector3.UP*1.15
 var fx=net.city.hero.fx
 fx.impact(chest,.7)
 play(crook,"Hit",.03)
 if who in ["Echo","Frostbite","Astra"]:fx.bolt(a.position+Vector3.UP*1.3,chest,true)
 if hits<WAY[who].hits:
  noise("hit",chest)
  return
 noise("heavy",chest)
 way=(crook.position-a.position)*Vector3(1,0,1)
 way=way.normalized() if way.length()>.05 else Vector3.FORWARD
 a.say(WAY[who].line,3.4)
 if is_instance_valid(bag):bag.reparent(self) # he drops what he took
 if is_instance_valid(bag):bag.position=crook.position+Vector3(.5,.2,.3)
 if who=="Frostbite":
  ice=net.city.block.box(self,crook.position+Vector3.UP*1.0,Vector3(1.0,2.1,.9),"bfefff")
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(.72,.93,1,.5)
  m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  m.roughness=.1
  ice.material_override=m
  ice.rotation.y=crook.rotation.y+.2
 stage="down"
 t=0.0
 var fan=null
 for n in net.city.crowd:
  if n.tier==0 and n.state=="walk" and n.position.distance_to(crook.position)<14:
   n.state="react"
   n.focus=crook.position
   n.timer=3.0
   fan=n
 if fan:fan.say(FANS[serial%FANS.size()],2.6)

# Everybody goes down their own way: frozen solid, floated and set down, or straight off his feet.
func fall(dt):
 if who=="Frostbite":return
 if who=="Astra":
  crook.position.y=lerpf(crook.position.y,ground_y+2.4*sin(PI*clampf(t/1.7,0,1)),1-exp(-dt*8))
  crook.rotation.y+=dt*5*float(t<1.7)
  if t<1.7:
   crook.visual.idle(dt)
   return
 elif t<.75:
  var high=2.8 if who=="Overkill" else .7
  crook.position+=way*dt*(7.0 if who!="Echo" else 4.0)*float(net.city.hero.ray(crook.position+Vector3.UP,crook.position+Vector3.UP+way*.8,5).is_empty())
  crook.position.y=ground_y+high*sin(PI*t/.75)
  crook.rotation.x=lerpf(crook.rotation.x,PI*.5,1-exp(-dt*7))
  return
 crook.position.y=ground_y
 crook.rotation.x=lerpf(crook.rotation.x,0,1-exp(-dt*5))
 crook.state="sit"
 crook.timer=1e9
 crook.focus=net.partners[who].actor.position
 crook.tick(dt)
var ground_y=0.0

# He stays sat there with his bag until you're gone, then the street is tidy again.
func linger(dt):
 t+=dt
 if who!="Frostbite" and is_instance_valid(crook) and crook.tier<2:crook.tick(dt)
 if t>30 or is_instance_valid(crook) and crook.position.distance_to(net.city.hero.position)>60:
  clear()
  rest=randf_range(8,16)

func clear():
 for n in [crook,bag,ice]:
  if is_instance_valid(n):n.queue_free()
 crook=null
 bag=null
 ice=null
 if who!="" and net.partners[who].state=="busy":
  net.patrol_route(net.ROSTER.filter(func(e):return e.name==who)[0],net.partners[who])
 who=""
 stage=""
 rest=maxf(rest,8)
