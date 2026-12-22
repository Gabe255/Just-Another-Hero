extends "res://job.gd"
## A bag, a skateboard and a head start. Short, fast and over in a minute.
const TITLE="Bag snatcher"
const ALERT="SNATCH   /   Somebody on a skateboard just grabbed a bag on Loop Street."
const SHORT="bag snatcher"
const DONE="GOT HIM!"
const PAGE="NICE BOARD"
const PATHS=[[Vector3(6.4,0,-14),Vector3(6.4,0,30),Vector3(-34,0,41),Vector3(-41,0,4),Vector3(-41,0,-38),Vector3(-6,0,-42),Vector3(34,0,-42),Vector3(40,0,6),Vector3(38,0,36)],
 [Vector3(-6.4,0,18),Vector3(-6.4,0,-30),Vector3(34,0,-42),Vector3(41,0,-4),Vector3(40,0,36),Vector3(4,0,41),Vector3(-36,0,41),Vector3(-41,0,0)]]
var thief
var board
var bag
var owner_
var path
var goal=1
var way=Vector3.BACK
var pace=11.5
var slip=0.0

func begin():
 path=PATHS[int(events.city.data.done.get("snatch",0))%PATHS.size()]
 thief=person(970,"Snatcher",path[0],self)
 thief.queue_free()
 thief=NPC.new()
 add_child(thief)
 thief.setup(970,"Snatcher",1,"res://assets/street_npcs/%s.glb"%["RobberRat","RobberPunk"][randi()%2])
 thief.said.connect(events.city.speak)
 thief.position=path[0]
 thief.state="react"
 thief.timer=1e9
 board=part("Board")
 bag=game.block.box(thief,Vector3(.42,.9,.05),Vector3(.18,.34,.42),"d8434a",true)
 owner_=person(971,"Ms. Lindqvist",path[0]+Vector3(signf(path[0].x)*3.6,0,-1.5))
 owner_.focus=path[1]
 owner_.say("MY BAG! That has my LUNCH in it!",4)
 thief.say("Finders keepers!",2.5)

func work(dt):
 owner_.tick(dt)
 thief.tick(dt)
 slip=maxf(0,slip-dt)
 var to=path[goal]-thief.position
 to.y=0
 if to.length()<3:
  goal=(goal+1)%path.size()
  to=path[goal]-thief.position
  to.y=0
 way=way.slerp(to.normalized(),1-exp(-dt*3)).normalized() if way.dot(to.normalized())>-.98 else to.normalized()
 var close=hero.position.distance_to(thief.position)<7
 var weave=way.cross(Vector3.UP)*sin(clock*3.1)*(3.6 if close else 1.2)
 var v=way*(4.0 if slip>0 else (pace+(2.0 if close else 0.0)))+weave
 thief.position+=v*dt
 thief.position.y=.14
 thief.focus=thief.position+v*4
 thief.rotation.y=atan2(-v.x,-v.z)
 thief.visual.rotation.y=PI*.5 # sideways on the board
 board.position=thief.position-Vector3.UP*.14
 board.rotation.y=atan2(v.x,v.z)
 game.smash.burst(thief.position+way,.9,way*6)
 if clock>95:events.finish("fail","He rolled into the subway. The lunch is gone.")

func near():return hero.position.distance_to(thief.position)<2.6
func foes():return [thief.position+Vector3.UP] if done<=0 else []
func hit(kind):
 if done>0:return false
 var p=thief.position+Vector3.UP
 if kind=="blast":
  if not aimed(p,30,.9):return false
  hero.fx.bolt(hero.visual.hand("R"),p,hero.origin==0)
  game.landed(p,"Blast")
  if slip<=0:
   slip=2.6
   thief.say("WHOA whoa whoa!",1.5)
   return true
 elif not near():return false
 catch()
 return true

func catch():
 done=3.2
 game.landed(thief.position+Vector3.UP,"tackle")
 hero.fx.impact(thief.position+Vector3.UP,1.0)
 thief.visual.rotation.y=0
 thief.position.y=0
 thief.state="sit"
 thief.timer=1e9
 thief.say(["It was HEAVY anyway.","Okay but was that not a cool chase?"][randi()%2],3)
 board.position+=way*2.4
 bag.reparent(self)
 var tw=create_tween()
 tw.tween_property(bag,"position",owner_.position+Vector3.UP*1.1,1.0).set_trans(Tween.TRANS_QUAD)
 game.moments.finisher(thief.position+Vector3.UP)

func use_prompt(h):return "Grab him" if done<=0 and near() and not h.civilian else ""
func use(_h):catch()
func tick(dt):
 super(dt)
 if done>0:thief.tick(dt)
func win():return "Bag returned. It was a very good sandwich, apparently."
func marker():return thief.position+Vector3.UP*2.6
func objective():return "Suit up at the booth" if hero.civilian else ("Catch the snatcher   /   blast him to slow him down" if done<=0 else "Got him")
