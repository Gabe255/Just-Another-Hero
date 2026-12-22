extends Node
## The voice in the hero's ear: Jordan, for both heroes. Lines are tied to what is happening, never random filler.
const LINES={
 "Jordan":{
  "drones":["Suit link's live! I see what you see. Right now that's drones robbing a courier. Go smash them!","More of those drones, right on Loop Street. I have you on three traffic cams."],
  "robbery":["Sunrise is getting robbed! That's Mr. Okafor. Go, go!","Somebody's robbing Sunrise again. Mr. Okafor just restocked, too.","Sunrise Corner Store. One guy, one bag, terrible mask. He's all yours."],
  "ambush":["Gang on Loop Street, all of them on one delivery rider. Keep moving, don't let them circle you.","Another crew. Knock one into the others, trust me."],
  "rescue":["Window washer, hanging off Loop Street by one strap. Please hurry.","There's a guy dangling off the pharmacy, and the strap is making a noise. I don't like the noise.","Window washer, again. We need to talk to his boss about straps."],
  "accident":["Crash on the avenue. Check on the driver first, then the car.","Two cars, one avenue, bad math. Somebody's stuck in there.","Crash up on the avenue. Check the driver, then get that car off them."],
  "lost_property":["Okay, not a supervillain. A student lost a bag. It still counts!","Student, no bag, big test tomorrow. This is the most important call of the night.","Okay so it's a backpack. But they're REALLY sad about the backpack."],
  "Nocturnal":["That's Nocturnal. If the purple light winds up, block it right back.","Nocturnal's back. Purple light means guard. I made a chart. You didn't look at the chart.","It's Nocturnal. Wait for the purple, block it, then hit him while he's surprised."],
  "TheDirector":["He calls himself The Director. He disappears every time you tag him.","The Director again. Hit him, he vanishes, you find him. It's like tag, but he's rude.","He's setting up another scene. Don't watch it. Ruin it."],
  "GoldStandard":["That's Gold Standard. He lunges, then he poses. Hit the pose.","Gold Standard. He can't help posing. That's your whole window.","Shiny guy's back. Let him lunge, let him flex, then ruin his day."],
  "Heavyweight":["Heavyweight only runs in straight lines. Get something solid behind you, then move.","Heavyweight. Stand in front of a wall. Move. That's the plan. It's a great plan.","He can't turn! He's never been able to turn! Use a wall!"],
  "Crashout":["When he jumps, you jump. That shockwave only gets your feet.","Crashout's here and he skipped lunch. Jump when he jumps.","Watch his feet. When they leave the ground, yours should too."],
  "stunned":["He's down! Now, now, now!","That's your opening!"],
  "hurt":["You're hurt. Back off a second, okay?","I can hear you wheezing. Get some air."],
  "combo":["Okay, who taught you THAT?","I'm clipping that one."],
  "won":["You got him! I'm telling absolutely nobody, and it's killing me.","Nice. Dinner's on me. Dinner is cereal."],
  "sky":["You're over the tallest roof in Westbrook. I can't even look at the feed.","How's the view? Mine is a laundry basket."],
  "quiet":["Scanner's quiet. Enjoy it for, like, a minute.","I got the scanner and the traffic cams on one laptop. It's very warm.","If anyone asks, we were home watching a movie. Pick a movie."],
  "night":["It's late. I've got two energy drinks and nowhere to be.","Everybody normal is asleep. So it's us and the pigeons.","I should be studying. I'm going to say this counts."],
  "deal":["Guys at the harbor are selling stolen drone parts. They have NO idea you're coming. Get up high and stay there.","Another gear deal at the containers. Nobody ever looks up. I've checked, on people."],
  "seen":["They saw you! Fight it out, or get out of sight and they'll give up.","Busted! Okay. Plan B is punching."],
  "chase":["Stolen van on the avenues, and it is MOVING. Land on it, get in front of it, whatever you do. Just stop it.","Somebody took a van and forgot to stop at the lights. All of the lights.","Runaway van! Land on it, block it, I don't care, just stop it."],
  "fire":["Fire on Loop Street! There are people in the windows. Cool the flames first, then carry them down.","Smoke on Loop Street. Cool it down before you go in. You're brave, you're not fireproof.","Fire, people waving from the windows. Flames first. Then people. Fast."],
  "copter":["The news helicopter is falling. Get under it! The stadium's empty, put it down there!","The news helicopter's going down again. They're filming it. Go catch the news.","Helicopter coming down over the city! Same as before: get under, push up, stadium!"],
  "parade":["Somebody hit the parade. There's a two-storey dog floating down Loop Street and nobody's holding the rope.","Balloon's loose. It's a dog, it's two stories, and it looks very happy about it.","Somebody cut the ropes on the parade. Again. Who hates a parade?"],
  "standoff":["He's got someone. Don't rush him. Talk, or get behind him where he can't see. No loud stuff.","One guy, one hostage, everyone's scared, him most of all. Go slow.","He's shouting for a car and a sandwich. Talk to him, or get behind him."],
  "snatch":["Bag snatcher, on a skateboard. He's quick. Shoot the board, not the lunch.","Bag snatcher on wheels. I've got him on three cameras and he's waving at all of them.","That's somebody's rent in that bag. Board first, then bag."],
  "countdown":["Neon Rats put four slime bombs around the block. Same clock on all of them. Get them UP and let go.","Slime bombs. Four of them. The Rats left a note and it's just a drawing of a rat.","Same trick, new corners. Throw them UP. Up is free."],
  "streetrace":["Redliners are racing on the avenues. Plant your feet and block one head-on. Please film it.","Redliners on the avenue. One of them painted flames on it. Flames don't make it faster.","They're racing again. Plant your feet and take them one at a time."],
  "skyheist":["They didn't rob the bank, they took the BANK. Vault's on a cable. Break the clamp and then, um. Catch it.","There's a vault flying over the city. I looked twice. It's a vault.","The Suits hooked another one. Break the clamp, then PLEASE be under it."],
  "bank":["Bank job! Three people on the steps, so go in quiet. And, um, that van has its engine on.","Somebody's at the bank and the van's running. Hostages first. Then the van.","Bank job, take two. They learned nothing. Go in quiet anyway."],
  "turfwar":["Two gangs on one corner. Good news, they hate each other. Bad news, they both hate you.","Two crews, one sidewalk, zero indoor voices. Let them tire each other out.","They're fighting over a corner that doesn't even have a bench."],
  "rampage":["That's a demolition walker. It's four stories. Okay. Okay! Knees. Everything with knees hates getting hit in the knees.","Walker's loose. Four stories, one driver, no license. Knees!","The big one's back. It got new paint. It did not get new knees."],
  "blackout":["Whole street's dark. Three breaker boxes, all popped. Get the lights back before people get clever.","Power's out again. Three boxes. Follow the sparks.","It's pitch black down there. I can hear people being brave. Hurry."],
  "hideout":["That's a crew's whole hideout. Tents, crates, a boss with a chair. Go quiet or go loud, I support you either way.","This is where they all live. There's a couch. Don't get comfortable.","Whole crew's home. Pick off the ones by themselves first. Or don't, I'm not your dad."],
  "training":["Clock's running. I'm keeping score, and I'm not rounding up.","Same course. Beat your last time and I'll do the dishes.","Go when you're ready. The clock's already mad at you."],
  "wanted":["Hey, so, people are calling in about YOU. Maybe stop hitting the benches?","That's a lot of broken hydrants for a guy with no crime happening."],
  "train":["The elevated lost its brakes. Get up on the track over the north avenue and stop it with your hands.","No brakes on the elevated. Track, hands, push. You know the thing.","It's the train again. Get in front and dig in. It's going to be loud."],
  "called":["Somebody just called it in. Help's rolling.","I'm hearing it on the scanner. Units on the way."],
  "super":["Whoa. Your readings are off the chart. Let it OUT!","You're glowing. Is that normal? Use it!"],
  "backup":["Uh. They called their friends. All of them, I think.","Heads up, more of them! Were they WAITING?","Round two. I should've ordered food."],
  "thanks":["Hey, hang on. Somebody's running at you. The nice kind."],
  "quit":["Did he just quit? I think he just quit crime."],
  "ghost":["I was watching the whole time and even I missed it.","They're going to wake up and blame each other. Beautiful.","Not one of them saw you. I'm putting that on a shirt."]}}
const REST={"quiet":95.0,"sky":240.0,"combo":60.0,"hurt":45.0,"stunned":25.0,"night":900.0,"super":200.0}
var game
var turn={} # next line per cue, so nothing repeats until the set runs out
var rest={}
var calm=0.0
var was_active=""
var was_mode="ready"

func say(cue,rank=2):
 if rest.get(cue,0.0)>0 or game.link.dead():return false
 if rank<2 and not game.profile.data.assists.get("jordan small talk",true):return false # calls always come through
 var set=LINES.Jordan[cue]
 var key=cue
 var i=int(turn.get(key,0))
 turn[key]=i+1
 rest[cue]=REST.get(cue,4.0)
 calm=0.0
 game.subtitle("Jordan",set[i%set.size()],4.6,rank)
 var h=game.hero
 if h.is_on_floor() and h.combat.move=="" and h.lock_time<=0 and not h.carrying and h.visual.gesture.kind in ["","fists","roll"]:h.visual.gesture.start("ear")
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
