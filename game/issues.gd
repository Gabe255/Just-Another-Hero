extends RefCounted
## The story, one issue per function. Steps are played by mission.gd, scenes are filmed by cutscene.gd.
## Rule of thumb: no two steps in a row ask for the same thing, and a fight always means something.
const LAST=8
const HALL=Vector3(0,0,-600)
const LAB=Vector3(0,0,-400)
const CITY_HALL=Vector3(-20,0,-61)
const PITCH=Vector3(-82,0,0)
const YARD=Vector3(98,0,-1)
const ROOF=Vector2(19,22) # flat roof over Loop Street
const V=Vector3.ZERO
var game
var made={}

func setup(g):game=g

func issue(n):
 if not made.has(n):made[n]=call("issue_%d"%n)
 return made[n]

# One shot. Lines time themselves; the shot is as long as the talking.
func S(at,cam,cast,lines=[],more={}):
 var s={"at":at,"cam":cam,"cast":cast,"say":[],"cap":[]}
 var t=more.get("wait",.35)
 for l in lines:
  if l[0]=="CAP":s.cap.append([t,l[1]])
  else:s.say.append([t,l[0],l[1].replace("%NAME%",game.called())])
  t+=clampf(l[1].length()*.055+.75,1.5,5.2)
 s.len=maxf(t+.15,more.get("len",0.0))
 s.merge(more)
 if more.has("len"):s.len=maxf(t+.15,more.len)
 if more.has("home"):s.erase("at")
 if cam.is_empty():s.erase("cam")
 return s

func home(cam,cast,lines=[],more={}):
 more["home"]=true
 return S(V,cam,cast,lines,more)

func fans(n):game.city.data.fans=maxi(0,int(game.city.data.fans)+n)
func trust(n):game.campaign.flags["trust"]=int(game.campaign.flags.get("trust",0))+n
func f(k):return game.campaign.flags.get(k)
func partner():return int(game.campaign.flags.get("trust",0))>0
func leave_town(who):if who not in game.city.data.gone:game.city.data.gone.append(who)

# ---------- 1 ----------
func issue_1():return {"number":1,"title":"Just a Regular Tuesday","color":"3a56c8","at":V,"hook":"","steps":[],"goals":[]}

func news():
 return [
  home([Vector3(-2.2,1.5,1.0),Vector3(.8,1.15,3.6),Vector3(-1.7,1.4,1.5),Vector3(.8,1.15,3.6)],[["JORDAN",Vector3(1.5,0,3.9),Vector3(-2,0,2.4),"work"],["YOU",Vector3(.1,0,3.3),Vector3(3,0,4.2),"slump"]],
   [["CAP","LATER THAT NIGHT"],["JORDAN","Shh! You're on. You're ON."],["YOU","I'm what?"]],{"hour":22}),
  S(CITY_HALL,[Vector3(.3,2.0,2.6),Vector3(0,1.55,0),Vector3(.2,1.8,1.9),Vector3(0,1.55,0)],[["REPORTER",V,Vector3(0,0,4),"Talk"]],
   [["REPORTER","Two rogue drones, stopped tonight on Loop Street."],["REPORTER","By Daybreak? No. By Gold Standard? Also no."],["REPORTER","By, uh... just another hero."]],{"hour":21.5,"fov":46,"key":[Vector3(1.2,2.6,2.2),"fff0d8",2.6]}),
  home([Vector3(-.4,1.55,1.4),Vector3(.8,1.2,3.6),Vector3(-.1,1.5,1.9),Vector3(.8,1.25,3.6)],[["JORDAN",Vector3(1.5,0,3.9),Vector3(-1,0,2.6),"alarm"],["YOU",Vector3(.1,0,3.3),Vector3(3,0,4.0),"slump"]],
   [["YOU","That's not a name. That's a shrug."],["JORDAN","It's TRENDING. And you made The List!"],["YOU","I'm on The List? What number?"],["JORDAN","Twenty."],["YOU","Out of?"],["JORDAN","...Don't worry about it."]],{"cut":true,"fov":50,"hour":22})]

# ---------- 2 ----------
func issue_2():
 var P=CITY_HALL
 var GS=["GOLD STANDARD",Vector3(0,1.0,-2.4),Vector3(0,1,4),"Talk"]
 var crowd=[["REPORTER",Vector3(-1.6,0,.2),Vector3(0,0,-3),"Phone"],["FAN ONE",Vector3(1.4,0,.1),Vector3(0,0,-3),"Cheer"],["FAN TWO",Vector3(2.5,0,-.7),Vector3(0,0,-3),"Cheer"],["KID",Vector3(-.4,0,.3),Vector3(0,0,-3),"Cheer"],["WALT",Vector3(-3.1,0,-.2),Vector3(0,0,-3),"Idle"]]
 var path=[Vector3(-20,16,-44),Vector3(-40,24,-44),Vector3(-40,26,-10),Vector3(-40,24,28),Vector3(-18,22,40),Vector3(12,22,40),Vector3(40,24,40),Vector3(40,26,10),Vector3(40,26,-24),Vector3(56,24,-42),Vector3(80,22,-44),Vector3(82,20,-16),Vector3(84,16,4)]
 return {"number":2,"title":"Twenty Out of Twenty","color":"d9a520","at":Vector3(-11,.05,-51),"hook":"Gold Standard is holding a press day at City Hall",
  "tease":"You're moving up. Also, somebody keeps shouting at mailboxes on Loop Street. Next marker's gold.",
  "steps":[
   {"do":"scene","shots":[
    S(P,[Vector3(6.2,2.6,3.4),Vector3(-.4,1.7,-1.6),Vector3(5.0,2.2,2.6),Vector3(-.2,1.8,-1.8)],[GS]+crowd,[["CAP","CITY HALL. GOLD STANDARD'S PRESS DAY."],["GOLD STANDARD","And that is why I always floss. Next question!"]],{"hour":15.5}),
    S(P,[Vector3(.9,2.7,-.1),Vector3(0,2.5,-2.4),Vector3(.6,2.65,-.6),Vector3(0,2.55,-2.4)],[GS],[["GOLD STANDARD","Today we welcome the newest name on The List!"],["GOLD STANDARD","Way, way down The List."]],{"cut":true,"fov":44}),
    S(P,[Vector3(5.7,1.75,-.1),Vector3(1.2,1.75,-2.0),Vector3(5.3,1.7,-.3),Vector3(1.2,1.75,-2.0)],[GS]+crowd+[["YOU",Vector3(4.0,0,-.9),Vector3(0,0,-2.4),"slump"]],[["GOLD STANDARD","What are you, nineteen?"],["YOU","Twenty."],["GOLD STANDARD","TWENTY! Let's hear it for effort!"]],{"cut":true,"fov":48}),
    S(P,[Vector3(3.5,1.75,.4),Vector3(1.3,1.45,-1.0),Vector3(3.2,1.7,.2),Vector3(1.3,1.5,-1.0)],[["GOLD STANDARD",Vector3(.9,0,-1.2),Vector3(2.4,0,-.8),"Talk"],["YOU",Vector3(2.4,0,-.8),Vector3(.9,0,-1.2),"fists"],["REPORTER",Vector3(-1.4,0,.3),Vector3(1,0,-1),"Phone"]],[["GOLD STANDARD","Race me to the harbor. For the cameras."],["YOU","I sort of have a class at..."],["GOLD STANDARD","GO!"]],{"cut":true,"fov":50})]},
   {"do":"race","rival":"GoldStandard","speed":22.0,"path":path,"line":"Beat Gold Standard to the harbor","radio":[["Jordan","He's already gone. He counted HIMSELF down. Go, go, go!"]],
    "trouble":{"after":6,"name":"Nadine","at":Vector2(24.6,2),"shout":"HELP! The scaffold's gone! Somebody!","time":30.0,"thanks":"Everybody else flew right over me.","radio":[["Jordan","Wait. There's a woman hanging off a roof on Loop Street. Gold flew right over her."],["Jordan","You'll lose the race. Your call."]]}},
   {"do":"scene","leave":Vector3(84,.1,4),"shots":func(m):
    var lost=m.flag("caught")==true
    var C=Vector3(86,0,3)
    var both=[["GOLD STANDARD",Vector3(-1.0,0,0),Vector3(1,0,0),"Idle"],["YOU",Vector3(.9,0,.1),Vector3(-1,0,0),"slump" if lost else "fists"],["REPORTER",Vector3(.2,0,-1.8),Vector3(0,0,1),"Phone"]]
    return [S(C,[Vector3(2.2,1.6,3.0),Vector3(0,1.45,0),Vector3(1.6,1.6,2.6),Vector3(0,1.45,0)],both,
      [["GOLD STANDARD","Thirty-one seconds. You stop for a sandwich?"],["YOU","Somebody was falling. You flew right over her."],["GOLD STANDARD","...I didn't see anybody."]] if lost else
      ([["GOLD STANDARD","You BEAT me? Nobody beats... it's the wind. Westerly."],["YOU","There was a woman on a roof. We both flew over her."],["GOLD STANDARD","...I didn't see anybody."]] if m.flag("won") else [["GOLD STANDARD","And that's the race! Smile, it helps."],["YOU","There was a woman on a roof. We both flew over her."],["GOLD STANDARD","...I didn't see anybody."]])),
     S(C,[Vector3(-.3,1.65,-.9),Vector3(.2,1.6,-1.8),Vector3(-.1,1.65,-1.05),Vector3(.2,1.6,-1.8)],both,[["REPORTER","Channel Six! What happened up there?"]],{"cut":true,"fov":46})]},
   {"do":"choice","who":"REPORTER","text":"A witness says a woman nearly fell. Where was Gold Standard?","options":[
     ["\"He flagged me down. We're good.\"",func(m):trust(1);m.radio([["Gold Standard","You didn't have to do that."],["Jordan","That was nice of you. He's going to be so weird about it."]])],
     ["\"He flew right past her.\"",func(m):trust(-1);fans(250);m.radio([["Gold Standard","Enjoy the headline."],["Jordan","True. But ouch."]])],
     ["\"She's okay. That's the story.\"",func(m):trust(1);m.flag("humble",true);m.radio([["Jordan","Good answer. I'd have said something way worse."]])]]},
   {"do":"go","at":Vector2(-19,22),"r":6.0,"land":true,"line":"Somebody is waiting on the roof at Loop Street","radio":[["Jordan","Um. Don't panic. Daybreak is on our roof. THE Daybreak. I'm panicking."]]},
   {"do":"scene","shots":[
    S(Vector2(-19,22),[Vector3(.4,1.3,4.0),Vector3(0,1.35,0),Vector3(.3,1.5,3.1),Vector3(0,1.4,0)],[["DAYBREAK",Vector3(-.9,0,0),Vector3(3,0,4),"Idle"],["YOU",Vector3(1.0,0,.4),Vector3(-1,0,0),"slump"]],[["CAP","NUMBER ONE ON THE LIST. ELEVEN YEARS RUNNING."],["DAYBREAK","So you're twenty."],["YOU","Everyone keeps saying it like that."]],{"hour":18.8}),
    S(Vector2(-19,22),[Vector3(.7,1.7,1.3),Vector3(-.9,1.65,0),Vector3(.4,1.7,1.0),Vector3(-.9,1.65,0)],[["DAYBREAK",Vector3(-.9,0,0),Vector3(1.4,0,.8),"Talk"],["YOU",Vector3(1.0,0,.4),Vector3(-1,0,0),"slump"]],[["DAYBREAK","Know what number one means? You're the first name they yell."],["DAYBREAK","And the first one they blame."]],{"cut":true,"fov":42,"hour":18.8}),
    S(Vector2(-19,22),[Vector3(-.6,1.7,1.5),Vector3(1.0,1.6,.4),Vector3(-.3,1.7,1.3),Vector3(1.0,1.6,.4)],[["DAYBREAK",Vector3(-.9,0,0),Vector3(1.4,0,.8),"Talk"],["YOU",Vector3(1.0,0,.4),Vector3(-1,0,0),"fists"]],[["YOU","I'm still going to get there."],["DAYBREAK","Good. Then don't chase the number. Catch the people."],["DAYBREAK","Also, you fly like a shopping cart."]],{"cut":true,"fov":44,"hour":18.8})]}],
  "goals":[["Went back for Nadine",func(c):return c.flags.get("caught")==true],["Kept it kind for the cameras",func(c):return int(c.flags.get("trust",0))>0],["No second takes",clean]]}

func clean(c):return int(c.book.get("downs",0))==0
func unseen(c):return int(c.book.get("seen",0))==0

# ---------- 3 ----------
func issue_3():
 var C=PITCH
 var mad=["CRASHOUT",V,Vector3(3,0,2),"Talk"]
 return {"number":3,"title":"The Theater Guy","color":"d8642f","at":Vector3(-9.6,.05,26),"hook":"Somebody is shouting at mailboxes on Loop Street",
  "tease":"The power's flickering all over town. Mine too. I hate that. Next marker's gold.",
  "steps":[
   {"do":"clues","suit":false,"line":"Look at what Crashout left behind","radio":[["Jordan","Crashout went through here ten minutes ago. Yelling. But, like... rehearsed yelling?"]],"spots":[
     [Vector3(-9.8,0,17),"Check the flattened mailbox",[["You","Punched flat. There's a page stuck to it."],["You","\"ENTER CRASHOUT, FURIOUS.\" ...Those are stage directions."]]],
     [Vector3(9.6,0,3),"Look at the chalk mark",[["You","A chalk X. \"STAND HERE. BIGGER ARMS.\""],["Jordan","Somebody BLOCKED this scene? Like a play?"]]],
     [Vector3(-9.8,0,-12),"Pick up the ringing phone",[["Unknown","Louder in the second act, Mr. Crashout. The back row paid too."],["Jordan","That's not a crime boss. That's a THEATER guy."]]]]},
   {"do":"tail","name":"Stagehand","path":[Vector3(-9.4,0,-4),Vector3(-9.4,0,33.4),Vector3(-33.6,0,33.4),Vector3(-46.4,0,33.4),Vector3(-46.4,0,6)],"pace":3.6,"line":"Follow the stagehand","radio":[["Jordan","Guy in a headset, your street, carrying an envelope. Follow him. Quietly. Roofs are good."],["Jordan","He keeps checking a clipboard. Who does crime with a CLIPBOARD?"]]},
   {"do":"go","at":PITCH,"r":18.0,"line":"Get to the stadium pitch","radio":[["Jordan","He went into the stadium. And I can hear yelling from HERE."]]},
   {"do":"scene","leave":PITCH+Vector3(7,.1,4),"shots":[
     S(C,[Vector3(7,1.0,6),Vector3(0,1.4,0),Vector3(5.2,1.2,4.6),Vector3(0,1.4,0)],[mad],[["CRASHOUT","\"You! Hero! You are... too... lat.\""],["CRASHOUT","\"LATTE?\" Who WROTE this?!"]],{"hour":17.5}),
     S(C,[Vector3(1.0,1.75,3.8),Vector3(.8,1.45,.6),Vector3(1.0,1.7,3.4),Vector3(.8,1.45,.6)],[mad,["YOU",Vector3(2.4,0,1.6),V,"slump"]],[["YOU","I think it says \"too late.\""],["CRASHOUT","DON'T CORRECT ME! I'm in CHARACTER!"]],{"cut":true})]},
   {"do":"boss","who":"Crashout","at":PITCH,"half":Vector2(17,11),"hp":10,"page":"SECOND ACT","line":"\"I will crush you like...\" LINE! What's my LINE?!","tip":"Jump or fly over the shockwave","phases":[
     [6,func(m):
      m.events.villain_say("Stagehands! ENTER! Stage... that way!")
      m.add_crew(["brawler","kicker"])]]},
   {"do":"scene","shots":[
     S(C,[Vector3(2.6,.8,2.4),Vector3(.2,.9,0),Vector3(2.1,.85,2.0),Vector3(.2,.9,0)],[["CRASHOUT",V,Vector3(3,0,2),"Cower"],["YOU",Vector3(1.9,0,.3),V,"slump"]],[["CRASHOUT","He said if I was scary enough, everybody would know my name."],["YOU","Who said?"],["CRASHOUT","Never saw him. Just notes. So many NOTES."],["CRASHOUT","I used to coach little league, man."]],{"fov":46})]},
   {"do":"choice","who":"CRASHOUT","text":"So. What happens now?","options":[
     ["Help him up",func(m):m.flag("crashout","friend");leave_town("Crashout");m.radio([["Crashout","You're not gonna... huh. Okay. I owe you a BIG one. ANGRILY."],["Jordan","You just made friends with a natural disaster."]])],
     ["Hold him for the cameras",func(m):m.flag("crashout","booked");leave_town("Crashout");fans(400);m.radio([["Crashout","Yeah. Figures. Everybody's in show business."],["Jordan","Numbers are up. He looked kind of sad though."]])]]},
   {"do":"scene","shots":[
     S(PITCH,[Vector3(24,8,-1),Vector3(27.5,7,-4),Vector3(25,8,-2),Vector3(27.5,7,-4)],[["THE DIRECTOR",Vector3(27.5,6.7,-4),Vector3(10,6,2),"Applause"]],[["CAP","SECTION C. ROW TWELVE. ONE TICKET SOLD."],["THE DIRECTOR","Marvelous. The audience does adore an underdog."],["THE DIRECTOR","Let us see how he does... in the dark."]],{"hour":18.5,"fov":46,"enter":seat})]}],
  "goals":[["Tailed him without a retry",func(c):return int(c.book.get("downs",0))==0],["Heard Crashout out",func(c):return c.flags.get("crashout")=="friend"],["Kept your cool under 5 hits",func(c):return int(c.book.get("hits",0))<5]]}

# The Director sits wherever the stands really are.
func seat(film,A):
 var v=film.cast.get("THE DIRECTOR")
 if v==null:return
 var hit=game.hero.ray(Vector3(v.position.x,40,v.position.z),Vector3(v.position.x,-1,v.position.z))
 var y=hit.position.y if hit else 0.0
 film.shots[film.shot].cam=[Vector3(v.position.x-3.2,y+1.9,v.position.z+3.0),Vector3(v.position.x,y+1.4,v.position.z),Vector3(v.position.x-2.3,y+1.8,v.position.z+2.2),Vector3(v.position.x,y+1.5,v.position.z)]
 v.position.y=y+.9

# ---------- 4 ----------
func power(k):
 game.block.borough.power=k
 game.block.borough.night=-1.0

func issue_4():
 var N=Vector3(-6,0,-53)
 return {"number":4,"title":"Lights Out","color":"4b3aa8","at":Vector3(9.6,.05,-24),"hook":"The lights are flickering on Loop Street",
  "tease":"Heads up. Somebody is wearing your logo. Badly. Next marker's gold.",
  "steps":[
   {"do":"scene","shots":[
     home([Vector3(-2.0,1.5,1.2),Vector3(.9,1.15,3.7),Vector3(-1.6,1.45,1.6),Vector3(.9,1.15,3.7)],[["JORDAN",Vector3(1.5,0,3.9),Vector3(-1,0,2.6),"work"],["YOU",Vector3(-.2,0,3.2),Vector3(3,0,4),"slump"]],[["JORDAN","Forty hours. My final project is at ninety-nine percent."],["YOU","Nice. Did you save it?"],["JORDAN","I'm GOING to, right after..."]],{"hour":21.6}),
     home([Vector3(.2,1.5,2.2),Vector3(1.5,1.35,3.9),Vector3(.4,1.5,2.5),Vector3(1.5,1.35,3.9)],[["JORDAN",Vector3(1.5,0,3.9),Vector3(-1,0,2.6),"alarm"]],[["JORDAN","..."],["JORDAN","NOOOOOO!"]],{"cut":true,"fov":44,"hour":1.0,"key":[Vector3(.6,1.5,2.9),"6f8cff",.7]}),
     home([Vector3(-1.0,1.5,1.7),Vector3(.8,1.2,3.6),Vector3(-.7,1.5,2.0),Vector3(.8,1.2,3.6)],[["JORDAN",Vector3(1.5,0,3.9),Vector3(-1,0,2.6),"slump"],["YOU",Vector3(-.2,0,3.2),Vector3(3,0,4),"slump"]],[["JORDAN","The whole city's down. Everything. Except one website."],["YOU","Which one?"],["JORDAN","The List. Why does a LIST have backup power?"]],{"cut":true,"hour":1.0,"key":[Vector3(.6,1.5,2.9),"6f8cff",.9]})]},
   {"do":"call","run":func(m):
      game.city.data.clock=1330.0
      power(0.0)
      m.radio([["Jordan","Three people stuck up high with no lights and no stairs. Bring them to Harbor Coffee."]]),"wait":.4},
   {"do":"carry","to":Vector3(-9.6,0,7),"r":6.5,"line":"Find the people stuck in the dark","people":[
      [Vector2(16,24),"Night nurse","I'm due at the hospital! The door locked behind me!"],
      [Vector2(-20,-14),"Mr. Bell","I came up for one star. ONE."],
      [Vector2(12.5,-22),"Delivery guy","I have eleven pizzas and no phone battery."]]},
   {"do":"crew","at":Vector3(0,0,-19),"line":"Take back the breaker without a sound","roster":["brawler","kicker","shooter","kicker"],"beats":[[Vector3(-6,0,-11),Vector3(-6,0,-26)],[Vector3(6,0,-26),Vector3(6,0,-11)],[Vector3(-3,0,-28),Vector3(4,0,-28)],[Vector3(0,0,-13),Vector3(1.5,0,-22)]],"radio":[["Jordan","Somebody's guarding the main breaker on Loop Street. In the dark. With sunglasses."],["Jordan","They can't see much. Neither can you. Use the ledges."]]},
   {"do":"scene","leave":N+Vector3(5,.1,3),"shots":[
     S(N,[Vector3(5,.8,4),Vector3(0,2.6,0),Vector3(4,1.0,3.4),Vector3(0,2.8,0)],[["NOCTURNAL",Vector3(0,1.7,0),Vector3(4,1.5,3),"Hover"],["YOU",Vector3(3.2,0,1.6),V,"brace"]],[["NOCTURNAL","The dark was here first. You all just kept interrupting it."],["YOU","People are stuck in elevators!"],["NOCTURNAL","I don't pick the night. He rents it from me."]],{"hour":22.5,"key":[Vector3(1,3,2),"9a74ff",2.2]}),
     S(N,[Vector3(1.6,2.6,1.9),Vector3(0,3.2,0),Vector3(1.2,2.7,1.5),Vector3(0,3.25,0)],[["NOCTURNAL",Vector3(0,1.7,0),Vector3(4,1.5,3),"Talk"],["YOU",Vector3(3.2,0,1.6),V,"brace"]],[["YOU","He? He who?"],["NOCTURNAL","The one who writes your little list."]],{"cut":true,"fov":40,"hour":22.5,"key":[Vector3(1,3,2),"9a74ff",2.2]})]},
   {"do":"boss","who":"Nocturnal","at":N,"half":Vector2(8,7),"hp":8,"page":"LIGHT 'EM UP","line":"You can't hit what you can't see.","tip":"Hit while the lamp is lit","lamps":[N+Vector3(-6,0,-5),N+Vector3(6,0,-5),N+Vector3(-6,0,5),N+Vector3(6,0,5)],"radio":[["Jordan","The street lamps! Hit one, it'll run for a few seconds. They can't hide in the light!"]]},
   {"do":"choice","who":"JORDAN","text":"Hospital's generators have about three minutes. But Nocturnal's getting away, and they KNOW who he is. What do we do?","options":[
      ["Power the hospital first",func(m):m.flag("night","hospital");fans(300);m.radio([["Jordan","Lights on at Westbrook General. You can hear them cheering from here."]])],
      ["Go after Nocturnal",func(m):m.flag("night","chase");m.radio([["Nocturnal","Fine. He never works anywhere without a curtain. Now let me sleep."],["Jordan","Daybreak got the hospital. She says you owe her one."]])]]},
   {"do":"call","run":func(m):
      power(1.0)
      game.sfx.play("charge",1.2),"wait":1.2},
   {"do":"scene","shots":[
      S(ROOF,[Vector3(3.6,1.5,2.8),Vector3(0,1.3,0),Vector3(3.0,1.5,2.4),Vector3(0,1.35,0)],[["RUBBERBAND",Vector3(-.8,0,0),Vector3(4,0,1),"Talk"],["YOU",Vector3(.9,0,.3),Vector3(-2,0,0),"slump"]],[["RUBBERBAND","I held two power lines together. With my ARMS. Two hours."],["YOU","That was you? That's incredible!"],["RUBBERBAND","Nobody filmed it. I checked."]],{"hour":6.4}),
      S(ROOF,[Vector3(.5,1.6,1.5),Vector3(-.8,1.55,0),Vector3(.3,1.6,1.2),Vector3(-.8,1.55,0)],[["RUBBERBAND",Vector3(-.8,0,0),Vector3(4,0,1),"Idle"],["YOU",Vector3(.9,0,.3),Vector3(-2,0,0),"slump"]],[["RUBBERBAND","Gold Standard's on Channel Six saying HE fixed it."]],{"cut":true,"fov":42,"hour":6.4})]},
   {"do":"choice","who":"REPORTER","text":"Gold Standard says he restored the power. Anything to add?","options":[
      ["\"Good for him. City's safe.\"",func(m):trust(1);m.radio([["Jordan","You are a better person than me. I drafted SIX replies."]])],
      ["\"Ask him which breaker.\"",func(m):trust(-1);fans(300);m.radio([["Jordan","He said \"the big one.\" On live TV. This is the best day of my life."]])],
      ["\"Rubberband did half of it.\"",func(m):trust(1);m.flag("band",1);m.radio([["Rubberband","You... said my name. On the news. My mom's gonna cry."]])]]}],
  "goals":[["Nobody at the breaker saw you",unseen],["Hospital first",func(c):return c.flags.get("night")=="hospital"],["No second takes",clean]]}

# ---------- 5 ----------
func issue_5():
 var K=Vector3(-8,0,73)
 var CAT=["COPYCAT",V,Vector3(2,0,3),"Cheer"]
 return {"number":5,"title":"Bad Copy","color":"d2488a","at":Vector3(-9.6,.05,-20),"hook":"Someone in Evergreen Park is dressed as you",
  "tease":"Trucks have been rolling into Iron Harbor all night. Big ones. Next marker's gold.",
  "steps":[
   {"do":"scene","shots":[
     home([Vector3(-1.8,1.5,1.3),Vector3(.8,1.15,3.6),Vector3(-1.4,1.5,1.7),Vector3(.8,1.2,3.6)],[["JORDAN",Vector3(1.5,0,3.9),Vector3(-1,0,2.6),"work"],["YOU",Vector3(-.2,0,3.2),Vector3(3,0,4),"slump"]],[["JORDAN","So. New number eleven on The List."],["YOU","Ooh. Is it me?"],["JORDAN","It is... wearing you."]],{"hour":11}),
     S(K,[Vector3(1.4,1.0,3.6),Vector3(0,1.4,0),Vector3(1.0,1.0,2.9),Vector3(0,1.5,0)],[CAT,["WALT",Vector3(-1.9,0,1.0),V,"Idle"]],[["COPYCAT","FEAR NOT! It is I! Just... Another... GUY!"],["COPYCAT","Lightning! Pchoo! Did you feel it? It's invisible."]],{"hour":11,"fov":50}),
     home([Vector3(.0,1.55,2.2),Vector3(-.2,1.5,3.2),Vector3(.05,1.55,2.35),Vector3(-.2,1.5,3.2)],[["YOU",Vector3(-.2,0,3.3),Vector3(.2,0,1),"slump"]],[["YOU","Is that a bath towel?"]],{"cut":true,"fov":50,"hour":11})]},
   {"do":"clues","suit":false,"line":"Look into Copycat's rescues","radio":[["Jordan","Three daring rescues this morning, all in Evergreen Park. Suspicious. Go look."]],"spots":[
     [Vector3(-14,0,70),"Check the rescued cat",[["You","The cat has a bow on. And a price tag."],["Jordan","He BOUGHT a cat to rescue?!"]]],
     [Vector3(-.8,0,64),"Check the terrifying smoke",[["You","It's a fog machine. \"Rental. Return by Thursday.\""],["You","It's sparking a little. That can't be good."]]],
     [Vector3(-26,0,70),"Read the cards in the bush",[["You","Cue cards. \"GASP.\" \"CHEER.\" \"FAINT, OPTIONAL.\""],["Jordan","Same handwriting as Crashout's script. It's the theater guy!"]]]]},
   {"do":"chase","who":"COPYCAT","path":[Vector3(-8,0,70),Vector3(-30,0,70),Vector3(-33,0,46.4),Vector3(-4,0,46.4),Vector3(33.4,0,46.4),Vector3(46.4,0,46.4),Vector3(46.4,0,74),Vector3(46.4,0,33.6),Vector3(33.4,0,33.6),Vector3(4,0,33.6),Vector3(-33.4,0,33.6)],"pace":10.5,"line":"Catch Copycat","radio":[["Copycat","Oh no. It's the REAL one. SCOOTER!"],["Jordan","He's on a scooter. A kick scooter. Please catch him. Please."]]},
   {"do":"scene","shots":func(m):
     var at=m.home_at
     at.y=0
     return [S(at,[Vector3(2.4,1.3,2.6),Vector3(0,1.2,0),Vector3(1.9,1.3,2.2),Vector3(0,1.25,0)],[["COPYCAT",V,Vector3(3,0,1),"Cower"],["YOU",Vector3(1.6,0,-.2),V,"slump"]],[["COPYCAT","Okay! OKAY! He pays me per GASP!"],["YOU","Who does?"],["COPYCAT","Curtain guy! He said you were too good. The list needed a joke."]]),
      S(at,[Vector3(.9,1.5,1.4),Vector3(0,1.45,0),Vector3(.7,1.5,1.2),Vector3(0,1.45,0)],[["COPYCAT",V,Vector3(3,0,1),"Idle"]],[["COPYCAT","I just wanted to see what it felt like. You know. Being you."],["COPYCAT","...Do you smell smoke? REAL smoke?"]],{"cut":true,"fov":44})]},
   {"do":"carry","time":150.0,"to":Vector3(-4,0,47),"r":7.5,"smoke":true,"line":"Get everyone out of the smoke","radio":[["Jordan","The fog machine caught fire! The whole picnic lawn's smoking! Three people in there!"],["Copycat","I can HELP! I'll... I'll point!"]],"people":[
     [Vector3(-10,0,78),"Picnic mom","Over here! I can't see the path!"],
     [Vector3(-20,0,66),"Jogger","My knee! I tripped on a CUE CARD!"],
     [Vector3(2,0,84),"Old man","I'm not leaving without my sandwich. Okay, I'm leaving."]]},
   {"do":"choice","who":"REPORTER","text":"Two heroes on the scene! Which one of you saved these people?","options":[
     ["\"He helped. Give him a wave.\"",func(m):m.flag("copycat","friend");trust(0);m.radio([["Copycat","They're clapping. For REAL. Nobody held up a card."],["Copycat","I'm gonna return the cat money. And the fog machine. And the cat's staying."]])],
     ["\"He's a fake. Ask him about the fog.\"",func(m):m.flag("copycat","exposed");fans(350);m.radio([["Copycat","That's fair. That's... yeah."],["Jordan","He's folding up the towel. Oh, that's hard to watch."]])]]},
   {"do":"scene","shots":[
     home([Vector3(-1.4,1.55,1.6),Vector3(.7,1.25,3.6),Vector3(-1.0,1.5,1.9),Vector3(.7,1.25,3.6)],[["JORDAN",Vector3(1.4,0,3.8),Vector3(-1,0,2.6),"slump"],["YOU",Vector3(-.1,0,3.2),Vector3(3,0,4),"slump"]],[["JORDAN","Crashout. The blackout. Copycat. All scripted."],["YOU","He's casting villains."],["JORDAN","He's casting HEROES. That's what The List is."],["JORDAN","It's not a ranking. It's a CAST LIST."]],{"hour":20.5})]}],
  "goals":[["Caught Copycat first try",clean],["Gave him a real moment",func(c):return c.flags.get("copycat")=="friend"],["Everyone out in under two minutes",func(c):return float(c.book.get("carry_time",999))<120]]}

# ---------- 6 ----------
func issue_6():
 var B=["RUBBERBAND",Vector3(-.7,0,0),Vector3(4,0,1.4),"Idle"]
 var Q=Vector3(117.7,0,22)
 return {"number":6,"title":"Dead Weight","color":"b8433a","at":Vector3(9.6,.05,24),"hook":"Rubberband wants to talk. He brought noodles",
  "tease":"I've got a lead on the theater guy. I'm going to check it out. Don't worry! I'll be careful.",
  "steps":[
   {"do":"scene","shots":[
     S(ROOF,[Vector3(3.4,1.4,2.6),Vector3(0,1.2,0),Vector3(2.8,1.4,2.2),Vector3(0,1.25,0)],[B,["YOU",Vector3(.9,0,.3),Vector3(3,0,2),"slump"]],[["CAP","LUNCH. SEVEN STORIES UP."],["RUBBERBAND","Four years I've been number eight. You did it in a WEEK."],["YOU","It's just a list."],["RUBBERBAND","It's just a list when you're going up it."]],{"hour":13}),
     S(ROOF,[Vector3(.6,1.6,1.5),Vector3(-.7,1.5,0),Vector3(.4,1.6,1.2),Vector3(-.7,1.5,0)],[B,["YOU",Vector3(.9,0,.3),Vector3(-2,0,0),"slump"]],[["RUBBERBAND","I got a letter. Fancy paper. It says he could write me a bigger part."]],{"cut":true,"fov":42,"hour":13})]},
   {"do":"choice","who":"RUBBERBAND","text":"I didn't answer it. Yet. Tell me I'm being dumb.","options":[
     ["\"You held up a city. With your arms.\"",func(m):m.flag("band","steady");m.radio([["Rubberband","...Yeah. I did do that. I'm throwing this letter in the soup."]])],
     ["\"Don't be dumb.\"",func(m):m.flag("band","lost");m.radio([["Rubberband","Right. Yeah. See you around, big shot."],["Jordan","He took the letter with him."]])],
     ["\"What if we answered it together?\"",func(m):m.flag("band","steady");m.radio([["Rubberband","A trap? For HIM? Oh, I'm so in. I'm basically made of trap."]])]]},
   {"do":"crew","at":YARD,"line":"Get past the harbor crew","roster":["brawler","shooter","shield","kicker","kicker"],"beats":[[YARD+Vector3(-9,0,-5),YARD+Vector3(-9,0,4)],[YARD+Vector3(9,0,4),YARD+Vector3(9,0,-5)],[YARD+Vector3(-4,0,5),YARD+Vector3(4,0,5)],[YARD+Vector3(5,0,-5),YARD+Vector3(-5,0,-5)],[YARD+Vector3(0,0,-2),YARD+Vector3(0,0,3)]],"radio":[["Jordan","The theater guy's getting deliveries at Iron Harbor. Heavy ones. Quiet is better."]]},
   {"do":"clues","line":"Open the crates","spots":[
     [YARD+Vector3(-6,0,3),"Open crate 14",[["You","\"One bridge, collapsing. Some assembly required.\""],["Jordan","He's shipping in DISASTERS?"]]],
     [YARD+Vector3(6,0,-3),"Open crate 15",[["You","Rain machines. Rubble. A box marked \"SCREAMS, ASSORTED.\""],["You","And a seating chart. For the whole city."]]]]},
   {"do":"scene","leave":YARD+Vector3(-6,.1,2),"shots":[
     S(YARD,[Vector3(-5,1.0,3.6),Vector3(2,1.7,0),Vector3(-3.6,1.1,3.0),Vector3(2,1.7,0)],[["HEAVYWEIGHT",Vector3(5,0,0),Vector3(-4,0,0),"Walk",Vector3(2.4,0,0)],["YOU",Vector3(-2,0,.6),Vector3(4,0,0),"brace"]],[["HEAVYWEIGHT","Shift's over, kid."],["YOU","There are people working back here!"],["HEAVYWEIGHT","Nothing personal. He pays by the pound."]],{"hour":17.5}),
     S(YARD,[Vector3(.4,1.2,2.0),Vector3(2.4,1.9,0),Vector3(.9,1.2,1.6),Vector3(2.4,2.0,0)],[["HEAVYWEIGHT",Vector3(2.4,0,0),Vector3(-4,0,0),"Cheer"]],[["HEAVYWEIGHT","HRRRAAAAH!"]],{"cut":true,"fov":54,"tick":quake})]},
   {"do":"carry","under":true,"time":170.0,"to":Vector3(82,0,-1),"r":8.0,"line":"Get the dock workers out","radio":[["Jordan","He knocked the stacks over! Three workers pinned. Lift the containers, then carry them to the road!"]],"people":[
     [YARD+Vector3(-7,0,-1),"Dock worker","My leg's stuck! It's fine! It is NOT fine!"],
     [YARD+Vector3(2,0,2),"Crane operator","I'm okay! I can see daylight! Tiny bit of daylight!"],
     [YARD+Vector3(9,0,-2),"Foreman","Get the others first!"]]},
   {"do":"boss","who":"Heavyweight","at":YARD,"half":Vector2(11.5,6.4),"hp":12,"page":"PICK ON SOMEBODY YOUR OWN WEIGHT","line":"You cleaned up my mess? Now I gotta make ANOTHER one.","tip":"Make him charge into the containers","phases":[
     [7,func(m):
       m.events.villain_say("Boys! Little help! I'm getting TIRED!")
       m.add_crew(["shield","kicker"])]]},
   {"do":"scene","leave":Q+Vector3(-4,.1,0),"shots":[
     S(Q,[Vector3(-1.6,1.7,3.4),Vector3(3.6,.7,0),Vector3(-.6,1.5,2.8),Vector3(4.0,.6,0)],[["HEAVYWEIGHT",Vector3(3.8,-1.0,0),Vector3(0,0,0),"Cower"],["YOU",Vector3(2.0,0,-.6),Vector3(4,0,0),"brace"]],[["CAP","THE EDGE OF THE DOCK."],["HEAVYWEIGHT","I can't swim."],["YOU","You WHAT?"],["HEAVYWEIGHT","I sink! It's in the NAME!"]],{"hour":17.8})]},
   {"do":"choice","who":"HEAVYWEIGHT","text":"Kid. Please. My hands are slipping.","options":[
     ["Pull him up",func(m):m.flag("heavy","friend");leave_town("Heavyweight");m.radio([["Heavyweight","You weigh, what, one-sixty? How did you... Thank you. I mean it."],["Heavyweight","He's got something planned. All over town. Same night. Watch the sky."]])],
     ["Call the coast guard",func(m):m.flag("heavy","booked");leave_town("Heavyweight");fans(350);m.radio([["Jordan","Coast guard's got him. They needed two boats."]])]]},
   {"do":"scene","when":func(m):return f("band")=="lost","shots":[
     S(ROOF,[Vector3(3.2,1.5,2.6),Vector3(0,1.3,0),Vector3(2.8,1.5,2.3),Vector3(0,1.3,0)],[["RUBBERBAND",Vector3(-.4,0,0),Vector3(4,0,1.6),"Idle"],["THE DIRECTOR",Vector3(1.4,0,-.6),Vector3(-.4,0,0),"HatTip"]],[["CAP","THAT NIGHT"],["RUBBERBAND","How much bigger is the part?"],["THE DIRECTOR","My dear boy. You will be STRETCHED."]],{"hour":22,"key":[Vector3(1,2.4,2),"ff6a7a",1.6]})]},
   {"do":"call","run":func(m):if f("band")=="lost":leave_town("Rubberband")},
   {"do":"scene","leave":Vector3(76,.1,-6),"shots":[
     S(Vector3(84,0,-6),[Vector3(2.0,1.6,2.8),Vector3(0,1.4,0),Vector3(1.6,1.6,2.4),Vector3(0,1.45,0)],[["GOLD STANDARD",Vector3(-.9,0,0),Vector3(1,0,.2),"Idle"],["YOU",Vector3(.9,0,.1),Vector3(-1,0,0),"slump"]],[["GOLD STANDARD","No cameras. I just... how do you do it?"],["YOU","Do what?"],["GOLD STANDARD","They like you when you're NOT smiling."]],{"hour":19.2})]},
   {"do":"choice","who":"GOLD STANDARD","text":"I've been number two for six years. I don't know who I am if I'm number three.","options":[
     ["\"You're a guy who can fly. Go help.\"",func(m):trust(1);m.radio([["Gold Standard","Huh. Nobody's put it that simply."]])],
     ["\"Get used to it.\"",func(m):trust(-2);m.radio([["Gold Standard","...Right. Thanks for the pep talk."],["Jordan","That sounded cold. Did you mean it cold?"]])]]}],
  "goals":[["Saved all three workers in time",func(c):return float(c.book.get("carry_time",999))<150],["The harbor crew never saw you",unseen],["Pulled Heavyweight up",func(c):return c.flags.get("heavy")=="friend"]]}

func quake(film,_dt,t):
 if t>.5 and film.shake<=0 and t<1.2:
  film.shake=1.2
  game.sfx.play("slam",.6)

# ---------- 7 ----------
func issue_7():
 var H=HALL+Vector3(0,1.2,-14)
 return {"number":7,"title":"Opening Night","color":"8a1f3a","at":Vector3(9.6,.05,-6),"hook":"Jordan isn't answering. Go home",
  "tease":"Tomorrow night. Whole city. You and me. ...Can we order food first?",
  "steps":[
   {"do":"scene","shots":[
     home([Vector3(-2.4,1.6,.8),Vector3(1.0,1.0,3.8),Vector3(-1.8,1.5,1.4),Vector3(1.2,1.0,3.9)],[["YOU",Vector3(-.4,0,2.8),Vector3(3,0,4),"slump"]],[["YOU","Jordan? You left the door open."],["YOU","...Jordan?"]],{"hour":20}),
     home([Vector3(.9,1.55,2.6),Vector3(-.3,1.45,2.9),Vector3(.7,1.55,2.7),Vector3(-.3,1.45,2.9)],[["YOU",Vector3(-.4,0,2.9),Vector3(2,0,2.7),"work"]],[["CAP","A SCRIPT ON THE DESK. FANCY PAPER."],["YOU","\"JORDAN, the best friend. Funny. Loyal.\""],["YOU","\"Exits in act two.\""]],{"cut":true,"fov":44,"hour":20}),
     home([Vector3(-.4,1.3,1.6),Vector3(-.4,1.5,2.9),Vector3(-.4,1.4,1.9),Vector3(-.4,1.55,2.9)],[["YOU",Vector3(-.4,0,2.9),Vector3(-.4,0,0),"fists"]],[["YOU","There's more. There's a page about ME."],["YOU","It's dated... the night of the accident."]],{"cut":true,"fov":44,"hour":20})]},
   {"do":"clues","set":"lab","suit":false,"line":"Remember that night","radio":[["You","I've walked through this night a hundred times. I never looked down."]],"spots":[
     [LAB+Vector3(-3.0,0,2.2),"Read the door log",[["You","My badge. 11:40. Then another one. 2:09 in the morning."],["You","\"GUEST. DRAMA DEPARTMENT.\""]]],
     [LAB+Vector3(2.2,0,-1.2),"Look at the bolts",[["You","These were loosened. Not worn out. Loosened."],["You","It was never an accident."]]],
     [LAB+Vector3(3.4,0,2.6),"Pick up the page",[["You","\"INTERIOR. LAB. NIGHT. The nobody falls.\""],["You","\"He gets up.\""]]]]},
   {"do":"scene","shots":[
     S(ROOF,[Vector3(2.4,.7,2.6),Vector3(0,1.4,0),Vector3(1.8,.8,2.1),Vector3(0,1.5,0)],[["YOU",V,Vector3(3,0,2),"fists"]],[["YOU","He wrote me."],["YOU","Fine. Let's see him write THIS."]],{"hour":21,"civ":false,"key":[Vector3(1.4,2.2,2),"ff6a7a",1.8]})]},
   {"do":"go","at":Vector3(76.5,0,-78),"r":5.0,"line":"Get to the Starlight Theater on The Strip","radio":[["You","Curtain guy. Nocturnal said he never works without a curtain. There's one theater left in this city."]]},
   {"do":"crew","hall":true,"at":HALL+Vector3(0,0,6),"line":"Reach Jordan without being seen","roster":["shooter","kicker","brawler","shield","shooter"],"beats":[[HALL+Vector3(-7,0,18),HALL+Vector3(-7,0,-4)],[HALL+Vector3(7,0,-4),HALL+Vector3(7,0,18)],[HALL+Vector3(-14,0,-4),HALL+Vector3(-14,0,14)],[HALL+Vector3(14,0,14),HALL+Vector3(14,0,-4)],[HALL+Vector3(-3,0,-5),HALL+Vector3(3,0,-5)]],"radio":[["You","Ushers with guns. Classy."],["You","Catwalks up top. Drop on them from there."]]},
   {"do":"scene","hall":true,"leave":HALL+Vector3(0,1.3,-10),"shots":[
     S(H,[Vector3(0,2.2,9),Vector3(0,1.6,-2),Vector3(0,1.9,6.5),Vector3(0,1.7,-2)],[["JORDAN",Vector3(-1.8,0,-2),Vector3(-1.8,0,6),"sit"],["THE DIRECTOR",Vector3(1.6,0,-2.4),Vector3(0,0,8),"Talk"]],[["THE DIRECTOR","And HERE he is! Right on cue. He always gets up."],["JORDAN","Hey, %NAME%. I found the theater guy."]],{"here":true,"enter":chair}),
     S(H,[Vector3(2.4,1.7,.2),Vector3(1.6,1.6,-2.4),Vector3(2.2,1.7,-.3),Vector3(1.6,1.65,-2.4)],[["THE DIRECTOR",Vector3(1.6,0,-2.4),Vector3(2,0,2),"Talk"],["JORDAN",Vector3(-1.8,0,-2),Vector3(-1.8,0,6),"sit"]],[["THE DIRECTOR","Every hero needs a reason. An accident. A loss. An act two."],["THE DIRECTOR","I gave you all of it. You are my best work."]],{"cut":true,"here":true,"fov":42,"enter":chair}),
     S(H,[Vector3(-.9,1.2,-.2),Vector3(-1.8,1.05,-2),Vector3(-1.1,1.2,-.5),Vector3(-1.8,1.05,-2)],[["THE DIRECTOR",Vector3(1.6,0,-2.4),Vector3(-2,0,-2),"Idle"],["JORDAN",Vector3(-1.8,0,-2),Vector3(0,0,2),"sit"]],[["JORDAN","Can I give a note?"],["JORDAN","I've been tied up here all day, so I read your script. Act three doesn't work."],["JORDAN","Also, your lighting board's password is \"password.\""]],{"cut":true,"here":true,"fov":42,"enter":chair}),
     S(H,[Vector3(4.4,1.6,2.0),Vector3(0,1.3,-2.2),Vector3(3.9,1.6,1.7),Vector3(0,1.3,-2.2)],[["THE DIRECTOR",Vector3(1.6,0,-2.4),Vector3(-2,0,-2),"Cower"],["JORDAN",Vector3(-1.8,0,-2),Vector3(2,0,-2),"sit"]],[["JORDAN","So I fixed your cues."],["THE DIRECTOR","You did WHAT to my..."]],{"cut":true,"here":true,"enter":chair,"tick":trapdoor})]},
   {"do":"crew","hall":true,"at":HALL+Vector3(0,1.25,-15),"line":"Hold the stage","roster":["bruiser","kicker","shield","jet","brawler"],"radio":[["Jordan","Understudies! Lots of them! I'm still tied up, no rush, take your time!"]]},
   {"do":"race","with":"Jordan","time":60.0,"line":"Get Jordan out of there","path":[Vector3(80,10,-78),Vector3(80,20,-62),Vector3(80,24,-44),Vector3(58,26,-42),Vector3(40,26,-30),Vector3(40,24,4),Vector3(40,24,36),Vector3(16,24,40),Vector3(0,24,28),Vector3(0,20,2)],"radio":[["Jordan","He rigged the building! Go go GO! Not that high! THAT'S SO HIGH!"],["Jordan","Is this what you do ALL DAY?! ...Okay, it's kind of amazing."]]},
   {"do":"scene","shots":[
     home([Vector3(-1.8,1.5,1.4),Vector3(.7,1.15,3.6),Vector3(-1.4,1.45,1.8),Vector3(.7,1.2,3.6)],[["JORDAN",Vector3(1.4,0,3.8),Vector3(-1,0,2.6),"slump"],["YOU",Vector3(-.1,0,3.2),Vector3(3,0,4),"slump"]],[["YOU","You could have gotten hurt."],["JORDAN","He offered me a part, you know. The one who betrays you. Big money."],["YOU","What did you say?"],["JORDAN","I said I already have a part."]],{"hour":23}),
     home([Vector3(.2,1.5,2.3),Vector3(1.4,1.35,3.8),Vector3(.4,1.5,2.6),Vector3(1.4,1.35,3.8)],[["JORDAN",Vector3(1.4,0,3.8),Vector3(-1,0,2.6),"alarm"]],[["JORDAN","Uh. He's on every screen in the city."],["THE DIRECTOR","Tomorrow night. One show only. \"NUMBER ONE.\""]],{"cut":true,"fov":44,"hour":23,"key":[Vector3(.7,1.5,2.9),"ff5a6a",1.0]})]}],
  "goals":[["Crossed the theater unseen",unseen],["Got Jordan home first try",clean],["Found out who wrote you",func(_c):return true]]}

func chair(film,A):
 var j=film.cast.get("JORDAN")
 if j==null:return
 film.prop(A+Vector3(-1.8,.48,-2.1),Vector3(.56,.07,.56),"6b4a35")
 film.prop(A+Vector3(-1.8,.95,-2.38),Vector3(.56,.9,.07),"6b4a35")
 j.get_parent().position.y=A.y-.38
 for y in [.62,.86]:film.prop(A+Vector3(-1.8,y,-2.04),Vector3(.62,.05,.5),"e6d5a8")

func trapdoor(film,dt,t):
 var v=film.cast.get("THE DIRECTOR")
 if v and t>2.4:
  if t-dt<=2.4:
   game.sfx.play("whoosh",.8)
   film.prop(v.position-Vector3(0,.885,0),Vector3(1.5,.02,1.3),"07070b")
  v.position.y-=dt*(t-2.4)*16

# ---------- 8 ----------
func issue_8():
 var T=Vector2(29.8,-101)
 var H=HALL+Vector3(0,1.2,-14)
 var D=["THE DIRECTOR",Vector3(1.4,0,-2.4),Vector3(0,0,8),"Talk"]
 return {"number":8,"title":"Number One","color":"d9a520","at":Vector3(20,.05,-86),"hook":"The Director is waiting on top of Kestrel Tower",
  "steps":[
   {"do":"scene","shots":[
     S(T,[Vector3(-1.2,1.5,4.2),Vector3(0,1.4,0),Vector3(-.8,1.5,3.4),Vector3(0,1.45,0)],[["THE DIRECTOR",Vector3(0,0,-1.1),Vector3(0,0,4),"Talk"],["YOU",Vector3(0,0,1.2),Vector3(0,0,-1),"fists"]],[["CAP","THE TOP OF KESTREL TOWER."],["THE DIRECTOR","Three disasters. Tonight. One hero saves them all."],["THE DIRECTOR","By midnight you are number one. They will build the STATUE."]],{"hour":19.0,"key":[Vector3(1.6,3.2,2.4),"ffd0a0",2.4]}),
     S(T,[Vector3(.8,1.6,-.4),Vector3(0,1.55,1.2),Vector3(.6,1.6,-.1),Vector3(0,1.55,1.2)],[["THE DIRECTOR",Vector3(0,0,-1.1),Vector3(0,0,4),"Idle"],["YOU",Vector3(0,0,1.2),Vector3(0,0,-1),"fists"]],[["YOU","And the people in them?"],["THE DIRECTOR","Extras."],["YOU","I've been twenty before. I was fine at twenty."]],{"cut":true,"fov":42,"hour":19.0,"key":[Vector3(1.4,2.6,-.6),"ffd0a0",2.2]}),
     S(T,[Vector3(.7,1.65,.7),Vector3(0,1.6,-1.1),Vector3(.5,1.65,.4),Vector3(0,1.6,-1.1)],[["THE DIRECTOR",Vector3(0,0,-1.1),Vector3(0,0,4),"HatTip"]],[["THE DIRECTOR","Then the show goes on without a lead. Places, everyone."]],{"cut":true,"fov":40,"hour":19.0,"key":[Vector3(1.2,2.6,1.2),"ffd0a0",2.2]})]},
   {"do":"scene","when":func(m):return friends().size()>0,"shots":func(m):return help_arrives()},
   {"do":"crew","when":func(m):return f("crashout")!="friend","at":Vector3(0,0,10),"line":"Stop the riot on Loop Street","roster":["bruiser","kicker","shield","brawler","shooter"],"radio":[["Jordan","Disaster one: staged riot, Loop Street. I wish Crashout was on our side right now."]]},
   {"do":"carry","when":func(m):return f("heavy")!="friend","under":true,"time":170.0,"to":Vector3(82,0,-1),"r":8.0,"line":"Dig the harbor crew out","radio":[["Jordan","Disaster two: the harbor stacks are coming down! We could have used somebody HEAVY."]],"people":[[YARD+Vector3(-6,0,1),"Dock worker","You again! Thank goodness!"],[YARD+Vector3(5,0,-1),"Night guard","I just STARTED here!"]]},
   {"do":"race","when":func(m):return f("band") not in ["steady"],"time":65.0,"line":"Reconnect the power line","path":[Vector3(40,24,-24),Vector3(40,26,10),Vector3(40,24,40),Vector3(12,22,40),Vector3(-18,22,40),Vector3(-40,24,28),Vector3(-40,26,-10),Vector3(-40,24,-44),Vector3(-14,22,-44),Vector3(0,24,-44)],"radio":[["Jordan","Disaster three: the power line's cut. Fly it across town before the hospital goes dark!"]]},
   {"do":"go","at":Vector3(76.5,0,-78),"r":5.0,"line":"The Starlight Theater. Finish it","radio":[["Jordan","All three handled. He's got nothing left but the stage. Go get him, %NAME%."]]},
   {"do":"scene","hall":true,"leave":HALL+Vector3(0,1.3,-10),"shots":func(m):
     return [S(H,[Vector3(0,1.4,8.5),Vector3(0,3.4,-4),Vector3(0,1.5,6.8),Vector3(0,3.2,-4)],[D,["YOU",Vector3(0,0,2.6),Vector3(0,0,-3),"fists"]],[["THE DIRECTOR","They FIXED it? Without a star?"],["YOU","Turns out nobody needed one."]],{"here":true}),
       S(H,[Vector3(3.2,1.6,1.8),Vector3(.4,1.5,-1.6),Vector3(2.8,1.6,1.4),Vector3(.4,1.5,-1.6)],[D,["GOLD STANDARD",Vector3(-1.0,0,-1.6),Vector3(0,0,6),"Idle"]],[["THE DIRECTOR","I still have one. Number two. He wants it so BADLY."],["GOLD STANDARD","I did everything right. Every smile. And they picked YOU."]],{"cut":true,"here":true}) if not partner() else
       S(H,[Vector3(-3.4,1.6,4.6),Vector3(-.4,1.4,2.4),Vector3(-3.0,1.6,4.2),Vector3(-.4,1.4,2.4)],[["YOU",Vector3(.4,0,2.6),Vector3(0,0,-3),"fists"],["GOLD STANDARD",Vector3(-1.2,0,2.3),Vector3(0,0,-3),"Idle"]],[["GOLD STANDARD","Number two, reporting to number whatever-you-are."],["YOU","You came."],["GOLD STANDARD","No cameras. I checked. It feels weird. I like it."]],{"cut":true,"here":true})]},
   {"do":"boss","hall":true,"when":func(m):return not partner(),"who":"GoldStandard","at":HALL+Vector3(0,1.2,-16),"half":Vector2(13,5.6),"hp":12,"page":"NUMBER TWO","line":"Six years. SIX YEARS!","tip":"Sidestep the lunge, then hit back"},
   {"do":"scene","hall":true,"when":func(m):return not partner(),"shots":[
     S(H,[Vector3(2.0,1.0,2.4),Vector3(0,.95,0),Vector3(1.6,1.0,2.0),Vector3(0,.95,0)],[["GOLD STANDARD",V,Vector3(2,0,2),"Cower"],["YOU",Vector3(1.4,0,.2),V,"slump"]],[["GOLD STANDARD","I flew right over her. That woman. I SAW her."],["GOLD STANDARD","I saw her and I looked at the camera."],["YOU","Then be somebody who looks down next time."]],{"here":true})]},
   {"do":"boss","hall":true,"who":"TheDirector","at":HALL+Vector3(0,1.2,-16),"half":Vector2(13,5.6),"hp":16,"page":"FINAL CURTAIN","line":"PLACES! Act three!","tip":"Counter his ink, or strike back","phases":[
     [12,func(m):
       m.events.villain_say("You want a crowd? Have a CROWD of me!")
       m.paper(4)],
     [8,func(m):
       m.events.villain_say("Understudies! Everybody! NOW!")
       m.add_crew(["shield","kicker","jet"] if partner() else ["shield","kicker","jet","brawler"])
       if partner():m.radio([["Gold Standard","I've got the ones with jetpacks!"]])],
     [4,func(m):
       m.events.villain_say("No. No no no. This isn't how it ENDS!")
       m.paper(6)]]},
   {"do":"scene","hall":true,"shots":[
     S(H,[Vector3(2.4,1.2,2.8),Vector3(0,1.0,0),Vector3(1.9,1.2,2.3),Vector3(0,1.0,0)],[["THE DIRECTOR",V,Vector3(2,0,2),"Cower"],["YOU",Vector3(1.6,0,.3),V,"fists"]],[["THE DIRECTOR","It would have been so beautiful."],["YOU","Nobody asked you to write it."],["THE DIRECTOR","The board still works, you know. One switch. Any name. Any number."]],{"here":true}),
     S(H,[Vector3(0,2.0,4.5),Vector3(0,7.2,-9),Vector3(0,2.0,3.2),Vector3(0,7.6,-9)],[["YOU",Vector3(0,0,1),Vector3(0,0,-6),"slump"]],[["CAP","THE LIST."],["JORDAN","I've got the controls. It's up to you."]],{"cut":true,"here":true,"fov":60})]},
   {"do":"choice","hall":true,"who":"JORDAN","text":"I can put you at number one. Right now, forever. Or I can pull the plug on the whole thing. Your call, %NAME%.","options":[
     ["Pull the plug",func(m):
       m.flag("ending","unplugged")
       if game.campaign.hall:game.campaign.hall.write_list(true)
       game.sfx.play("boom",.7)],
     ["Number one",func(m):
       m.flag("ending","top")
       game.sfx.play("success",.8)]]},
   {"do":"scene","shots":func(_m):return finale()}],
  "goals":[["Made friends who showed up",func(_c):return friends().size()>=2],["Gold Standard found himself",func(_c):return partner()],["No second takes",clean]]}

func friends():
 var out=[]
 if f("crashout")=="friend":out.append("CRASHOUT")
 if f("heavy")=="friend":out.append("HEAVYWEIGHT")
 if f("band")=="steady":out.append("RUBBERBAND")
 if f("copycat")=="friend":out.append("COPYCAT")
 return out

# Everybody you were kind to picks up a piece of the disaster.
func help_arrives():
 var film=game.cutscene
 var crew=friends()
 var out=[S(ROOF,[Vector3(2.2,1.4,2.6),Vector3(0,1.5,0),Vector3(1.8,1.4,2.2),Vector3(0,1.5,0)],[["YOU",V,Vector3(3,0,2),"alarm"]],[["JORDAN","Three disasters at once! You can't be in three places!"],["YOU","I don't have to be."]],{"hour":20.5})]
 var words={"CRASHOUT":"Riot's over! I am HELPING! ANGRILY!","HEAVYWEIGHT":"Got the stacks. Huh. Light.","RUBBERBAND":"I've got the power line! Both ends! Somebody FILM this!","COPYCAT":"This way, folks! Walk, don't run! I have CARDS!"}
 var places={"CRASHOUT":Vector3(0,0,0),"HEAVYWEIGHT":YARD,"RUBBERBAND":Vector3(-19,0,22),"COPYCAT":CITY_HALL+Vector3(-.6,0,-1.2)}
 for who in crew:
  var at=places[who] if who!="RUBBERBAND" else Vector2(-19,22)
  out.append(S(at,[Vector3(1.7,1.1,2.6),Vector3(0,1.4,0),Vector3(1.3,1.1,2.1),Vector3(0,1.45,0)],[[who,V,Vector3(2,0,3),"Cheer"]],[[who,words[who]]],{"cut":true,"fov":52,"hour":20.5}))
 return out

func finale():
 if f("ending")=="top":return [
   S(CITY_HALL,[Vector3(5.4,3.6,6.0),Vector3(0,2.0,-2),Vector3(4.2,3.0,5.0),Vector3(0,2.2,-2)],[["YOU",Vector3(0,1.0,-2.4),Vector3(0,1,5),"fists"],["REPORTER",Vector3(-1.6,0,.2),Vector3(0,0,-3),"Phone"],["FAN ONE",Vector3(1.6,0,.4),Vector3(0,0,-3),"Cheer"],["FAN TWO",Vector3(2.9,0,-.4),Vector3(0,0,-3),"Cheer"],["KID",Vector3(-.4,0,.5),Vector3(0,0,-3),"Cheer"]],[["CAP","NUMBER ONE."],["REPORTER","Westbrook's favorite! How does it feel?"]],{"hour":12}),
   S(ROOF,[Vector3(4.2,1.7,3.4),Vector3(0,1.2,0),Vector3(5.2,2.2,4.2),Vector3(0,1.2,0)],[["YOU",V,Vector3(5,0,-2),"slump"]],[["CAP","IT FEELS HIGH UP."],["JORDAN","Hey, number one. You coming home? I made noodles."],["YOU","In a minute."],["CAP","SOMEWHERE BELOW, SOMEBODY IS STARTING AT TWENTY."]],{"hour":19.4})]
 return [
  S(ROOF,[Vector3(2.0,1.3,2.2),Vector3(0,1.45,0),Vector3(1.6,1.35,1.8),Vector3(0,1.5,0)],[["YOU",V,Vector3(3,0,2),"slump"]],[["CAP","THE LIST WENT DARK AT 11:58."],["CAP","NOBODY'S PHONE BUZZED. PEOPLE LOOKED UP."]],{"hour":23.8}),
  S(Vector3(-8,0,73),[Vector3(.3,1.0,3.2),Vector3(0,1.05,0),Vector3(.2,1.0,2.5),Vector3(0,1.05,0)],[["YOU",Vector3(-.7,0,-.2),Vector3(1,0,.8),"slump"],["KID",Vector3(.7,0,.2),Vector3(-1,0,.4),"Talk"]],[["CAP","THE NEXT MORNING"],["KID","So what number are you now?"],["YOU","There aren't any numbers."],["KID","Okay. Then you're just mine."]],{"hour":8.5}),
  S(ROOF,[Vector3(.2,1.35,3.0),Vector3(-.2,1.4,0),Vector3(-.4,2.2,5.4),Vector3(-.2,1.6,0)],[["YOU",Vector3(.6,0,.2),Vector3(1.6,0,5),"fists"],["DAYBREAK",Vector3(-1.0,0,-.2),Vector3(1.4,0,2),"Idle"]],[["DAYBREAK","How's it feel? Being nobody again."],["YOU","I'm not nobody."],["YOU","I'm just another hero."]],{"hour":18.9})]

func credits():
 leave_town("TheDirector")
 game.city.data.learned.erase("TheDirector")
 var far=S(V,[Vector3(6,31,58),Vector3(-4,20,0),Vector3(1,40,40),Vector3(0,26,-20)],[],[["CAP","JUST ANOTHER HERO"],["CAP","MADE BY GABRIEL, WITH CLAUDE."],["CAP","THANK YOU FOR PLAYING. WESTBROOK STILL NEEDS YOU."]],{"hour":19.0,"len":11.0})
 game.cutscene.roll([far],func():
  game.subtitle("Jordan","So... now what? I mean, there's still a robbery on Loop Street.",5.0,3)
  game.save())
