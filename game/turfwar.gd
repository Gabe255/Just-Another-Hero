extends "res://job.gd"
## Two crews, one corner, zero parking. Then both bosses show up.
const TITLE="Turf war"
const ALERT="TURF WAR   /   Two gangs are fighting over the corner by the harbor bridge."
const SHORT="turf war"
const DONE="CEASEFIRE!"
const PAGE="EVERYBODY LOSES"
const AT=Vector3(40,0,38)
const PAIRS=[["The Neon Rats","The Redliners"],["The Dockyard Kings","The Understudies"],["The Salt Street Crew","The Night Gardeners"]]
const BARKS=["This is OUR corner!","Since WHEN?","Since THURSDAY!","Wait. Who invited HIM?"]
var sides
var wave=0
var gap=0.0

func begin():
 sides=PAIRS[int(events.city.data.done.get("turfwar",0))%PAIRS.size()]
 block_road(AT)
 muscle(AT,["brawler","kicker","kicker","brawler","shooter","bruiser"],[],sides)
 # Squared up against each other, until somebody interesting walks in.
 for i in muscles.thugs.size():
  var t=muscles.thugs[i]
  t.n.position=AT+Vector3((-2.2 if i%2==0 else 2.2),0,(i/2-1)*2.4)
  t.n.say(BARKS[i],2.5) if i<4 else null

func work(dt):
 if events.stage==1 and wave==0:
  gap+=dt
  if gap<1.6:return
  wave=1
  for t in muscles.thugs:t.n.queue_free()
  muscle(AT,["boss","boss","shield","jet","kicker"],[],sides)
  muscles.thugs[0].n.say("You broke my GUYS!",3)
  muscles.thugs[1].n.say("You broke MY guys! Okay. Truce. Get him.",4)
  game.notify("Both bosses are here. They made up.")
  return
 muscles.tick(dt)
 if events.stage==1 and wave==1:done=2.2
 if clock>260:events.finish("fail","They split the corner down the middle and painted a line on it.")

func win():return "%s and %s both moved out. The corner is just a corner."%sides
func marker():return AT+Vector3.UP*4 if hero.position.distance_to(AT)>30 or crew_marker()==null else crew_marker()
func objective():
 if hero.civilian:return "Suit up at the booth"
 return ("Break it up   /   %d left"%muscles.standing().size()) if wave==0 else ("Both bosses   /   %d left"%muscles.standing().size())
