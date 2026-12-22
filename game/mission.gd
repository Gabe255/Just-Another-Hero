extends "res://job.gd"
## Plays one story issue: a list of steps, each a different kind of work. See issues.gd for the stories.
## scene, go, clues, tail, race, crew, carry, choice, boss, call. Every step is a checkpoint.
const TITLE="Story issue"
const ALERT="STORY   /   Turn the page."
const SHORT="story mission"
const DONE=""
const PAGE=""
const COLOR="ffd23c"
var campaign
var info
var i=-1
var step={}
var props=[]
var spots=[]
var talk=[] # radio lines waiting: [delay, who, text]
var home_at=Vector3.ZERO
var actor
var leg=0
var heat=0.0
var rings=[]
var rival
var rival_at=0.0
var faller
var fallen_by=-1.0
var load_n # the person being carried
var ending=0.0
var decoys=[]
var lab=false
var phase=0
var lamps=[]

var last_hp=100
func begin():
 campaign=game.campaign
 hero.recovered.connect(func():retry("Again, from the top of the page."))
 info=campaign.current()
 events.reported=true
 i=int(campaign.book.get("step",0))-1
 advance()

func stat(k,by=1):campaign.book[k]=int(campaign.book.get(k,0))+by
func flag(k,v=null):
 if v!=null:campaign.flags[k]=v
 return campaign.flags.get(k)

func radio(lines):
 var wait=0.0
 for l in lines:
  talk.append([clock+wait+.25,l[0],l[1]])
  wait+=clampf(l[1].length()*.062,2.2,5.6)

func ground(p):return game.cutscene.roof(p.x,p.y) if p is Vector2 else p

func floor_at(p):
 var hit=hero.ray(Vector3(p.x,p.y+2.5,p.z),Vector3(p.x,-3,p.z))
 return hit.position if hit else p

func prop_box(p,size,color,glowing=false,solid=false):
 var n=game.block.box(self,p,size,color,solid)
 if glowing:n.material_override=game.smash.paint(color,true)
 props.append(n)
 return n

func leave_lab():
 if not lab:return
 lab=false
 game.cutscene.outdoors()
 game.cutscene.set_root.queue_free()
 game.cutscene.set_root=null
 hero.bounds=Vector3.ZERO
 hero.change_outfit(false)
 hero.position=Vector3(9.6,.1,-6)
 hero.reset_physics_interpolation()

func tidy():
 for n in props+rings+decoys:if is_instance_valid(n):n.queue_free()
 leave_lab()
 props=[]
 rings=[]
 decoys=[]
 spots=[]
 lamps=[]
 talk=[]
 rival=null
 faller=null
 fallen_by=-1.0
 load_n=null
 actor=null
 leg=0
 heat=0.0
 ending=0.0
 phase=0
 if muscles:
  events.nodes.erase(muscles)
  muscles.queue_free()
 muscles=null
 events.gang=null
 if events.villain:
  events.nodes.erase(events.villain)
  events.villain.queue_free()
 events.villain=null
 events.arena={}
 hero.release()
 hero.cradle=false
 hero.carrying=false

func advance():
 tidy()
 i+=1
 campaign.book.step=i
 if i>=info.steps.size():
  campaign.complete()
  return
 step=info.steps[i]
 if step.has("when") and not step.when.call(self):
  advance()
  return
 clock=0.0
 home_at=hero.position
 campaign.checkpoint()
 radio(step.get("radio",[]))
 if hero.civilian and step.do in ["crew","boss","race","chase"]:hero.change_outfit(false)
 call("do_"+step.do)

# Knocked out or spotted: same page again.
func retry(why):
 stat("downs")
 i-=1
 hero.position=home_at
 hero.velocity=Vector3.ZERO
 hero.hp=100
 game.notify(why)
 advance()

func work(dt):
 if hero.hp<last_hp:stat("hits")
 last_hp=hero.hp
 for l in talk:
  if clock>=l[0]:
   game.subtitle(l[1],l[2].replace("%NAME%",game.called()),clampf(l[2].length()*.062,2.2,5.6),3)
   talk.erase(l)
   break
 if ending>0:
  ending-=dt
  if ending<=0:advance()
  return
 if has_method("tick_"+step.do):call("tick_"+step.do,dt)

func over(wait=1.2):if ending<=0:ending=wait

func aim_at():
 var p=step.get("at",Vector3.ZERO)
 return ground(p)

# ---------- scene ----------
func do_scene():
 var list=step.shots.call(self) if step.shots is Callable else step.shots
 game.cutscene.roll(list,func():
  if step.has("leave"):hero.position=step.leave
  advance())

# ---------- go ----------
func do_go():pass
func tick_go(_dt):
 var gap=hero.position-aim_at()
 if step.get("flat",false):gap.y=0
 if gap.length()<step.get("r",5.0) and (not step.get("land",false) or hero.is_on_floor()):advance()

# ---------- call: anything special, one line ----------
func do_call():
 step.run.call(self)
 over(step.get("wait",.05))

# ---------- choice ----------
func do_choice():
 clock=0.0
 var opts=step.options.map(func(o):return o[0])
 game.skin="talk"
 game.dialog(step.who,[step.who+": "+step.text.replace("%NAME%",game.called())],opts,func(k,_a):
  game.menu("")
  step.options[clampi(k,0,opts.size()-1)][1].call(self)
  over(.6))

func tick_choice(_dt): # backed out of the question: it is still a question
 if game.page=="" and clock>.4:do_choice()

# ---------- clues ----------
# spots: [where, prompt, [[who, line]...], prop color]
func do_clues():
 if step.get("set","")=="lab":
  lab=true
  game.cutscene.build_lab()
  game.cutscene.lab_walls()
  game.city.street(false)
  events.visible=true
  hero.change_outfit(true)
  hero.bounds=game.cutscene.LAB
  hero.position=game.cutscene.LAB+Vector3(0,.05,4.4)
  hero.velocity=Vector3.ZERO
  hero.reset_physics_interpolation()
 for s in step.spots:
  var at=floor_at(s[0])
  var n=Node3D.new()
  add_child(n)
  props.append(n)
  n.position=at
  var card=game.block.box(n,Vector3(0,.95,0),Vector3(.34,.44,.03),"fffaf0")
  card.material_override=game.smash.paint("fffaf0",true)
  var tag=game.block.box(n,Vector3(0,1.02,.02),Vector3(.22,.12,.02),s[3] if s.size()>3 else COLOR)
  tag.material_override=game.smash.paint(s[3] if s.size()>3 else COLOR,true)
  var ring=game.extras.hoop(Vector3(0,.06,0),Vector3(0,1,0),COLOR,.62)
  ring.reparent(n,false)
  spots.append({"at":at,"n":n,"prompt":s[1],"lines":s[2],"done":false})

func tick_clues(dt):
 for s in spots:if is_instance_valid(s.n) and not s.done:s.n.rotation.y+=dt*1.4
 if spots.all(func(s):return s.done) and talk.is_empty():over(1.6)

func spot_near():
 for s in spots:if not s.done and hero.position.distance_to(s.at)<2.6:return s
 return null

func read(s):
 s.done=true
 s.n.hide()
 game.sfx.play("success",1.2,-6)
 radio(s.lines)

# ---------- tail ----------
func do_tail():
 actor=person(960+i,step.get("name","Courier"),step.path[0])
 props.append(actor)
 actor.state="walk"
 actor.go(step.path.slice(1),step.get("pace",2.1))

func tick_tail(dt):
 var before=actor.position
 actor.tick(dt)
 var gap=hero.position-actor.position
 var near=gap.length()<7.0 and hero.position.y<5
 var seen=near or (gap.length()<18 and hero.position.y<4 and (-actor.global_basis.z).dot(gap.normalized())>.55 and hero.ray(actor.position+Vector3.UP*1.6,hero.position+Vector3.UP*1.3).is_empty())
 heat=clampf(heat+dt*(55.0 if seen and not hero.civilian else (30.0 if near else -16.0)),0,100)
 if gap.length()>62:heat+=dt*28
 if heat>=100:
  actor.say("Huh? ...Nope. NOPE.",2)
  retry("Spotted. Hang back, or watch from the roofs.")
  return
 if actor.position.distance_to(step.path[-1])<1.6 or (actor.state!="walk" and before.distance_to(actor.position)<.001 and clock>3):advance()

# ---------- chase: somebody runs, you catch them ----------
func do_chase():
 actor=NPC.new()
 add_child(actor)
 props.append(actor)
 actor.setup(955,step.who.capitalize(),-1,"res://assets/street_npcs/RobberTrack.glb")
 actor.said.connect(events.city.speak)
 preload("res://copycat.gd").dress(actor.visual,game)
 actor.position=step.path[0]
 for s in [[Vector3(0,.12,0),Vector3(.18,.06,.95),"35aaae"],[Vector3(0,.6,-.44),Vector3(.06,1.0,.06),"c9ced6"],[Vector3(0,1.08,-.44),Vector3(.5,.06,.06),"15171d"],[Vector3(0,.09,-.46),Vector3(.07,.18,.18),"15171d"],[Vector3(0,.09,.42),Vector3(.07,.18,.18),"15171d"]]:game.block.box(actor,s[0],s[1],s[2])
 actor.go(step.path.slice(1),step.pace)

func tick_chase(dt):
 actor.tick(dt)
 if fmod(clock,5)<dt and clock>2:actor.say(["I am also fast! Kind of!","You'll never take us alive! Me! Me alive!","Is this a CITY scooter?! It wants a CREDIT CARD!"][randi()%3],2.6)
 if hero.position.distance_to(actor.position)<2.3 and not hero.civilian:
  hero.fx.impact(actor.position+Vector3.UP,.7)
  actor.state="wait"
  home_at=actor.position
  over(.5)
 elif actor.state!="walk" or actor.position.distance_to(step.path[-1])<1.4:retry("He scootered away. Cut him off.")

# ---------- race ----------
func do_race():
 for k in step.path.size():
  var a=step.path[k]
  var b=step.path[mini(k+1,step.path.size()-1)]
  var ring=game.extras.hoop(a,b if k<step.path.size()-1 else a+(a-step.path[k-1]),step.get("color",COLOR),3.8)
  ring.reparent(self)
  rings.append(ring)
 light_rings()
 if step.has("with"):
  load_n=NPC.new()
  add_child(load_n)
  props.append(load_n)
  load_n.setup(7,step.with,0)
  load_n.said.connect(events.city.speak)
 if step.has("rival"):
  rival=events.AVATAR.new()
  add_child(rival)
  props.append(rival)
  rival.equip_npc(events.PARTNERS%step.rival)
  rival.player.play("Fly")
  rival.position=step.path[0]+Vector3(2,0,0)
  rival_at=-1.2 # a head start, because he is a gentleman (he is not)

func light_rings():
 for k in rings.size():rings[k].visible=k>=leg and k<leg+3

func tick_race(dt):
 if rival:
  rival_at+=dt*step.get("speed",17.0)
  var left=maxf(0,rival_at)
  for k in step.path.size()-1:
   var a=step.path[k]
   var b=step.path[k+1]
   var span=a.distance_to(b)
   if left<=span or k==step.path.size()-2:
    rival.position=a.lerp(b,minf(1,left/span))+Vector3(2.2,.4+sin(clock*3)*.3,0)
    rival.rotation=Vector3(-.5,atan2(a.x-b.x,a.z-b.z),0)
    break
   left-=span
  rival.idle(dt)
 if faller==null and step.has("trouble") and leg>=step.trouble.after:
  faller=person(955,step.trouble.name,ground(step.trouble.at))
  props.append(faller)
  faller.say(step.trouble.shout,5)
  fallen_by=clock+step.trouble.time
  radio(step.trouble.radio)
 if faller and load_n==null:
  faller.rotation.z=sin(clock*5)*.12
  if clock>fallen_by:
   faller.queue_free()
   props.erase(faller)
   faller=null
   fallen_by=INF
   step=step.duplicate()
   step.erase("trouble")
   radio([["Jordan","Fire crew got a net under her. She's okay. She asked who the guy flying away was."]])
 if load_n:
  events.cradle(load_n)
  if not step.has("with"):return
 if leg<rings.size() and hero.position.distance_to(rings[leg].position)<5.2:
  game.sfx.play("land",1.2+leg*.05,-4)
  leg+=1
  light_rings()
  if leg==rings.size():
   flag("won",rival==null or rival_at<length(step.path))
   over(.8)
   return
 if rival and rival_at>length(step.path)+40 and faller==null:
  flag("won",false)
  over(.8)
 if step.has("time") and clock>step.time:retry("Too slow. The page turns back.")

func length(path):
 var d=0.0
 for k in path.size()-1:d+=path[k].distance_to(path[k+1])
 return d

# ---------- crew: sneak past them, drop them quietly, or go loud ----------
func do_crew():
 muscle(aim_at(),step.roster,step.get("beats",[]))
 if step.has("tag"):
  muscles.thugs[0].n.id=step.tag
  muscles.thugs[0]["tag"]=step.tag

func tick_crew(dt):
 muscles.tick(dt)
 if muscles==null:return
 if not muscles.ghost and not has_meta("seen%d"%i) and step.has("beats"):
  set_meta("seen%d"%i,true)
  stat("seen")
 if events.stage==1:over(1.4)

# ---------- carry: people who cannot walk out on their own ----------
func do_carry():
 for k in step.people.size():
  var p=step.people[k]
  var at=ground(p[0])
  var n=person(970+k,p[1],at)
  props.append(n)
  n.say(p[2],5)
  var block_on=null
  if step.has("under"): # pinned: something heavy has to come off first
   block_on=prop_box(at+Vector3(0,1.3,-.9),Vector3(4.4,2.2,2.2),["b8433a","2f63b8","d99a2b"][k%3])
   for r in 9:for side in [-1,1]:game.block.box(block_on,Vector3(-1.9+r*.475,0,side*1.12),Vector3(.16,2.0,.06),["8f3029","23498c","b07a1c"][k%3])
   for e in [-1,1]:for y in [-1,1]:game.block.box(block_on,Vector3(e*2.16,y*1.06,0),Vector3(.14,.14,2.3),"2b2f3a")
   n.state="sit"
  if step.has("smoke"):for off in [Vector3(2,.2,1),Vector3(-2,.2,-2)]:props.append(smoke(self,at+off,20,.5,2.2))
  spots.append({"at":at,"n":n,"done":false,"lid":block_on})

func tick_carry(dt):
 for s in spots:
  if s.n!=load_n:s.n.tick(dt)
 if load_n:
  events.cradle(load_n)
 if step.has("time") and clock>step.time:retry("Too slow. Try that again.")

func carry_target():
 for s in spots:if not s.done and s.n!=load_n and hero.position.distance_to(s.n.position)<3.0:return s
 return null

# ---------- boss ----------
# who, at, half (arena), hp, tip, phases: [[hp left, callable]]
func do_boss():
 events.arena={"at":aim_at(),"half":step.half}
 events.bring_villain(step.who,step.get("hp",10))
 if step.has("line"):events.villain_say(step.line)
 for k in step.get("lamps",[]):lamps.append(street_light(k))

func tick_boss(dt):
 if events.villain==null:return
 for l in lamps:
  l.t=maxf(0,l.t-dt)
  l.glow.visible=l.t>0
 if not lamps.is_empty():
  var seen=in_light(events.villain.position)
  events.villain.visible=seen or fmod(clock,2.6)<.16
  events.untouchable=not seen
 for d in decoys:
  if is_instance_valid(d):d.idle(dt)
 if muscles:muscles.tick(dt)
 events.tick_villain(dt)
 var phases=step.get("phases",[])
 if phase<phases.size() and events.villain and events.villain_hp<=phases[phase][0]:
  phase+=1
  phases[phase-1][1].call(self)

func boss_down():
 events.untouchable=false
 if muscles and not muscles.standing().is_empty():
  for t in muscles.standing():muscles.hurt(t,99,(t.n.position-hero.position).normalized(),7.0)
 game.moments.print_page(step.get("page","CURTAIN"),info.title)
 over(2.6)

func add_crew(roster):
 if muscles:
  events.nodes.erase(muscles)
  muscles.queue_free()
 muscle(events.arena.at,roster)

func street_light(p):
 var pole=prop_box(p+Vector3.UP*2.6,Vector3(.18,5.2,.18),"1c2233",false,true)
 var head=prop_box(p+Vector3.UP*5.3,Vector3(.9,.24,.9),"fff2c8",true)
 var glow=MeshInstance3D.new()
 add_child(glow)
 props.append(glow)
 glow.mesh=CylinderMesh.new()
 glow.mesh.top_radius=.5
 glow.mesh.bottom_radius=6.5
 glow.mesh.height=5.2
 glow.mesh.cap_top=false
 glow.mesh.cap_bottom=false
 glow.position=p+Vector3.UP*2.6
 var m=StandardMaterial3D.new()
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.albedo_color=Color(1,.93,.68,.2)
 glow.material_override=m
 glow.hide()
 return {"at":p,"glow":glow,"head":head,"pole":pole,"t":0.0}

func in_light(p):
 for l in lamps:if l.t>0 and Vector2(p.x-l.at.x,p.z-l.at.z).length()<7.2:return true
 return false

# Paper copies of the boss. Hit the wrong one and it pops; the real one laughs and takes a shot.
func paper(count):
 for k in count:
  var d=events.AVATAR.new()
  add_child(d)
  d.equip_npc(events.PARTNERS%step.who)
  d.player.play("Idle")
  var a=TAU*k/count+.6
  d.position=events.arena.at+Vector3(cos(a)*events.arena.half.x*.7,.9,sin(a)*events.arena.half.y*.7)
  d.look_at(Vector3(events.arena.at.x,d.position.y,events.arena.at.z)+Vector3(.01,0,0))
  decoys.append(d)

func decoy_hit(kind):
 for d in decoys:
  if not is_instance_valid(d) or d.is_queued_for_deletion():continue
  var gap=d.position-hero.position-Vector3.UP
  var reach=3.0 if kind=="strike" else 18.0
  if gap.length()<reach and (gap.length()<2.4 or gap.normalized().dot(-hero.pivot.global_basis.z)>.95):
   hero.fx.impact(d.position,1.2)
   game.sfx.play("whoosh",1.4)
   decoys.erase(d)
   d.queue_free()
   return true
 return false

# ---------- what the event system asks ----------
func hit(kind):
 if kind=="super":return false
 if step.do=="boss" and not lamps.is_empty() and events.villain and events.untouchable:
  for l in lamps:
   if (kind=="strike" and hero.position.distance_to(l.at)<3.2) or (kind=="blast" and aimed(l.at+Vector3.UP*2.5,20,.93)):
    power(l)
    return true
 if step.do=="boss" and decoy_hit(kind):return true
 if step.do=="tail" and hero.position.distance_to(actor.position)<20:
  heat=100
  return true
 return false

func power(l):
 l.t=9.0
 hero.fx.bolt(hero.visual.hand("R"),l.at+Vector3.UP*5.2,hero.origin==0)
 game.sfx.play("charge",1.3)

func use_prompt(_h):
 if hero.civilian and step.get("suit",step.do in ["crew","boss","race","chase"]):return ""
 match step.do:
  "clues":
   var s=spot_near()
   return s.prompt if s else ""
  "race":
   if step.has("with"):return ""
   if load_n:return "Set her down" if hero.is_on_floor() and hero.position.y<3 else ""
   if faller and hero.position.distance_to(faller.position)<3.2:return "Catch them"
  "carry":
   if load_n:return "Set them down" if hero.position.distance_to(step.to)<step.get("r",5.0) and hero.is_on_floor() else ""
   var c=carry_target()
   if c:return "Lift it off them" if c.lid else "Carry "+c.n.id
  "boss":
   for l in lamps:if l.t<=0 and hero.position.distance_to(l.at)<2.6:return "Power the light"
  "crew":return muscles.use_prompt() if muscles else ""
 return ""

func use(_h):
 match step.do:
  "clues":
   var s=spot_near()
   if s:read(s)
  "race":
   if load_n:
    events.put_down(load_n)
    load_n.position.y=hero.position.y
    load_n.say(step.trouble.thanks,4)
    load_n=null
    flag("won",false)
    flag("caught",true)
    over(2.0)
   else:
    load_n=faller
    hero.carrying=true
    hero.cradle=true
    game.moments.moment(faller.position,10.0,"side")
    faller.say("You came BACK?",3)
  "carry":
   if load_n:
    events.put_down(load_n)
    load_n.position=step.to+Vector3(randf_range(-2,2),0,randf_range(-2,2))
    load_n.say(["Thank you. Seriously.","I'm calling my mom.","You're the new one, right? You're GOOD."][randi()%3],3)
    for s in spots:if s.n==load_n:s.done=true
    load_n=null
    hero.carrying=false
    if spots.all(func(s):return s.done):
     campaign.book["carry_time"]=clock
     over(1.6)
    return
   var c=carry_target()
   if c==null:return
   if c.lid:
    toss(c.lid)
    c.lid=null
    c.n.say("I can feel my legs! Hi, legs!",3)
   else:
    load_n=c.n
    hero.carrying=true
  "boss":
   for l in lamps:if l.t<=0 and hero.position.distance_to(l.at)<2.6:
    power(l)
    return
  "crew":muscles.use()

func toss(n):
 var way=(n.position-hero.position)
 way.y=0
 way=way.normalized() if way.length()>.2 else Vector3.FORWARD
 hero.shake=.8
 game.sfx.play("heavy",.7)
 hero.fx.impact(n.position,2.0)
 var tw=create_tween()
 tw.tween_property(n,"position",n.position+way*5+Vector3.UP*1.2,.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
 tw.tween_property(n,"position",n.position+way*7-Vector3.UP*.2,.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
 tw.tween_callback(func():
  game.sfx.play("slam",.8)
  hero.shake=.6)

func busy():return load_n!=null or super()

func marker():
 match step.do:
  "clues":
   for s in spots:if not s.done:return s.at+Vector3.UP*1.9
  "tail","chase":return actor.position+Vector3.UP*2.4
  "race":
   if load_n and not step.has("with"):return Vector3(hero.position.x,0,hero.position.z)
   return rings[mini(leg,rings.size()-1)].position if not rings.is_empty() else hero.position
  "carry":
   if load_n:return step.to+Vector3.UP*2
   for s in spots:if not s.done:return s.n.position+Vector3.UP*2.4
  "crew":
   if muscles and muscles.quiet:return muscles.center+Vector3.UP*7
   var m=crew_marker()
   if m!=null:return m
  "boss":
   if events.villain:
    if events.untouchable:
     for l in lamps:if l.t<=0:return l.at+Vector3.UP*5.6
    return events.villain.position+Vector3.UP*1.6
 return aim_at()+Vector3.UP*2 if step.has("at") else hero.position+Vector3.UP*40

func objective():
 if hero.civilian and step.get("suit",step.do in ["crew","boss","race","chase"]):return "Suit up at the booth"
 if ending>0:return ""
 var line=step.get("line","")
 match step.do:
  "clues":return "%s   /   %d of %d"%[line,spots.filter(func(s):return s.done).size(),spots.size()]
  "tail":return line+"   /   "+(["unnoticed","looking around","about to turn"][clampi(int(heat/34),0,2)] if heat>4 or hero.position.distance_to(actor.position)<50 else "too far")
  "race":
   if load_n and not step.has("with"):return "Get her down safe"
   var mine=(length(step.path.slice(0,leg+1)) if leg>0 else 0.0)
   return line+("   /   Ring %d of %d"%[mini(leg+1,rings.size()),rings.size()])+(("   /   "+("AHEAD" if mine>=rival_at-12 else "BEHIND")) if rival else "")
  "carry":return ("Carry them to safety" if load_n else line)+"   /   %d of %d"%[spots.filter(func(s):return s.done).size(),spots.size()]
  "crew":return line+"   /   %d left"%(muscles.standing().size() if muscles else 0)
  "boss":return ("Light a street lamp under them" if events.untouchable else ("Stunned! Hit now" if events.villain_mode=="down" else step.get("tip",line)))
 return line

func danger():
 if step.get("do","")=="boss" and events.villain:return [events.villain.position,9.0]
 return super()
func win():return ""
