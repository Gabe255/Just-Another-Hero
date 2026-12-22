extends "res://job.gd"
## Somebody walked off a building site in the biggest machine on it. Break a knee, then hit the engine while it is down.
const TITLE="Stolen demolition walker"
const ALERT="RAMPAGE   /   Somebody stole THE EVICTOR. It's four stories tall and it's walking."
const SHORT="giant walker"
const DONE="EVICTED!"
const PAGE="THE BIGGER THEY ARE"
const ROAD=40.0
const THIGH=3.2
const SHIN=2.9
const SOLE=.7
const TALL=6.15
var at=Vector3(ROAD,0,29)
var yaw=PI
var height=TALL
var hull
var core
var claw
var boom
var ball
var chain
var legs=[] # {thigh, shin, foot, joint, plant, from, to, t, hp, side}
var turn=0 # which leg steps next
var mode="walk" # walk, stomp, swing, down
var wait=4.0
var clock2=0.0
var engine=10
var ring
var ring_at=Vector3.ZERO
var ring_size=0.0
var ball_at=Vector3.ZERO
var ball_v=Vector3.ZERO
var struck=false
var driver
var fumes=[]
var goal_z=-28.0

func begin():
 var hard=int(game.profile.data.get("difficulty",1))
 engine=[7,10,13][hard]
 hull=solid(Vector3(5.2,3.6,4.6),Vector3(0,2.7,-.2))
 part("MechHull",hull)
 core=part("MechCore",hull)
 core.position=Vector3(0,2.7,-3.05)
 claw=part("MechClaw",hull)
 claw.position=Vector3(-3.6,3.3,-.1)
 boom=part("MechBoom",hull)
 boom.position=Vector3(3.6,3.3,-.1)
 boom.rotation.x=-.6
 ball=part("MechBall")
 chain=game.block.box(self,Vector3.ZERO,Vector3(.12,1,.12),"22273a")
 for s in [1,-1]:
  var l={"side":s,"thigh":part("MechThigh"),"shin":solid(Vector3(1.4,3.4,1.5),Vector3(0,-1.6,0)),"foot":part("MechFoot"),"joint":part("MechJoint"),"t":1.0,"hp":[4,5,6][hard]}
  part("MechShin",l.shin)
  l["plant"]=at+side()*1.75*s
  l["from"]=l.plant
  l["to"]=l.plant
  legs.append(l)
 ring=MeshInstance3D.new()
 add_child(ring)
 ring.mesh=TorusMesh.new()
 ring.mesh.inner_radius=.93
 ring.mesh.outer_radius=1.0
 ring.material_override=game.smash.paint("ff3b46",true)
 ring.hide()
 pose(0)
 ball_at=tip()+Vector3.DOWN*3
 block_road(at)
 game.sfx.play("boom",.5)
 game.subtitle("The Foreman","YOU'RE ALL BEING EVICTED! EFFECTIVE IMMEDIATELY!",4.0,3)

func solid(size,p):
 var b=AnimatableBody3D.new()
 b.sync_to_physics=false
 add_child(b)
 var c=CollisionShape3D.new()
 c.shape=BoxShape3D.new()
 c.shape.size=size
 c.position=p
 b.add_child(c)
 return b

func ahead():return Vector3(sin(yaw),0,cos(yaw))
func side():return Vector3(cos(yaw),0,-sin(yaw))
func tip():return boom.global_transform*Vector3(0,0,5.2)
func knees():return legs.filter(func(l):return l.hp>0).map(func(l):return l.joint.position)
func weak():return [core.global_position] if mode=="down" else knees()
func foes():return weak() if done<=0 else []
func flat(p):return Vector2(p.x,p.z)

func work(dt):
 var gap=hero.position-at
 var near=flat(gap).length()
 var prey=near<30 and not hero.civilian
 clock2-=dt
 match mode:
  "walk":
   height=lerpf(height,TALL,1-exp(-dt*3))
   var want=atan2(gap.x,gap.z) if prey else (PI if goal_z<at.z else 0.0)
   yaw=rotate_toward(yaw,want,dt*.8)
   if not prey and absf(at.z-goal_z)<3:goal_z*=-1
   if not prey or near>8:at+=ahead()*dt*2.4
   at.x=clampf(at.x,ROAD-4,ROAD+4)
   at.z=clampf(at.z,-32,33)
   stride(dt)
   wait-=dt
   if wait<=0 and prey:
    if near>16 or gap.y>13:lob()
    elif gap.y<3.2 and randf()<.55:wind_stomp()
    else:wind_swing()
  "stomp":
   var l=legs[turn]
   l.plant=l.from+Vector3.UP*2.6*sin(minf(1,1-clock2/1.0)*PI*.5)
   ring.scale=Vector3.ONE*lerpf(1,9.5,1-maxf(0,clock2))
   if clock2<=0:
    l.plant=l.from
    slam(l.from,9.5,16)
    rest(2.6)
  "swing":swing()
  "down":
   height=lerpf(height,3.5,1-exp(-dt*5))
   core.scale=Vector3.ONE*(1.15+.12*sin(clock*9))
   if clock2<=0:
    core.scale=Vector3.ONE
    for l in legs:if l.hp<=0:l.hp=3
    mode="walk"
    wait=2.0
    game.sfx.play("boom",.6)
    say("I have a PERMIT!")
 pose(dt)
 if mode!="swing" or clock2>.75:dangle(dt)
 fly_shots(dt)
 if clock>240:events.finish("fail","The Evictor ran out of fuel by itself. Nine lampposts did not make it.")

func rest(t):
 mode="walk"
 wait=t
 ring.hide()

# One foot travels while the other holds the ground.
func stride(dt):
 var l=legs[turn]
 var home=at+side()*1.75*l.side
 if l.t>=1:
  if flat(home-l.plant).length()<1.1:
   turn=1-turn
   if flat(at+side()*1.75*legs[turn].side-legs[turn].plant).length()<1.1:return
   l=legs[turn]
   home=at+side()*1.75*l.side
  l.t=0
  l.from=l.plant
 l.to=home+ahead()*1.5
 l.t=minf(1,l.t+dt/.95)
 l.plant=l.from.lerp(l.to,smoothstep(0,1,l.t))+Vector3.UP*sin(l.t*PI)*1.5
 if l.t>=1:
  l.plant.y=0
  turn=1-turn
  slam(l.plant,2.6,10,.45)

func slam(p,r,hurt,loud=1.0):
 game.sfx.play("slam",.6,-5 if loud<1 else 1)
 var near=hero.position.distance_to(p)
 hero.shake=maxf(hero.shake,loud*clampf(1.4-near/32.0,0,1.2))
 game.smash.burst(p,minf(r,5),Vector3.UP*4)
 hero.fx.impact(p+Vector3.UP*.2,r*.5)
 for i in int(6*loud)+2:game.smash.chip(p+Vector3(randf_range(-1.4,1.4),.1,randf_range(-1.4,1.4)),Vector3(.22,.12,.2),"6d7080",game.smash.scatter()*6)
 if near<r and hero.position.y<1.6 and not hero.civilian:hero.hit(hurt)

func wind_stomp():
 mode="stomp"
 clock2=1.0
 turn=0 if legs[0].plant.distance_to(hero.position)<legs[1].plant.distance_to(hero.position) else 1
 var l=legs[turn]
 l.plant.y=0
 l.from=l.plant
 l.t=1.0
 ring.show()
 ring.position=l.from+Vector3.UP*.12
 game.sfx.play("alert",.6,-4)

func wind_swing():
 mode="swing"
 clock2=1.55
 struck=false
 game.sfx.play("swing",.4,2)

# Pull back for most of a second, then sweep the whole front at the height of the hero.
func swing():
 var k=clampf((.7-clock2)/.6,0,1)
 var level=clampf(hero.position.y+1.0,1.1,9.0) if k<=0 else ball_v.y
 if k<=0:ball_v.y=level # locked in once the ball lets go
 var a=yaw+lerpf(-1.9,1.9,smoothstep(0,1,k))
 var p=at+Vector3(sin(a),0,cos(a))*8.2+Vector3.UP*level
 var dt=get_physics_process_delta_time()
 ball_at=ball_at.lerp(p,1-exp(-dt*(5 if k<=0 else 30)))
 boom.rotation.y=lerp_angle(boom.rotation.y,a-yaw,.2)
 if k>0 and not struck and ball_at.distance_to(hero.position+Vector3.UP)<2.3:
  struck=true
  if hero.parry>0: # caught it: send it back into the machine
   var l=legs.filter(func(x):return x.hp>0)
   if not l.is_empty():crack(l[0],3)
   game.landed(ball_at,"Parry")
   clock2=0
  else:
   hero.hit(18)
   hero.velocity+=(hero.position-at).normalized()*14+Vector3.UP*6
 if clock2<=0:
  boom.rotation.y=0
  ball_v=Vector3.ZERO
  rest(2.4)

func lob():
 wait=2.6
 claw.rotation.x=-1.0
 var from=claw.global_transform*Vector3(0,0,4.4)
 throw(part("Barrel"),from,hero.position+Vector3.UP+hero.velocity*.5,22.0,10)
 game.sfx.play("swing",.5)

func dangle(dt):
 var hook=tip()
 ball_v+=Vector3.DOWN*22*dt
 ball_v*=exp(-dt*.9)
 ball_at+=ball_v*dt
 var rope=ball_at-hook
 if rope.length()>3.2:
  ball_at=hook+rope.normalized()*3.2
  ball_v-=rope.normalized()*maxf(0,ball_v.dot(rope.normalized()))
 ball_at.y=maxf(ball_at.y,1.0)

func pose(dt):
 var mid=(legs[0].plant+legs[1].plant)*.5
 var bob=.22*sin(PI*minf(legs[0].t,legs[1].t)) if mode=="walk" else 0.0
 hull.position=Vector3(lerpf(mid.x,at.x,.6),height+bob,lerpf(mid.z,at.z,.6))
 hull.rotation=Vector3(lerpf(hull.rotation.x,.34 if mode=="down" else 0.0,1-exp(-dt*4)),yaw,.05*(legs[0].plant.y-legs[1].plant.y))
 claw.rotation.x=lerpf(claw.rotation.x,.5+.12*sin(clock*1.3),1-exp(-dt*3))
 var x=side()
 for l in legs:
  var hip=hull.position+x*1.75*l.side
  var foot=l.plant+Vector3.UP*SOLE
  var d=foot-hip
  var far=clampf(d.length(),.6,THIGH+SHIN-.02)
  d=d.normalized()
  var bend=acos(clampf((THIGH*THIGH+far*far-SHIN*SHIN)/(2*THIGH*far),-1,1))
  var knee=hip+d.rotated(x,-bend)*THIGH
  limb(l.thigh,hip,knee,x)
  limb(l.shin,knee,hip+d*far,x)
  l.joint.position=knee
  l.joint.rotation.y=yaw
  l.joint.visible=l.hp>0
  l.foot.position=hip+d*far
  l.foot.rotation.y=yaw
 ball.position=ball_at
 var hook=tip()
 chain.position=(hook+ball_at)*.5
 var rope=(hook-ball_at)
 chain.basis=Basis(Quaternion(Vector3.UP,rope.normalized()))*Basis.from_scale(Vector3(1,maxf(.1,rope.length()),1))

func limb(n,a,b,x):
 var y=(a-b).normalized()
 n.transform=Transform3D(Basis(x,y,x.cross(y)),a)

func crack(l,amount):
 l.hp-=amount
 game.smash.burst(l.joint.position,1.5,Vector3.UP*3)
 for i in 5:game.smash.chip(l.joint.position,Vector3(.16,.05,.14),["ff8a2e","2a2f49"][i%2],game.smash.scatter()*6)
 if l.hp>0:return
 mode="down"
 clock2=8.0
 ring.hide()
 boom.rotation.y=0
 for k in legs:
  k.plant.y=0
  k.t=1.0
 game.sfx.play("boom",.8)
 hero.shake=1.2
 game.moments.moment(l.joint.position,12.0,"side")
 game.notify("It's down! Hit the engine on its back!")
 say("Knee! KNEE! That is an expensive KNEE!")

func say(line):game.subtitle("The Foreman",line,3.0,2)

func hurt(p,amount,move):
 game.landed(p,move)
 hero.fx.impact(p,1.0)
 if mode=="down":
  engine-=amount
  if fumes.size()<2 and engine<5:fumes.append(smoke(hull,Vector3(fumes.size()*2-1,4.6,-1.6),26,.2,1.8))
  if engine<=0:fall()
  return
 for l in legs:
  if l.hp>0 and l.joint.position.distance_to(p)<.1:
   crack(l,amount)
   return

func hit(kind):
 if done>0:return false
 var best=null
 for p in weak():
  var ok=aimed(p,42,.93) if kind=="blast" else p.distance_to(hero.position+Vector3.UP)<(9.0 if kind=="super" else 3.4)
  if ok and (best==null or p.distance_to(hero.position)<best.distance_to(hero.position)):best=p
 if best==null:return false
 if kind=="blast":hero.fx.bolt(hero.visual.hand("R"),best,hero.origin==0)
 hurt(best,{"blast":1,"super":5}.get(kind,2),"Blast" if kind=="blast" else "Slam")
 return true

# A thrown car counts for a lot.
func car_hit(p):
 if done>0 or p.distance_to(hull.position+Vector3.UP*(-1.5 if mode!="down" else 2.0))>6.5:return false
 var spots=weak()
 if spots.is_empty():return false
 spots.sort_custom(func(a,b):return a.distance_to(p)<b.distance_to(p))
 hurt(spots[0],4,"Slam")
 return true

func fall():
 done=5.5
 for s in shots:s.n.queue_free()
 shots.clear()
 ring.hide()
 core.hide()
 for l in legs:l.joint.hide()
 game.sfx.play("boom",.6,4)
 hero.shake=1.6
 game.moments.finisher(core.global_position)
 var tw=create_tween()
 var front=ahead()
 tw.tween_method(func(k):
  height=lerpf(3.5,1.0,k)
  hull.position.y=height
  hull.rotation.x=lerpf(.34,.62,k),0.0,1.0,.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
 tw.tween_callback(func():
  slam(at+front*3,1.0,0)
  driver=person(960,"The Foreman",at+front*7.5)
  driver.focus=hero.position
  driver.wear("HardHat:ffd23c VestSafety:ff8a3d")
  driver.say("Okay! Okay. I'm ALSO being evicted. I see that now.",3.5))

func tick(dt):
 super(dt)
 if driver:driver.tick(dt)

func win():return "The Evictor is scrap. The building site would like its key back."
func danger():return [at,17.0] if done<=0 else []
func marker():
 if weak().is_empty():return at+Vector3.UP*13
 return at+Vector3.UP*13.5 if hero.position.distance_to(at)>34 else weak()[0]
func objective():
 if hero.civilian:return "Suit up at the booth"
 if done>0:return "It's over"
 if mode=="down":return "HIT THE ENGINE   /   %d"%maxi(0,ceili(clock2))
 return "Smash the glowing knees   /   throw a car if you have one"
