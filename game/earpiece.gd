extends Node
## The voice in the hero's ear. Jordan runs the chair for the powered hero; the armored hero built Patch,
## a suit assistant running on a recycled smart speaker. Lines are tied to what is happening, never random filler.
const LINES={
 "Jordan":{
  "drones":["Drones are robbing the courier! Get over there and smash them!","More of those drones, right on Loop Street. I have you on three traffic cams."],
  "robbery":["Sunrise is getting robbed! That's Mr. Okafor. Go, go!"],
  "ambush":["Gang on Loop Street, all of them on one delivery rider. Keep moving, don't let them circle you.","Another crew. Knock one into the others, trust me."],
  "rescue":["Window washer, hanging off Loop Street by one strap. Please hurry."],
  "accident":["Crash on the avenue. Check on the driver first, then the car."],
  "lost_property":["Okay, not a supervillain. A student lost a bag. It still counts!"],
  "Nocturnal":["That's Nocturnal. If the purple light winds up, block it right back."],
  "TheDirector":["He calls himself The Director. He disappears every time you tag him."],
  "Heavyweight":["Heavyweight only runs in straight lines. Get something solid behind you, then move."],
  "Crashout":["When he jumps, you jump. That shockwave only gets your feet."],
  "stunned":["He's down! Now, now, now!","That's your opening!"],
  "hurt":["You're hurt. Back off a second, okay?","I can hear you wheezing. Get some air."],
  "combo":["Okay, who taught you THAT?","I'm clipping that one."],
  "won":["You got him! I'm telling absolutely nobody, and it's killing me.","Nice. Dinner's on me. Dinner is cereal."],
  "sky":["You're over the tallest roof in Westbrook. I can't even look at the feed.","How's the view? Mine is a laundry basket."],
  "quiet":["Scanner's quiet. Enjoy it for, like, a minute.","I got the scanner and the traffic cams on one laptop. It's very warm.","If anyone asks, we were home watching a movie. Pick a movie."],
  "night":["It's late. I've got two energy drinks and nowhere to be."]},
 "Patch":{
  "drones":["Hostile drones at the courier's position. Also, your laundry is done.","Two drones, one courier. Shall I add 'punching' to your calendar?"],
  "robbery":["Robbery in progress at Sunrise Corner Store. They sell the good batteries. Please hurry."],
  "ambush":["Several hostiles on foot. They take turns, which is polite. Use it.","Another crew. I recommend throwing one at the rest."],
  "rescue":["A window washer is hanging from one strap. I estimate he would like assistance."],
  "accident":["Collision on the avenue. Priority one is the driver. The bumper can wait."],
  "lost_property":["A student has misplaced a bag. I once misplaced four minutes. It was awful."],
  "Nocturnal":["Subject: Nocturnal. A timed block sends that light straight back."],
  "TheDirector":["He relocates after every hit. I am choosing not to find it impressive."],
  "Heavyweight":["He weighs what a small van weighs, and turns like one. Sidestep near something solid."],
  "Crashout":["Ground shockwave detected. My advice is to not be on the ground."],
  "stunned":["Target is stunned. This would be the time.","He is seeing stars. Proceed."],
  "hurt":["Suit integrity is low. So is yours.","Several things are beeping. I am one of them."],
  "combo":["Impressive. I have saved it under 'home videos'.","Your form has improved eleven percent. Do not get smug."],
  "won":["Threat resolved. Playing victory music. Quietly. In here.","Well done. I would clap, but you know the situation."],
  "sky":["Altitude: high. Warranty: void.","I was a kitchen speaker once. Look at us now."],
  "quiet":["All channels are quiet. Would you like a recipe? Sorry. Old habit.","Jordan asked if I dream. I said only of firmware.","Battery at eighty percent. That is a B. We are passing."],
  "night":["Night filter engaged. The city looks better when it stops moving."]}}
const REST={"quiet":95.0,"sky":240.0,"combo":60.0,"hurt":45.0,"stunned":25.0,"night":900.0}
var game
var turn={} # next line per cue, so nothing repeats until the set runs out
var rest={}
var calm=0.0
var was_active=""
var was_mode="ready"

func who():
 return "Patch" if game.hero.origin==1 and not game.hero.civilian else "Jordan"

func say(cue,rank=2):
 if rest.get(cue,0.0)>0:return false
 var name=who()
 var set=LINES[name][cue]
 var key=name+cue
 var i=int(turn.get(key,0))
 turn[key]=i+1
 rest[cue]=REST.get(cue,4.0)
 calm=0.0
 game.subtitle(name,set[i%set.size()],4.6,rank)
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
  if cue!="":say(cue)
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
