extends Node
## Jordan built a line into the suit: he sees through your lenses, reads your vitals and does favors when you call.
const FACE=preload("res://assets/ui/jordan.png") # three frames: calm, talking, worried
const CAMP=preload("res://camp.gd")
const REST={"scan":40.0,"noise":20.0,"boost":120.0,"sos":150.0}
var game
var scan=0.0
var rest={}
var waiting=0.0 # seconds the shield still holds while help is on the way

func reset():
 scan=0
 waiting=0
 game.hero.cover=false
 rest.clear()

# Issue 7: somebody took him, and the line in your suit goes quiet until you bring him home.
func dead():return game.campaign.finished()==6
func ready(id):return rest.get(id,0.0)<=0
func crew():
 var gang=game.city.events.gang
 return gang if gang and not gang.standing().is_empty() and game.hero.position.distance_to(gang.center)<130 else null

# Somebody is actively trying to put the hero down.
func danger():
 var ev=game.city.events
 return (ev.gang and not ev.gang.quiet and not ev.gang.standing().is_empty() and game.hero.position.distance_to(ev.gang.center)<45) or (ev.villain!=null and ev.villain.visible)

# He reads your vitals, so nobody has to ask him. On the way: a shield. On arrival: a hero who likes you, or real cops.
func sos():
 rest["sos"]=REST.sos
 waiting=12.0
 game.sfx.play("alert",.8,-2)
 if game.campaign.hall or game.city.inside.place!="":
  game.hero.hp=maxi(game.hero.hp,40)
  game.subtitle("Jordan","No cop's getting in there. Shocking your heart back up, shields too. MOVE!",5.0,4)
  return
 var pal=game.city.hero_network.friend()
 if pal!="":
  game.subtitle("Jordan","Nope. NOPE. You are not dying on my laptop. I called %s. Shields up, hold on!"%pal,5.0,4)
  get_tree().create_timer(2.2,false).timeout.connect(func():
   if waiting>0:game.city.hero_network.rescue(pal))
  return
 game.subtitle("Jordan","Nope. NOPE. You are not dying on my laptop. I'm calling the cops! Shields up, hold on!",5.0,4)
 game.city.events.help.backup()

func tick(dt):
 waiting=maxf(0,waiting-dt)
 var h=game.hero
 h.cover=waiting>0
 if h.hp>0 and h.hp<=25 and not h.civilian and ready("sos") and not dead() and danger():sos()
 scan=maxf(0,scan-dt)
 for id in rest:rest[id]-=dt

func call_him(line=""):
 game.menu("") # leaves the phone, so he talks over the street and not inside a menu
 if dead():
  game.dialog("SUIT LINK",["No signal."],["Hang up"],func(_i,_a):game.menu(""))
  return
 var ev=game.city.events
 var opts=[]
 if ready("scan"):opts.append("Scan the area")
 if crew() and crew().quiet and ready("noise"):opts.append("Make some noise")
 if ready("boost") and game.super_meter<100:opts.append("Boost the suit")
 if ready("sos") and danger():opts.append("Call for backup")
 if ev.active=="" and game.incident.info.closed and not game.story.busy():opts.append("Find me some trouble")
 if game.city.data.suspicion>=20 and game.city.data.covered!=game.city.data.day:opts.append("Cover for me")
 opts.append_array(["Just talk","Hang up"])
 game.dialog("JORDAN",[line if line!="" else vitals()],opts,func(_i,a):pick(a))

func vitals():
 var h=game.hero
 if crew() and crew().quiet:return "I'm in your lenses. I count %d of them. What do you need?"%crew().standing().size()
 if h.hp<40:return "Your vitals look BAD. I'm reading %d percent. What do you need?"%h.hp
 if game.super_meter>=100:return "Suit's fully charged. My laptop fan just gave up. What do you need?"
 if h.position.y>40:return "Heart rate's fine. Mine isn't, you're %d meters up. What do you need?"%h.position.y
 return "Link's good. Lenses, mic, heartbeat, all green. What do you need?"

func pick(a):
 var city=game.city
 match a:
  "Just talk":
   call_him(city.jordan_line())
   return
  "Cover for me":
   call_him(city.cover())
   return
 game.menu("")
 match a:
  "Call for backup":sos()
  "Scan the area":
   rest["scan"]=REST.scan
   scan=15.0
   game.sfx.play("alert",1.4,-4)
   game.subtitle("Jordan","Okay, painting every one of them on your lenses. You've got fifteen seconds." if crew() else "No bad guys nearby. Marking the fun stuff instead.",4.6,3)
  "Make some noise":
   rest["noise"]=REST.noise
   game.subtitle("Jordan","Calling one of their phones. Ringtone's embarrassing. You're welcome.",4.2,3)
   crew().ring()
  "Boost the suit":
   rest["boost"]=REST.boost
   game.charge(40.0)
   game.subtitle("Jordan","Dumping my whole battery into you. If I go quiet, I'm finding a charger.",4.6,3)
  "Find me some trouble":
   city.events.cool=0
   game.subtitle("Jordan","Listening to the scanner... okay, got one. Sending it over.",4.0,1)

# What the scan paints on the lenses, straight through walls: [where, name, is it a crook].
func marks():
 if scan<=0:return []
 if crew():return crew().standing().map(func(t):return [crew().chest(t),"",true])
 var at=game.hero.position
 var out=[]
 var near=func(list,name):
  if list.is_empty():return
  list.sort_custom(func(a,b):return at.distance_to(a)<at.distance_to(b))
  out.append([list[0]+Vector3.UP*2,"%s   %dm"%[name,at.distance_to(list[0])],false])
 near.call(range(CAMP.CAMPS.size()).filter(func(i):return not game.life.cleared(i)).map(func(i):return CAMP.CAMPS[i].at),"HIDEOUT")
 near.call(game.extras.pages.values().filter(is_instance_valid).map(func(n):return n.global_position),"COMIC PAGE")
 near.call(game.extras.RACES.map(func(r):return r.path[0]),"RACE")
 return out
