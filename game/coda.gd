extends "res://job.gd"
## A call you have handled before doesn't just stop. Second time: somebody called their friends.
## Third time: somebody runs up to say thanks. Then the call closes the way it was going to.
const TITLE="One more thing"
const ALERT=""
const SHORT="backup on the way"
var DONE="AND THEIR FRIENDS!"
var PAGE="AND THEIR FRIENDS"
const STREET=["robbery","rescue","accident","lost_property","snatch","ambush","countdown","streetrace"]
const CREWED=["ambush","deal","turfwar","blackout","bank","skyheist","parade"]
const LATE=["There he is! That's the guy I texted you about!","You hit my COUSIN.","We were on lunch, but okay.","Sorry we're late. Get him!"]
const THANKS=["My mom says you have to take this. It's soup.","I ran four blocks. You are SO fast. Here.","I don't have a speech. I have a sandwich.","Okay hi, big fan, please take this, bye!"]
var line=""
var fan
var given=false
static var round_=0 # which line is next

# Which ending this call gets, or "" for the plain one.
static func pick(ev):
 var n=int(ev.city.data.done.get(ev.active,0))
 var h=ev.city.hero
 if n==0 or not ev.active in ev.KINDS or h.civilian or h.position.y>1.6 or ev.city.inside.place!="":return ""
 if n%3==1 and ev.active in STREET:return "backup"
 if n%3==2 and not ev.active in CREWED:return "thanks"
 return ""

func start(kind,said):
 line=said
 round_+=1
 hero.release()
 hero.cradle=false
 hero.carrying=false
 events.carried=null
 var way=-hero.pivot.global_basis.z
 way.y=0
 # Along the street, whichever way is open, so nobody walks out of a wall.
 for turn in 8:
  var to=way.normalized().rotated(Vector3.UP,turn*PI/4)
  if hero.ray(hero.position+Vector3.UP,hero.position+Vector3.UP+to*13).is_empty():
   way=to
   break
 var at=Vector3(hero.position.x,0,hero.position.z)+way.normalized()*9
 if kind=="backup":
  block_road(at)
  var crews=muscles_free()
  muscle(at,["brawler","kicker","shield" if int(events.city.data.done.get(events.active,0))>3 else "shooter"],[],[crews[round_%crews.size()]])
  muscles.thugs[0].n.say(LATE[round_%LATE.size()],3.5)
  game.earpiece.say("backup")
 else:
  PAGE="WORTH IT"
  DONE="CALL CLOSED!"
  fan=person(640+round_,"Bystander",at)
  game.earpiece.say("thanks")

func muscles_free():return events.GANG.free_crews(events.city.data.hideouts)

func work(dt):
 # Flying off is an answer too.
 if clock>70 or (muscles or fan) and hero.position.distance_to(muscles.center if muscles else fan.position)>60:
  events.finish("success",line)
  return
 if muscles:
  muscles.tick(dt)
  if muscles.standing().is_empty() and done<=0:done=1.8
  return
 fan.tick(dt)
 if given:return
 if fan.position.distance_to(hero.position)>1.9:
  if clock>.4 and fmod(clock,.5)<dt:fan.go([Vector3(hero.position.x,0,hero.position.z)],3.6)
  return
 given=true
 fan.path=[]
 fan.state="wait"
 fan.timer=1e9
 fan.focus=hero.position
 fan.say(THANKS[round_%THANKS.size()],3.4)
 hero.hp=mini(100,int(hero.hp)+40)
 events.city.data.money+=20
 game.sfx.play("success",1.2,-6)
 done=3.2

func win():return line+("" if muscles else "   +$20 and a snack")
func marker():
 if muscles:return muscles.center if muscles.standing().is_empty() else crew_marker()
 return fan.position+Vector3.UP*2.4
func objective():
 if muscles:return "They brought friends   /   %d left"%muscles.standing().size()
 return "Somebody wants a word"
