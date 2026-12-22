extends "res://job.gd"
## A crew's home base. The tents are always on the map (life.gd puts them there); this runs the people in them.
const TITLE="Gang hideout"
const ALERT="HIDEOUT   /   You found a crew's home base."
const SHORT="gang hideout"
const DONE="HIDEOUT CLEARED!"
const PAGE="PACK IT UP"
# Each crew has its own look, boss and way of fighting.
const CAMPS=[
 {"crew":"The Dockyard Kings","boss":"Anchor","at":Vector3(112,0,33),"color":"ff8a3d","cloth":"2b3550","roster":["boss","shield","brawler","shield","kicker"],"line":"This whole dock is mine. The seagulls pay RENT."},
 {"crew":"The Salt Street Crew","boss":"Big Tide","at":Vector3(110,0,109),"color":"6fe6ff","cloth":"1f6f7a","roster":["boss","bruiser","kicker","brawler","kicker"],"line":"You're standing on my beach towel."},
 {"crew":"The Overdues","boss":"Late Fee","at":Vector3(-54,0,108),"color":"b8ff5a","cloth":"4a3b6b","roster":["boss","shooter","kicker","shooter","brawler"],"line":"I never returned a book in my LIFE."},
 {"crew":"The Night Gardeners","boss":"Thorn","at":Vector3(27,0,103),"color":"ff6fae","cloth":"2f5a3a","roster":["boss","kicker","kicker","jet","brawler"],"line":"Do you know how long it took to grow these hedges?"},
 {"crew":"The Suits","boss":"Mr. Quarterly","at":Vector3(-116,0,48),"color":"ffd23c","cloth":"23232c","roster":["boss","shield","shooter","bruiser","jet"],"line":"Let's circle back to me crushing you."}]
var info

func begin():
 info=CAMPS[events.camp]
 var c=info.at
 var beats=[[c+Vector3(-1.4,0,-2),c+Vector3(1.6,0,-2)],[c+Vector3(-8,0,3),c+Vector3(-2,0,7)],[c+Vector3(8,0,-6),c+Vector3(8,0,1)],[c+Vector3(-7.8,0,-7.6),c+Vector3(2,0,-7.8)],[c+Vector3(2,0,7.4),c+Vector3(7.6,0,7.4)]]
 muscle(c,info.roster,beats)
 for t in muscles.thugs:tint(t.n,info.cloth)
 muscles.thugs[0].n.id=info.boss
 muscles.thugs[0]["tag"]=info.boss
 game.notify("%s   /   %s's hideout"%[info.crew,info.boss])

# Crew colors: an armband anyone can spot from a rooftop.
func tint(n,_cloth):
 for side in [-1,1]:
  var band=game.block.box(n,Vector3(.29*side,1.3,0),Vector3(.13,.12,.17),info.color)
  band.material_override=game.smash.paint(info.color,true)

func work(dt):
 muscles.tick(dt)
 if not muscles.quiet and not has_meta("met"):
  set_meta("met",true)
  muscles.thugs[0].n.say(info.line,4)
 if events.stage==1:
  done=2.0
  return
 if hero.position.distance_to(info.at)>95: # you can always walk away; they will still be here
  events.clear()
  events.cool=maxf(events.cool,10)

func win():
 var d=events.city.data
 d.hideouts.append(info.crew)
 d.money+=150 if not muscles.ghost else 220
 game.life.camp_cleared(events.camp)
 return info.crew+" are finished here.   +$%d"%(220 if muscles.ghost else 150) if d.hideouts.size()<CAMPS.size() else "That was the last hideout. The whole city sleeps better tonight."

func danger():return [info.at,16.0] if not muscles.quiet else []
func marker():return info.at+Vector3.UP*8 if muscles.quiet or crew_marker()==null else crew_marker()
func objective():
 if hero.civilian:return "Suit up at the booth"
 var left=muscles.standing().size()
 return ("Clear the hideout quietly   /   %d left"%left) if muscles.quiet else ("They know you're here   /   %d left"%left)
