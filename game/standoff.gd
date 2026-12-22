extends "res://job.gd"
## A cornered man and a frightened stranger. Talk him down, or get behind him without being seen.
const TITLE="Market standoff"
const ALERT="STANDOFF   /   Man holding someone outside Parkside Market. Keep it calm."
const SHORT="hostage standoff"
const DONE="EVERYBODY BREATHES!"
const PAGE="NOBODY GOT HURT"
const AT=Vector3(9.3,0,7.2)
# [what he says, [answer, effect], ...]  Effect lowers or raises how wound up he is.
const TALK=[
 ["Back OFF! I'll do it! I don't even know what I'll do, but I'll DO it!",["What's your name?",-26],["Let them go. Now.",18],["Nice hat.",-8]],
 ["...Derek. They fired me by TEXT. With a thumbs up.",["That's cold. I'm sorry, Derek.",-28],["So you grabbed a stranger?",14],["I got dumped by text once.",-22]],
 ["If I let go they're all gonna jump on me.",["Nobody touches you. I'll walk you out.",-34],["You should have thought of that.",22],["Give me your hand first.",-14]]]
var man
var friend
var heat=55.0 # 100 = he panics
var step=0
var gun
var wall=Vector3.RIGHT

func begin():
 events.city.block.hazard_z=AT.z
 man=person(931,"Derek",AT)
 friend=person(932,"Shopper",AT+Vector3(-.62,0,.1))
 gun=man.visual.attach("res://assets/street_npcs/Pistol.glb","GunHand")
 for n in [man,friend]:
  n.focus=AT+Vector3(-8,0,0)
  n.rotation.y=PI/2
 friend.say("Please. Please somebody.",4)

func work(dt):
 man.tick(dt)
 friend.tick(dt)
 # He slowly turns to keep the loudest thing in the street in front of him.
 man.focus=man.focus.lerp(Vector3(hero.position.x,0,hero.position.z) if sees() else AT+Vector3(-8,0,sin(clock*.4)*9),1-exp(-dt*(1.6 if sees() else .8)))
 friend.position=AT-(man.position-man.focus).normalized()*.62
 friend.rotation.y=man.rotation.y
 var gap=hero.position.distance_to(AT)
 if sees():
  if gap<4.2:heat+=dt*7 # too close
  if hero.velocity.length()>16 and gap<20:heat+=dt*10
 else:heat-=dt*1.2
 heat=clampf(heat,8,100)
 if heat>=100:
  events.finish("fail","He bolted. The shopper is shaken but not hurt. CityWatch has his face.")
 elif clock>200:events.finish("fail","Police talked him down. Took them all afternoon.")

func sees():
 var gap=hero.position-man.position
 gap.y*=.6
 if gap.length()>24 or hero.position.y>7:return false
 return (-man.global_basis.z).dot(gap.normalized())>.15 and hero.ray(man.position+Vector3.UP*1.6,hero.position+Vector3.UP*1.3).is_empty()

func behind():return not sees() and hero.position.distance_to(AT)<2.5

func hit(_kind):
 if hero.position.distance_to(AT)<22:
  heat+=26
  man.say("WHAT WAS THAT?! STAY BACK!",2.5)
  return true
 return false

func use_prompt(h):
 if done>0:return ""
 if behind():return "Take the gun from behind"
 return "Talk to him   /   calm %d%%"%int(100-heat) if h.position.distance_to(AT)<12 and h.position.y<4 else ""

func use(h):
 if behind():
  settle("Got it. It's okay. It's over.")
  return
 h.velocity=Vector3.ZERO
 var t=TALK[mini(step,TALK.size()-1)]
 var answers=[t[1][0],t[2][0],t[3][0]]
 game.skin="talk"
 game.dialog("DEREK",["Derek: "+t[0]],answers,func(i,_a):
  game.menu("")
  heat=clampf(heat+t[i+1][1],8,100)
  step+=1
  if t[i+1][1]>0:man.say("DON'T TALK TO ME LIKE THAT!",3)
  if step>=TALK.size():
   if heat<50:settle("Okay. Okay... I'm so tired, man.")
   else:
    heat=100)

func settle(line):
 if gun:gun.queue_free()
 gun=null
 man.state="sit"
 man.focus=AT+Vector3(-8,0,0)
 man.say(line,4)
 friend.state="react"
 friend.position=AT+Vector3(-2.2,0,-1.6)
 friend.say("Thank you. I need to sit down. For a year.",4)
 done=3.0

func win():return "Derek handed himself in. The shopper hugged a mailbox."
func danger():return [AT,7.0]
func marker():return AT+Vector3.UP*2.7
func objective():return "Calm him down, or slip behind him   /   "+["steady","tense","about to snap"][clampi(int(heat/34),0,2)]
