extends "res://job.gd"
## Getaway van. Shoot it, hammer it from the roof, send its own barrels back, or stand in front and stop it by hand.
const TITLE="Getaway van"
const ALERT="PURSUIT   /   Crew in a stolen van, tearing around the block."
const SHORT="getaway van"
const DONE="VAN STOPPED!"
const PAGE="HANDS ON THE HOOD"
const ROUTE=[Vector3(-40.5,0,40.5),Vector3(-40.5,0,-42.4),Vector3(40,0,-42.4),Vector3(40,0,40.5)]
const CRUISE=17.0
var van
var hp=10
var goal=1
var pace=CRUISE
var way=Vector3.FORWARD
var toss=3.0
var barrels=[] # [node, velocity, life, returned]
var held=false
var swerve=0.0
var fumes
var crew=[]
var pressure=1.0 # a cruiser on the bumper makes the driver sloppy

func begin():
 van=AnimatableBody3D.new()
 van.sync_to_physics=false
 add_child(van)
 part("Van",van)
 for b in [[Vector3(2.1,1.1,5.1),Vector3(0,.75,0)],[Vector3(1.95,1.05,3.55),Vector3(0,1.8,-.72)]]:
  var c=CollisionShape3D.new()
  c.shape=BoxShape3D.new()
  c.shape.size=b[0]
  c.position=b[1]
  van.add_child(c)
 game.block.districts.sirens.append(van)
 van.position=ROUTE[0]+Vector3(0,0,-24)
 van.rotation.y=PI
 hp=[8,10,13][int(game.profile.data.get("difficulty",1))]

func local():return van.to_local(hero.position)
func aboard():
 var p=local()
 return absf(p.x)<1.25 and p.z>-2.8 and p.z<2.8 and p.y>1.0 and p.y<3.4

func work(dt):
 steer(dt)
 if fumes==null and hp<=5:fumes=smoke(van,Vector3(0,1.3,2.0),18,.25)
 # Hands on the hood: the van pushes, the hero digs in.
 var p=local()
 if not held and pace>2 and hero.act.is_empty() and not hero.civilian and not hero.carrying and p.z>2.3 and p.z<4.4 and absf(p.x)<1.5 and p.y<1.6 and p.y>-.6:
  held=true
  hero.brace(van.to_global(Vector3(0,0,3.05)),-way)
  game.sfx.play("heavy",.6,3)
  game.notify("Hold %s and dig in!"%("BOOST" if game.touch_ui.visible else game.controls.hint("boost")))
  game.moments.moment(hero.position+Vector3.UP,8.0,"side")
 if held:
  hero.act.at=van.to_global(Vector3(0,0,3.05))
  hero.act.at.y=0
  hero.act.yaw=van.rotation.y
  pace-=dt*(10.0 if hero.straining() else 2.5)
  hero.shake=.45
  if fmod(clock,.06)<dt:for s in [-.3,.3]:game.smash.chip(hero.position+way.cross(Vector3.UP)*s,Vector3(.05,.05,.3),"ffd45c",way*randf_range(4,9)+Vector3.UP*randf_range(1,4)+game.smash.scatter()*2,true,.4)
  if pace<=0:
   stop()
   return
 throw_barrels(dt)
 if clock>100 or (clock>45 and van.position.distance_to(hero.position)>150):
  events.finish("fail","The van slipped onto the expressway. CityWatch has the plates.")

func steer(dt):
 var to=ROUTE[goal]-van.position
 to.y=0
 if to.length()<9:
  goal=(goal+1)%ROUTE.size()
  to=ROUTE[goal]-van.position
  to.y=0
 way=way.slerp(to.normalized(),1-exp(-dt*2.6)).normalized() if way.dot(to.normalized())>-.98 else to.normalized()
 if not held:pace=move_toward(pace,lerpf(9.0,CRUISE,clampf(way.dot(to.normalized()),0,1))*(.72 if hp<=4 else 1.0)*pressure,dt*9)
 # With somebody on the roof the driver throws it side to side.
 swerve=move_toward(swerve,1.0 if aboard() and not held else 0.0,dt*1.5)
 var side=way.cross(Vector3.UP)*sin(clock*2.6)*1.5*swerve
 van.position+=(way*pace+side*2.0)*dt
 van.position.y=0
 var look=(way*pace+side*1.4).normalized()
 van.rotation.y=lerp_angle(van.rotation.y,atan2(look.x,look.z),1-exp(-dt*7))
 van.rotation.z=lerpf(van.rotation.z,-side.dot(van.basis.x)*.04,1-exp(-dt*6))
 game.smash.burst(van.position+way*2.4,1.7,way*12)

func throw_barrels(dt):
 toss-=dt
 var gap=hero.position-van.position
 if toss<=0 and not held and not aboard() and gap.length()<42 and gap.length()>4 and gap.normalized().dot(way)<-.2 and not hero.civilian:
  toss=[4.2,2.8,1.9][int(game.profile.data.get("difficulty",1))]
  var n=part("Barrel")
  n.position=van.to_global(Vector3(0,1.1,-2.9))
  var flight=clampf(gap.length()/26.0,.5,1.2)
  var aim=hero.position+Vector3.UP+hero.velocity*flight*.7-n.position
  barrels.append([n,Vector3(aim.x/flight,aim.y/flight+7*flight,aim.z/flight),4.0,false])
  game.sfx.play("swing",.6)
 for b in barrels.duplicate():
  b[2]-=dt
  b[1].y-=14*dt
  b[0].position+=b[1]*dt
  b[0].rotation+=Vector3(5,2,3)*dt
  var at=b[0].position+b[0].basis.y*.5
  var gone=b[2]<=0 or b[0].position.y<-.2
  if not b[3] and at.distance_to(hero.position+Vector3.UP)<1.25:
   if hero.parry>0: # catch it and send it home
    b[3]=true
    b[2]=2.0
    var home=van.position+Vector3.UP-at
    b[1]=home.normalized()*34+way*pace+Vector3.UP*(home.length()*.2)
    game.landed(at,"Parry")
    continue
   hero.hit(9)
   gone=true
  elif b[3] and at.distance_to(van.position+Vector3.UP)<3:
   damage(3,at)
   gone=true
  if gone:
   for i in 6:game.smash.chip(at,Vector3(.22,.06,.3),"d5562f",game.smash.scatter()*5)
   game.sfx.play("clatter",.8,-4)
   b[0].queue_free()
   barrels.erase(b)

func damage(amount,at):
 if done>0:return
 hp-=amount
 game.landed(at,"Blast" if amount==1 else "Slam")
 hero.fx.impact(at,.9)
 van.get_child(0).scale.y=maxf(.86,van.get_child(0).scale.y-.015*amount)
 for i in 5:game.smash.chip(at,Vector3(.18,.04,.12),["4a4f7a","c9f1ff"][i%2],game.smash.scatter()*4+way*pace*.6)
 if hp<=0:stop()

func hit(kind):
 if done>0:return false
 var near=van.to_global(Vector3(clampf(local().x,-1,1),clampf(local().y,.6,2.2),clampf(local().z,-2.5,2.5)))
 if kind=="blast":
  if not aimed(van.position+Vector3.UP*1.2,34,.86):return false
  hero.fx.bolt(hero.visual.hand("R"),near,hero.origin==0)
  damage(1,near)
  return true
 if near.distance_to(hero.position+Vector3.UP*.5)>2.7:return false
 damage(2,near)
 return true

func stop():
 done=3.4
 pace=0
 if held:hero.release()
 held=false
 van.rotation.z=0
 for b in barrels:b[0].queue_free()
 barrels.clear()
 if fumes==null:fumes=smoke(van,Vector3(0,1.3,2.0),18,.25)
 game.sfx.play("boom",1.2)
 hero.shake=1.0
 game.moments.finisher(hero.position+Vector3.UP if hero.position.distance_to(van.position)<9 else van.position+Vector3.UP)
 for s in [-1,1]:
  var n=person(940+s,"Getaway driver" if s<0 else "Getaway guy",van.to_global(Vector3(s*2.0,0,.9)))
  n.look_at(n.global_position+Vector3(s,0,.2))
  n.focus=hero.position
  crew.append(n)
 crew[0].say(["Okay okay okay! We stopped! You stopped us!","You put your HANDS on a VAN, man.","I told him to take the bus."][randi()%3],3.2)

func tick(dt):
 super(dt)
 for n in crew:n.tick(dt)

func _exit_tree():game.block.districts.sirens.erase(van)

func win():return "Van stopped, nobody hurt. The school gets its instruments back."
func marker():return van.position+Vector3.UP*3.2
func danger():return [van.position,7.0] if done<=0 else []
func objective():
 if hero.civilian:return "Suit up at the booth"
 if done>0:return "Crew secured"
 if held:return "Hold on! Dig in!"
 return "Smash the engine from up here" if aboard() else "Stop the van   /   hit it, ride it or stand in its way"
