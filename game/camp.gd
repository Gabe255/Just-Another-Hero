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
 {"crew":"The Suits","boss":"Mr. Quarterly","at":Vector3(-116,0,48),"color":"ffd23c","cloth":"23232c","roster":["boss","shield","shooter","bruiser","jet"],"line":"Let's circle back to me crushing you."},
 {"crew":"The Neon Rats","boss":"Cheddar","at":Vector3(-18,0,108),"color":"b8ff3c","cloth":"3a2f63","roster":["boss","kicker","shooter","wall","brawler"],"line":"We live in the walls. The walls are NICE."},
 {"crew":"The Understudies","boss":"Curtain Call","at":Vector3(24,0,-119),"color":"ffd23c","cloth":"4b1530","roster":["boss","brawler","shield","kicker","shooter"],"line":"FINALLY. A leading role."},
 {"crew":"The Redliners","boss":"Pit Stop","at":Vector3(-114,0,113),"color":"ff4a52","cloth":"23262f","roster":["boss","kicker","brawler","jet","kicker"],"line":"You have ten seconds. I timed it."},
 {"crew":"The Chrome Hounds","boss":"Big Muffler","at":Vector3(54,0,111),"color":"ff8a3d","cloth":"3a2a22","roster":["boss","bruiser","brawler","bruiser","shield"],"line":"Touch the bike and I cry. Then you cry."},
 {"crew":"The Frequent Flyers","boss":"Captain Delay","at":Vector3(-62,0,54),"color":"6fe6ff","cloth":"2b3f6b","roster":["boss","jet","jet","shooter","jet"],"line":"Welcome aboard. There are no exits."}]
var info

func begin():
 info=CAMPS[events.camp]
 var c=info.at
 var beats=[[c+Vector3(-1.4,0,-2),c+Vector3(1.6,0,-2)],[c+Vector3(-8,0,3),c+Vector3(-2,0,7)],[c+Vector3(8,0,-6),c+Vector3(8,0,1)],[c+Vector3(-7.8,0,-7.6),c+Vector3(2,0,-7.8)],[c+Vector3(2,0,7.4),c+Vector3(7.6,0,7.4)]]
 muscle(c,info.roster,beats,[info.crew])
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
