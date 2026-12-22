extends Node
## The voice in the hero's ear: Jordan, for both heroes. Lines are tied to what is happening, never random filler.
const LINES={
 "Jordan":{
  "drones":["Suit link's live! I see what you see. Right now that's drones robbing a courier. Go smash them!","More of those drones, right on Loop Street. I have you on three traffic cams."],
  "robbery":["Sunrise is getting robbed! That's Mr. Okafor. Go, go!"],
  "ambush":["Gang on Loop Street, all of them on one delivery rider. Keep moving, don't let them circle you.","Another crew. Knock one into the others, trust me."],
  "rescue":["Window washer, hanging off Loop Street by one strap. Please hurry."],
  "accident":["Crash on the avenue. Check on the driver first, then the car."],
  "lost_property":["Okay, not a supervillain. A student lost a bag. It still counts!"],
  "Nocturnal":["That's Nocturnal. If the purple light winds up, block it right back."],
  "TheDirector":["He calls himself The Director. He disappears every time you tag him."],
  "GoldStandard":["That's Gold Standard. He lunges, then he poses. Hit the pose."],
  "Heavyweight":["Heavyweight only runs in straight lines. Get something solid behind you, then move."],
  "Crashout":["When he jumps, you jump. That shockwave only gets your feet."],
  "stunned":["He's down! Now, now, now!","That's your opening!"],
  "hurt":["You're hurt. Back off a second, okay?","I can hear you wheezing. Get some air."],
  "combo":["Okay, who taught you THAT?","I'm clipping that one."],
  "won":["You got him! I'm telling absolutely nobody, and it's killing me.","Nice. Dinner's on me. Dinner is cereal."],
  "sky":["You're over the tallest roof in Westbrook. I can't even look at the feed.","How's the view? Mine is a laundry basket."],
  "quiet":["Scanner's quiet. Enjoy it for, like, a minute.","I got the scanner and the traffic cams on one laptop. It's very warm.","If anyone asks, we were home watching a movie. Pick a movie."],
  "night":["It's late. I've got two energy drinks and nowhere to be."],
  "deal":["Guys at the harbor are selling stolen drone parts. They have NO idea you're coming. Get up high and stay there.","Another gear deal at the containers. Nobody ever looks up. I've checked, on people."],
  "seen":["They saw you! Fight it out, or get out of sight and they'll give up.","Busted! Okay. Plan B is punching."],
  "chase":["Stolen van on the avenues, and it is MOVING. Land on it, get in front of it, whatever you do. Just stop it."],
  "fire":["Fire on Loop Street! There are people in the windows. Cool the flames first, then carry them down."],
  "copter":["The news helicopter is falling. Get under it! The stadium's empty, put it down there!"],
  "parade":["Somebody hit the parade. There's a two-storey dog floating down Loop Street and nobody's holding the rope."],
  "standoff":["He's got someone. Don't rush him. Talk, or get behind him where he can't see. No loud stuff."],
  "snatch":["Bag snatcher, on a skateboard. He's quick. Shoot the board, not the lunch."],
  "countdown":["Neon Rats put four slime bombs around the block. Same clock on all of them. Get them UP and let go."],
  "streetrace":["Redliners are racing on the avenues. Plant your feet and block one head-on. Please film it."],
  "skyheist":["They didn't rob the bank, they took the BANK. Vault's on a cable. Break the clamp and then, um. Catch it."],
  "bank":["Bank job! Three people on the steps, so go in quiet. And, um, that van has its engine on."],
  "turfwar":["Two gangs on one corner. Good news, they hate each other. Bad news, they both hate you."],
  "rampage":["That's a demolition walker. It's four stories. Okay. Okay! Knees. Everything with knees hates getting hit in the knees."],
  "blackout":["Whole street's dark. Three breaker boxes, all popped. Get the lights back before people get clever."],
  "hideout":["That's a crew's whole hideout. Tents, crates, a boss with a chair. Go quiet or go loud, I support you either way."],
  "training":["Clock's running. I'm keeping score, and I'm not rounding up."],
  "wanted":["Hey, so, people are calling in about YOU. Maybe stop hitting the benches?","That's a lot of broken hydrants for a guy with no crime happening."],
  "train":["The elevated lost its brakes. Get up on the track over the north avenue and stop it with your hands."],
  "called":["Somebody just called it in. Help's rolling.","I'm hearing it on the scanner. Units on the way."],
  "super":["Whoa. Your readings are off the chart. Let it OUT!","You're glowing. Is that normal? Use it!"],
  "ghost":["I was watching the whole time and even I missed it."]}}
const REST={"quiet":95.0,"sky":240.0,"combo":60.0,"hurt":45.0,"stunned":25.0,"night":900.0,"super":200.0}
var game
var turn={} # next line per cue, so nothing repeats until the set runs out
var rest={}
var calm=0.0
var was_active=""
var was_mode="ready"

func say(cue,rank=2):
 if rest.get(cue,0.0)>0 or game.link.dead():return false
 var set=LINES.Jordan[cue]
 var key=cue
 var i=int(turn.get(key,0))
 turn[key]=i+1
 rest[cue]=REST.get(cue,4.0)
 calm=0.0
 game.subtitle("Jordan",set[i%set.size()],4.6,rank)
 return true

func reset():
 rest.clear()
 calm=0.0
 was_active=""
 was_mode="ready"

func tick(dt):
 for k in rest:rest[k]-=dt
 var h=game.hero
 var ev=game.city.events
 var cue=ev.villain_name if ev.active=="villain" else ev.active
 if cue!=was_active:
  if cue=="story":pass # those pages bring their own lines
  elif cue!="":say(cue)
  elif was_active=="deal" and ev.last_result=="success" and ev.last_ghost:say("ghost")
  elif was_active in LINES.Jordan and ev.last_kind=="villain" and ev.last_result=="success":say("won")
  was_active=cue
 if ev.villain_mode!=was_mode:
  was_mode=ev.villain_mode
  if was_mode=="down" and ev.active=="villain":say("stunned",1)
 if h.hp<35 and h.hp>0:say("hurt",1)
 if game.combo>=8:say("combo",1)
 if h.position.y>58:say("sky",1)
 # Small talk only fills real silence.
 if ev.active!="" or not game.incident.info.closed or game.city.inside.place!="" or game.voice_time>0:calm=0.0
 else:calm+=dt
 if calm>38:
  var hour=game.city.hour()
  if not ((hour>=22 or hour<4) and say("night",0)):say("quiet",0)
