extends "res://job.gd"
## Three racers, public roads, no brakes. Wreck the engines, or plant your feet and block.
const TITLE="Illegal street race"
const ALERT="STREET RACE   /   The Redliners are racing on the avenues. Through red lights."
const SHORT="street race"
const DONE="CHECKERED FLAG!"
const PAGE="NOBODY WINS"
const ROUTE=[Vector3(-40,0,40.5),Vector3(-40,0,-42.4),Vector3(40,0,-42.4),Vector3(40,0,40.5)]
const PAINT=["d8323a","2f6bd8","2fae5d"]
var cars=[] # {n, body, hp, goal, way, pace, lane, spin}
var crew=[]
var bump=0.0

func begin():
 for i in 3:
  var n=AnimatableBody3D.new()
  n.sync_to_physics=false
  add_child(n)
  var body=part("Racer",n)
  body.material_override=game.block.borough.enamel(PAINT[i])
  var c=CollisionShape3D.new()
  c.shape=BoxShape3D.new()
  c.shape.size=Vector3(2.1,1.0,4.3)
  c.position=Vector3(0,.72,0)
  n.add_child(c)
  n.position=ROUTE[0]+Vector3([-1.7,1.7,-1.7][i],0,-14+i*7)
  n.rotation.y=PI
  game.block.districts.sirens.append(n)
  cars.append({"n":n,"body":body,"hp":[4,5,6][int(game.profile.data.get("difficulty",1))],"goal":1,"way":Vector3.FORWARD,"pace":12.0,"lane":[-1.7,1.7,0.0][i],"spin":0.0})

func racing():return cars.filter(func(c):return c.hp>0)
func foes():return racing().map(func(c):return c.n.position+Vector3.UP*.8)

func work(dt):
 bump-=dt
 for i in cars.size():
  var c=cars[i]
  if c.hp<=0: # spinning out
   c.pace=move_toward(c.pace,0,dt*16)
   c.spin=move_toward(c.spin,0,dt*3.4)
   c.n.rotation.y+=c.spin*dt*3
   c.n.position+=c.way*c.pace*dt
   continue
  var aim=ROUTE[c.goal]
  var to=aim-c.n.position
  to.y=0
  if to.length()<10:
   c.goal=(c.goal+1)%ROUTE.size()
   to=ROUTE[c.goal]-c.n.position
   to.y=0
  c.way=c.way.slerp(to.normalized(),1-exp(-dt*2.8)).normalized() if c.way.dot(to.normalized())>-.98 else to.normalized()
  var top=22.0+1.6*sin(clock*.6+i*2.1)
  c.pace=move_toward(c.pace,lerpf(11.0,top,clampf(c.way.dot(to.normalized()),0,1)),dt*10)
  var right=c.way.cross(Vector3.UP)
  c.n.position+=(c.way*c.pace+right*cos(clock*1.1+i*2)*1.2)*dt
  c.n.position.y=0
  c.n.rotation.y=lerp_angle(c.n.rotation.y,atan2(c.way.x,c.way.z),1-exp(-dt*9))
  c.body.rotation.z=lerpf(c.body.rotation.z,clampf(right.dot(to.normalized())*.18,-.1,.1),1-exp(-dt*5))
  game.smash.burst(c.n.position+c.way*2.2,1.5,c.way*13)
  var p=c.n.to_local(hero.position)
  if bump<=0 and not hero.civilian and p.z>1.4 and p.z<3.6 and absf(p.x)<1.5 and p.y<1.2 and p.y>-.6:
   bump=1.0
   if hero.guard or hero.parry>0: # feet planted: the car loses
    c.n.position-=c.way*.8
    wreck(c)
    game.landed(hero.position+Vector3.UP,"Parry")
    game.moments.moment(hero.position+Vector3.UP,9.0,"side")
   else:
    hero.hit(14)
    hero.velocity=c.way*9+Vector3.UP*8
 if racing().is_empty():
  done=3.0
  return
 if clock>130:events.finish("fail","They finished the race. Blue won. The parking meters lost.")

func wreck(c):
 c.hp=0
 c.spin=randf_range(1.6,2.6)*(1 if randf()<.5 else -1)
 game.block.districts.sirens.erase(c.n)
 smoke(c.n,Vector3(0,.9,1.5),16,.3)
 game.sfx.play("boom",1.3)
 hero.shake=maxf(hero.shake,.7)
 get_tree().create_timer(1.3,false).timeout.connect(func():
  if not is_instance_valid(c.n) or not is_inside_tree():return
  var n=person(965+cars.find(c),"Racer",c.n.to_global(Vector3(1.9,0,0)))
  n.focus=hero.position
  n.say(["That car was a RENTAL.","I was in the LEAD!","My mom is going to be so quiet about this."][cars.find(c)],3)
  crew.append(n))

func damage(c,amount,at):
 c.hp-=amount
 game.landed(at,"Blast" if amount==1 else "Slam")
 hero.fx.impact(at,.9)
 for i in 5:game.smash.chip(at,Vector3(.18,.04,.12),PAINT[cars.find(c)],game.smash.scatter()*4+c.way*c.pace*.6)
 c.pace*=.7
 if c.hp<=0:wreck(c)

func hit(kind):
 if done>0:return false
 var best=null
 for c in racing():
  var p=c.n.position+Vector3.UP*.8
  if (aimed(p,38,.88) if kind=="blast" else p.distance_to(hero.position+Vector3.UP*.5)<(9.0 if kind=="super" else 3.4)) and (best==null or p.distance_to(hero.position)<best.n.position.distance_to(hero.position)):best=c
 if best==null:return false
 var at=best.n.position+Vector3.UP*.8
 if kind=="blast":hero.fx.bolt(hero.visual.hand("R"),at,hero.origin==0)
 damage(best,{"blast":1,"super":6}.get(kind,2),at)
 return true

func car_hit(p):
 for c in racing():
  if c.n.position.distance_to(p)<4:
   damage(c,6,p)
   return true
 return false

func tick(dt):
 super(dt)
 for n in crew:n.tick(dt)

func _exit_tree():
 super()
 for c in cars:game.block.districts.sirens.erase(c.n)

func win():return "Three wrecks, no trophies. The parking meters send their thanks."
func marker():
 var best=null
 for c in racing():if best==null or c.n.position.distance_to(hero.position)<best.distance_to(hero.position):best=c.n.position
 return best+Vector3.UP*3 if best!=null else cars[0].n.position+Vector3.UP*3
func objective():
 if hero.civilian:return "Suit up at the booth"
 return "Stop the racers   /   %d left   /   GUARD in front of one"%racing().size() if done<=0 else "Race over"
