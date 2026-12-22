extends "res://job.gd"
## The street goes dark. Three breaker boxes, and a crew that likes it dark.
const TITLE="Loop St. blackout"
const ALERT="BLACKOUT   /   Westbrook just lost power. Three breakers to reset."
const SHORT="blackout"
const DONE="LIGHTS ON!"
const PAGE="AND THEN THERE WAS LIGHT"
const BOXES=[Vector3(-9.2,0,20),Vector3(9.3,0,-14),Vector3(-9.2,0,-24)]
var boxes=[]
var lit=0

func begin():
 var b=game.block
 for p in BOXES:
  var face=-signf(p.x)
  var n=b.box(self,p+Vector3(0,.8,0),Vector3(.6,1.6,1.0),"3f5a52",true)
  b.box(n,Vector3(face*.32,.1,0),Vector3(.04,1.1,.8),"587a6d")
  var lamp=b.box(n,Vector3(face*.35,.55,0),Vector3(.05,.18,.18),"ff4152")
  lamp.material_override=game.smash.paint("ff4152",true)
  boxes.append({"n":n,"lamp":lamp,"on":false,"at":p,"spark":randf()})
 dim(0.0)
 events.city.block.hazard_z=0.0

func dim(k):
 game.block.borough.power=k
 game.block.borough.night=-1.0 # repaint every window

func work(dt):
 for x in boxes:
  if x.on:continue
  x.spark-=dt
  if x.spark<0:
   x.spark=randf_range(.8,2.2)
   hero.fx.bolt(x.at+Vector3.UP*1.7,x.at+Vector3(randf_range(-.8,.8),randf_range(1.8,2.8),randf_range(-.8,.8)),true)
 if muscles:
  muscles.tick(dt)
  if events.stage==1 and lit==3 and done<=0:done=1.6
 elif lit==3:done=1.6
 if clock>200:events.finish("fail","The power company got there first. They were not friendly about it.")

func near():
 for i in boxes.size():
  if not boxes[i].on and hero.position.distance_to(boxes[i].at)<2.6:return i
 return -1

func fix(i):
 boxes[i].on=true
 lit+=1
 boxes[i].lamp.material_override=game.smash.paint("63ff9b",true)
 dim(lit/3.0)
 hero.fx.impact(boxes[i].at+Vector3.UP,1.6)
 game.sfx.play("charge",1.3)
 if hero.origin==0:game.charge(12)
 if lit==2 and muscles==null:
  muscle(Vector3(0,0,-20),["brawler","shield","kicker"] if int(events.city.data.done.get("blackout",0))==0 else ["bruiser","shield","jet","kicker"])
  game.notify("Somebody liked it better dark.")

func hit(kind):
 if kind=="blast" and hero.origin==0: # the powered hero can jump-start a box from across the street
  for i in boxes.size():
   if not boxes[i].on and aimed(boxes[i].at+Vector3.UP,26,.95):
    hero.fx.bolt(hero.visual.hand("R"),boxes[i].at+Vector3.UP,true)
    fix(i)
    return true
 return false

func use_prompt(h):
 var s=super(h)
 if s!="":return s
 return "Reset the breaker" if near()>=0 and not h.civilian else ""

func use(h):
 if near()>=0 and super.use_prompt(h)=="":fix(near())
 else:super(h)

func _exit_tree():
 if game:dim(1.0)

func win():return "Power's back. Somewhere, a freezer full of ice cream has been saved."
func marker():
 var best=null
 for x in boxes:
  if not x.on and (best==null or hero.position.distance_to(x.at)<hero.position.distance_to(best)):best=x.at
 return best+Vector3.UP*2.2 if best!=null else (crew_marker() if crew_marker()!=null else hero.position+Vector3.UP*3)
func objective():
 if hero.civilian:return "Suit up at the booth"
 if lit<3:return "Reset the breakers   /   %d of 3"%lit+("   (blast works too)" if hero.origin==0 else "")
 return "Stop the crew   /   %d left"%muscles.standing().size() if muscles else "Done"
