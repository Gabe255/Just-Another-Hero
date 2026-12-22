extends "res://job.gd"
## Westbrook Savings: people on the steps, a crew at the doors, and a van with the engine running.
const CHASE=preload("res://chase.gd")
const TITLE="Westbrook Savings robbery"
const ALERT="BANK ROBBERY   /   Theater masks at Westbrook Savings. People outside."
const SHORT="bank robbery"
const DONE="EVERY LAST DOLLAR!"
const PAGE="MAKE A WITHDRAWAL"
const AT=Vector3(-54,0,30.2) # the middle of the front steps, against the wall
var stage=0 # 0 the steps, 1 they come out, 2 the chase
var chase
var people=[]
var doors=[]
var boss
var bags=[]
var beat=0.0
var bell=0.0

func begin():
 # The getaway van waits at the curb from the first minute.
 chase=CHASE.new()
 add_child(chase)
 chase.setup(events)
 chase.van.position=Vector3(-41.6,0,25)
 block_road(Vector3(-40,0,25))
 for s in [-1,1]:
  var d=part("BankDoor")
  d.position=AT+Vector3(.42,.45,-1.17*s)
  d.rotation.y=PI/2 if s<0 else PI/2
  if s<0:d.scale.x=-1
  doors.append(d)
 var c=AT+Vector3(5.5,0,0)
 muscle(c,["shield","shooter","kicker","brawler","brawler"],[[c+Vector3(0,0,-3),c+Vector3(0,0,2)],[c+Vector3(3,0,3.5),c+Vector3(5,0,-2)],[c+Vector3(-1,0,5.4),c+Vector3(3,0,5.6)],[c+Vector3(1,0,-5.5),c+Vector3(4,0,-5)],[c+Vector3(-2.2,0,2.6),c+Vector3(-2.2,0,-2.6)]],["The Understudies"])
 for i in 3:
  var n=person(980+i,["Teller","Mr. Abara","Customer"][i],AT+Vector3(2.45,0,-1.9+i*1.9))
  n.focus=c
  n.state="sit"
  n.traits="nervous"
  people.append(n)
 people[0].say("They have MASKS. Theater masks. It's so much worse.",4)

func foes():return chase.foes() if stage==2 else []
func work(dt):
 muscles.tick(dt)
 if stage<2:for n in people:n.tick(dt)
 bell-=dt
 if bell<=0 and not muscles.quiet and stage<2:
  bell=1.4
  game.sfx.play("alert",1.6,-10)
 match stage:
  0:
   if events.stage==1:
    stage=1
    beat=0
    for n in people:
     n.state="react"
     n.focus=AT+Vector3.UP
    people[1].say("There's one more INSIDE!",3)
  1:
   beat+=dt
   if boss==null and beat>1.3:burst()
   if boss:run_for_it(dt)
  2:
   chase.tick(dt)
   for i in bags.size():
    var b=bags[i]
    if chase.done>0:
     b.position=b.position.lerp(chase.van.position-chase.way*(3.6+i*.7)+chase.way.cross(Vector3.UP)*(i-1)*.9,1-exp(-dt*6))
     b.rotation.x=lerpf(b.rotation.x,1.2*(i-1),1-exp(-dt*6))
    else:b.global_transform=chase.van.global_transform*Transform3D(Basis(Vector3.UP,i*1.3),Vector3((i-1)*.5,2.32,-1.2-.5*(i%2)))
   if chase.done>0:
    done=3.2
    chase.crew[0].say("The show must... not go on.",3.2)

func burst():
 for i in 2:
  var d=doors[i]
  d.create_tween().tween_property(d,"rotation:y",d.rotation.y+(1.9 if i==0 else -1.9),.18)
 game.sfx.play("boom",1.1)
 hero.shake=.9
 hero.fx.impact(AT+Vector3(1,1.6,0),2.2)
 for i in 12:game.smash.chip(AT+Vector3(1.2,1.6,0),Vector3(.2,.05,.16),["b5832f","efe4cc"][i%2],Vector3(randf_range(3,8),randf_range(1,6),randf_range(-4,4)))
 boss=NPC.new()
 add_child(boss)
 boss.setup(985,"Understudy",1,"res://assets/street_npcs/RobberMask.glb")
 boss.said.connect(events.city.speak)
 boss.tint({"Denim_Fabric":"1f3b6c"})
 boss.position=AT+Vector3(1.4,.45,0)
 boss.state="flee"
 for i in 3:bags.append(part("MoneyBag"))
 boss.say("Exit, stage LEFT!",3)
 game.moments.moment(boss.position+Vector3.UP,10.0,"side")

func run_for_it(dt):
 var to=chase.van.position+Vector3(-1.7,0,.4)-boss.position
 to.y=0
 boss.position+=to.limit_length(8.5*dt)
 boss.position.y=move_toward(boss.position.y,0,dt*1.2)
 boss.face(boss.position+to,dt*3)
 boss.animate(dt,7.0)
 for i in 3:bags[i].position=boss.position+boss.global_basis*Vector3((i-1)*.34,1.0+.12*sin(clock*14+i),.42)
 if to.length()>.7:return
 boss.queue_free()
 boss=null
 stage=2
 for n in cones:game.block.districts.blockers.erase(n)
 game.sfx.play("heavy",.8,2)
 game.notify("He's in the van! Go go GO!")

func hit(kind):
 if stage==2:return chase.hit(kind)
 # Quick enough to catch him on the pavement? Then there is no chase.
 if stage==1 and boss and (aimed(boss.position+Vector3.UP,24,.9) if kind=="blast" else boss.position.distance_to(hero.position)<2.8):
  if kind=="blast":hero.fx.bolt(hero.visual.hand("R"),boss.position+Vector3.UP,hero.origin==0)
  game.landed(boss.position+Vector3.UP,"tackle")
  game.moments.finisher(boss.position+Vector3.UP)
  boss.state="sit"
  boss.say("I didn't even get to DO my getaway.",3)
  for i in 3:bags[i].position=boss.position+Vector3(-.8+i*.8,0,1.1)
  done=3.4
  return true
 return false
func car_hit(p):
 if stage==2 and chase.van.position.distance_to(p)<4.5:
  chase.damage(6,p)
  return true
 return false
func tick(dt):
 super(dt)
 if done>0:
  if stage==2:chase.tick(0.0) if chase.done<=0 else crew_tick(dt)
  elif boss:boss.tick(dt)
func crew_tick(dt):for n in chase.crew:n.tick(dt)
func win():return "Every dollar back in Westbrook Savings. The teller is keeping a mask."
func danger():return super() if stage<2 else chase.danger()
func marker():
 if stage==2:return chase.marker()
 if stage==1:return boss.position+Vector3.UP*2.6 if boss else AT+Vector3(1,3.6,0)
 return crew_marker() if hero.position.distance_to(AT)<26 and crew_marker()!=null else AT+Vector3(1,7.2,0)
func objective():
 if hero.civilian:return "Suit up at the booth"
 match stage:
  0:return "Clear the steps %s  /   %d left"%["quietly " if muscles.quiet else "",muscles.standing().size()]
  1:return "One more inside!"
 return chase.objective()
