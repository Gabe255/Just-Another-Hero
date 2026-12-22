extends "res://job.gd"
## Somebody cuts the ropes on the big parade balloon. Bring it back down, then deal with whoever did it.
const TITLE="Attacked parade"
const ALERT="PARADE   /   The big balloon is loose over Loop Street!"
const SHORT="parade under attack"
const DONE="PARADE SAVED!"
const PAGE="GOOD DOG"
const HOOK=Vector3(0,0,10)
var dog
var rope
var stage=0
var carts=[]
var marchers=[]
var wind=Vector3.ZERO

func begin():
 events.city.block.hazard_z=HOOK.z
 dog=part("Balloon")
 dog.position=HOOK+Vector3(0,9,0)
 rope=game.block.box(self,Vector3.ZERO,Vector3(.07,1,.07),"fff4d0")
 var b=game.block
 for i in 2: # floats: a flatbed dressed in bunting
  var z=HOOK.z+8+i*8.0
  var base=b.box(self,Vector3(0,.55,z),Vector3(3.0,.7,5.0),["e4572e","2f7bff"][i],true)
  for k in 6:b.box(base,Vector3(-1.52,.1,-2.1+k*.84),Vector3(.05,.36,.4),["ffd23c","ffffff"][k%2])
  for k in 6:b.box(base,Vector3(1.52,.1,-2.1+k*.84),Vector3(.05,.36,.4),["ffd23c","ffffff"][k%2])
  b.box(base,Vector3(0,.8,1.2),Vector3(2.0,.9,1.2),"ffd23c")
  carts.append(base)
 for i in 5:
  var n=person(980+i,["Drum major","Trombone","Trumpet","Snare","Cymbals"][i],Vector3([-3.4,3.4,-3.8,3.8,-3.2][i],0,HOOK.z+5+i*2.6))
  n.focus=HOOK+Vector3.UP*9
  marchers.append(n)
 marchers[0].say("THE DOG! SOMEBODY GRAB THE DOG!",4)

func hook():return dog.position-Vector3.UP*3.4
func work(dt):
 for n in marchers:
  n.tick(dt)
 if stage==0:
  dog.position.y=minf(dog.position.y+dt*.55,34)
  wind=Vector3(sin(clock*.5)*.9,0,cos(clock*.37)*.7)
  dog.position+=wind*dt
  if clock>110:events.finish("fail","The dog was last seen over the harbor, living its best life.")
 elif stage==1:
  # It pulls up and sideways the whole way down.
  hero.velocity+=(Vector3.UP*7+wind*4)*dt
  wind=Vector3(sin(clock*.9)*1.6,0,cos(clock*.7)*1.2)
  dog.position=dog.position.lerp(hero.position+Vector3.UP*5.2,1-exp(-dt*5))
  if hero.position.y<1.4 and Vector2(hero.position.x-HOOK.x,hero.position.z-HOOK.z).length()<5:
   stage=2
   game.sfx.play("success")
   marchers[0].say("You got him! Wait, that's the guys who cut the rope!",4)
   var roster=["brawler","jet","kicker"]
   if int(events.city.data.done.get("parade",0))>0:roster+=["bruiser","jet"]
   muscle(HOOK+Vector3(0,0,-9),roster)
   for n in marchers:
    n.state="flee"
    n.go([Vector3(10.6*signf(n.position.x),0,n.position.z)])
    n.state="flee"
 else:
  dog.position=dog.position.lerp(HOOK+Vector3(0,5.6+.2*sin(clock),0),1-exp(-dt*2))
  muscles.tick(dt)
  if events.stage==1:
   done=2.4
   for n in marchers:
    n.state="react"
    n.timer=1e9
 dog.rotation=Vector3(sin(clock*.8)*.08,.4*sin(clock*.3),cos(clock*.6)*.1)
 var a=hook()+Vector3.UP*2.4
 var z=(hero.position+Vector3.UP*1.9) if stage==1 else (HOOK if stage>1 else hook()-Vector3.UP*2)
 rope.position=(a+z)*.5
 rope.basis=Basis(Quaternion(Vector3.UP,(a-z).normalized()))*Basis.from_scale(Vector3(1,a.distance_to(z),1))

func use_prompt(h):
 if stage==0:return "Grab the rope" if not h.civilian and h.position.distance_to(hook()-Vector3.UP*2)<4.2 else ""
 return super(h) if stage==2 else ""

func use(h):
 if stage==0:
  stage=1
  h.flying=true
  game.sfx.play("dash",.7)
  game.notify("Pull him down to the floats!")
 else:super(h)

func busy():return stage==1 or super()
func win():return "Parade's back on. The dog waved. Nobody can prove it didn't."
func marker():return hook() if stage==0 else (HOOK+Vector3.UP*3 if stage==1 or crew_marker()==null else crew_marker())
func objective():
 if hero.civilian:return "Suit up at the booth"
 return ["Catch the balloon's rope   /   %d m up"%int(dog.position.y),"Haul it back down to the floats","Stop the rope cutters   /   %d left"%(muscles.standing().size() if muscles else 0)][stage]
