extends "res://job.gd"
## Apartment fire. Knock the flames down with a blast, fly each neighbor to the street, then go back for the cat.
const TITLE="Loop St. apartment fire"
const ALERT="FIRE   /   Loop St. apartments. Three people trapped. Possibly a cat."
const SHORT="apartment fire"
const DONE="EVERYONE OUT!"
const PAGE="AND THE CAT"
const WALL=11.1
const LEDGES=[[Vector3(WALL,6.6,-13.2),"Mrs. Alvarez"],[Vector3(WALL,10.6,-7.2),"Theo from 5C"],[Vector3(WALL,14.8,-12.6),"Night-shift Nick"],[Vector3(WALL,18.2,-8.4),"Beans"]]
const LIMIT=130.0
var spots=[] # {at, name, who, heat, flames, state} state: trapped, held, safe
var held=null
var fires=[]
var glow

func begin():
 var b=events.city.block
 for i in LEDGES.size():
  var at=LEDGES[i][0]
  var cat=LEDGES[i][1]=="Beans"
  b.box(self,at+Vector3(-.15,-.08,0),Vector3(1.5,.14,2.4),"5a3232")
  b.box(self,at+Vector3(-.86,.45,0),Vector3(.05,.06,2.4),"13203a")
  for z in [-1.15,-.4,.4,1.15]:b.box(self,at+Vector3(-.86,.2,z),Vector3(.04,.5,.04),"13203a")
  b.box(self,at+Vector3(.42,1.15,0),Vector3(.2,2.1,1.5),"ff9a3c").material_override=game.smash.paint("ffb04a",true)
  var s={"at":at,"name":LEDGES[i][1],"heat":2 if not cat else 3,"flames":[],"state":"trapped","who":null}
  if cat:
   s.who=MeshInstance3D.new()
   add_child(s.who)
   s.who.mesh=beans()
   s.who.material_override=b.borough.enamel()
   s.who.position=at
   s.who.rotation.y=-PI/2
  else:
   s.who=person(960+i,s.name,at)
   s.who.focus=Vector3(0,1,at.z)
  for z in [-.75,.7]:
   var f=part("Flame")
   f.position=at+Vector3(-.45,0,z)
   f.rotation.y=PI/2
   s.flames.append(f)
   fires.append(f)
  spots.append(s)
 # Fire in the windows around them, for show.
 for p in [Vector3(WALL+.1,8.8,-10.4),Vector3(WALL+.1,13.0,-9.8),Vector3(WALL+.1,17,-11.2),Vector3(WALL+.1,5.2,-9.6)]:
  var f=part("Flame")
  f.position=p
  f.rotation.y=PI/2
  fires.append(f)
 smoke(self,Vector3(WALL-.4,19,-10),46,.17,2.4)
 smoke(self,Vector3(WALL-.4,11,-10),24,.2,1.6)
 if not game.lite():
  glow=OmniLight3D.new()
  add_child(glow)
  glow.position=Vector3(WALL-2.5,11,-10)
  glow.omni_range=15
  glow.light_color=Color("ff8a3a")
 spots[0].who.say("Up here! UP HERE!",4)

static func beans():
 var fur="f0a04a"
 return preload("res://smash.gd").forge([["box",Vector3(.2,.2,.44),Vector3(0,.26,0),fur],["box",Vector3(.24,.22,.2),Vector3(0,.42,-.26),fur],["box",Vector3(.06,.09,.05),Vector3(-.08,.56,-.25),fur],["box",Vector3(.06,.09,.05),Vector3(.08,.56,-.25),fur],["box",Vector3(.05,.3,.05),Vector3(0,.46,.24),"c97a30"],["box",Vector3(.05,.17,.05),Vector3(-.07,.08,-.15),"fff1cf"],["box",Vector3(.05,.17,.05),Vector3(.07,.08,-.15),"fff1cf"],["box",Vector3(.05,.17,.05),Vector3(-.07,.08,.16),fur],["box",Vector3(.05,.17,.05),Vector3(.07,.08,.16),fur],["box",Vector3(.04,.04,.02),Vector3(-.06,.45,-.37),"13203a"],["box",Vector3(.04,.04,.02),Vector3(.06,.45,-.37),"13203a"]])

func left():return spots.filter(func(s):return s.state!="safe").size()

func work(dt):
 for i in fires.size():
  if is_instance_valid(fires[i]):fires[i].scale=Vector3(1+.1*sin(clock*9+i),1+.22*sin(clock*13+i*2.1),1)*1.15
 if glow:glow.light_energy=2.2+.5*sin(clock*11)
 for s in spots:
  if s.who is NPC:s.who.tick(dt)
  if s.state=="trapped" and s.name!="Beans" and fmod(clock+spots.find(s)*3,9)<dt:s.who.say(["It's getting hot out here!","Please hurry!","The stairs are gone!"][randi()%3],2.6)
 if held:
  if held.name!="Beans":events.cradle(held.who)
  else:
   hero.cradle=true
   held.who.position=hero.position+Vector3.UP*1.08-hero.visual.global_basis.z*.36
   held.who.rotation.y=hero.visual.rotation.y+PI/2
  if hero.is_on_floor() and hero.position.y<1:set_down()
 if clock>LIMIT:events.finish("fail","The ladder truck got the last ones out. Everybody made it.")

# Any blast at the right window beats the flames back.
func hit(kind):
 if kind!="blast":return false
 for s in spots:
  if s.state!="trapped" or s.heat<=0 or not aimed(s.at+Vector3.UP*.8,20,.93):continue
  hero.fx.bolt(hero.visual.hand("R"),s.at+Vector3(-.4,.8,0),hero.origin==0)
  hero.fx.impact(s.at+Vector3(-.4,.8,0),1.6)
  cool_down(s)
  return true
 return false

func cool_down(s):
 s.heat-=1
 game.sfx.play("spray",1.4,-6)
 if s.heat<=0:
  for x in s.flames:x.hide()
  if s.name!="Beans":s.who.say("The fire's down! Come get me!",3)
 elif s.heat<s.flames.size():s.flames[s.heat].hide()

func reachable():
 if held:return null
 for s in spots:
  if s.state=="trapped" and s.heat<=0 and hero.position.distance_to(s.at)<2.9:return s
 return null

func use_prompt(h):
 if h.civilian:return ""
 var s=reachable()
 return "Grab "+s.name if s else ""

func use(_h):
 var s=reachable()
 if s==null:return
 held=s
 s.state="held"
 hero.carrying=true
 game.sfx.play("dash",.8)
 if s.name!="Beans":s.who.say(["Don't look down, don't look down...","Okay. Okay! We're flying. Okay.","I left the stove on. I think that was me."][spots.find(s)],3)
 else:game.notify("Beans is judging you.")

func set_down():
 var s=held
 held=null
 s.state="safe"
 hero.carrying=false
 if s.name!="Beans":events.put_down(s.who)
 else:
  hero.cradle=false
  s.who.position=hero.position+hero.visual.global_basis.x*1.1
  s.who.position.y=0
 game.charge(12)
 game.sfx.play("success",1.2,-4)
 game.moments.moment(hero.position+Vector3.UP,7.0+spots.find(s),"face")
 if s.name=="Mrs. Alvarez":s.who.say("Beans! My cat is still up there!",4)
 elif s.name!="Beans":s.who.say("Thank you. Oh, solid ground. Thank you.",3)
 if left()==0:
  done=2.8
  for f in fires:f.hide()
  if glow:glow.hide()
  spots[0].who.say("BEANS! Oh, who's a brave boy!",3)

func busy():return held!=null
func win():return "Three neighbors and one very calm cat, all safe."
func marker():
 if held:return Vector3(8.6,1.5,-10)
 for s in spots:if s.state=="trapped":return s.at+Vector3(-.4,2.4,0)
 return Vector3(8,2,-10)
func objective():
 if hero.civilian:return "Suit up at the booth"
 if held:return "Set %s down on the street"%("Beans" if held.name=="Beans" else "them")
 for s in spots:
  if s.state=="trapped":return ("Blast the flames by %s"%s.name if s.heat>0 else "Grab %s"%s.name)+"   /   %d left"%left()
 return "Everyone's out"
