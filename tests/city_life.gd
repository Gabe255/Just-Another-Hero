extends SceneTree
## Weather, big calls, hideouts, selfies, murals and the wanted level.
var g
var c
var h
var ev
var failed=0

func _initialize():call_deferred("run")
func check(ok,name):
 if ok:print("PASS ",name)
 else:
  failed+=1
  print("FAIL ",name)
func wait(k):
 for i in k:await physics_frame
# Finishers slow time down in real seconds, so wait for the thing itself.
func until(test,limit=4000):
 for i in limit:
  if test.call():return true
  await physics_frame
 return false
func put(p):
 h.position=p
 h.velocity=Vector3.ZERO
 h.reset_physics_interpolation()
# Play until the current call is over.
func ends(kind,limit=700):
 for i in limit:
  h.hp=100
  if ev.active!=kind:break
  if ev.gang and not ev.gang.quiet and i%6==0 and not ev.gang.standing().is_empty():ev.gang.hurt(ev.gang.standing()[0],30,Vector3.RIGHT,true)
  await physics_frame
 return ev.last_kind==kind and ev.last_result=="success"

func run():
 g=load("res://patrol.tscn").instantiate()
 g.profile.path="user://city-life-%d.json"%Time.get_ticks_usec()
 root.add_child(g)
 g.start(0)
 g.tutorial.hide()
 g.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
 await wait(60)
 if g.page!="":g.menu("")
 c=g.city
 h=g.hero
 ev=c.events
 ev.cool=9999
 # Weather.
 var seen={}
 for d in range(1,30):
  for hour in range(0,24,4):seen[g.weather.forecast(d,hour)]=true
 check(seen.size()==5,"every kind of weather turns up in a month")
 check(g.weather.forecast(1,18)=="clear" and g.weather.forecast(1,21)=="storm","first evening is clear, first night storms")
 g.weather.force="storm"
 g.super_meter=0
 put(Vector3(0,26,0))
 h.flying=true
 for i in 200:
  h.velocity=Vector3.ZERO
  h.position=Vector3(0,26,0)
  await physics_frame
 check(g.weather.wet>.2 and g.weather.drops.visible,"rain falls outside")
 check(g.super_meter>5,"a storm charges the powered hero")
 g.weather.force="snow"
 await wait(20)
 check(g.weather.men.size()==6,"snowmen on a snow day")
 g.weather.force="clear"
 await wait(2)
 check(g.weather.men.is_empty(),"snowmen melt")
 h.flying=false
 # Neighborhood murals.
 g.block.districts.zone(Vector3.ZERO)
 put(Vector3(0,.1,0))
 for i in 3:g.life.good_deed()
 check(g.life.walls.has("WESTBROOK"),"three good deeds earn a mural")
 for z in g.life.WALLS:g.life.paint_wall(z)
 check(g.life.walls.size()==g.life.WALLS.size(),"every neighborhood has a wall for one")
 # Selfie.
 var fan
 for n in c.crowd:if n.traits=="fan" and not n.has_meta("district_route"):fan=n
 fan.state="wait"
 fan.timer=99.0
 put(fan.position+Vector3(-signf(fan.position.x)*1.3,.05,0))
 await wait(12)
 check(g.life.prompt().begins_with("Selfie"),"fans offer a selfie")
 g.life.use()
 await wait(40)
 check(int(c.data.fans)>=25 and g.life.card.visible and g.life.prompt()=="","selfie taken once, then a rest")
 # Big calls, start to finish.
 put(Vector3(4,.1,24))
 ev.open("parade")
 await wait(3)
 h.flying=true
 put(ev.job.hook()-Vector3.UP*2.4)
 check(ev.use_prompt(h)=="Grab the rope","parade: rope in reach")
 ev.use(h)
 for i in 300:
  if ev.job.stage==2:break
  h.velocity=(ev.job.HOOK-h.position).limit_length(10)+Vector3.DOWN*4
  await physics_frame
 check(ev.job.stage==2,"parade: balloon hauled back down")
 h.flying=false
 check(await ends("parade"),"parade saved")
 c.data.clock=1320
 ev.open("blackout")
 await wait(3)
 check(g.block.borough.night<.05,"blackout darkens the windows at night")
 for p in ev.job.BOXES:
  put(p+Vector3(-signf(p.x)*1.5,.1,0))
  await wait(2)
  if ev.use_prompt(h)=="Reset the breaker":ev.use(h)
 check(ev.job.lit==3 and g.block.borough.power==1.0,"three breakers bring the lights back")
 check(await ends("blackout"),"blackout ends when the crew is down")
 c.data.clock=1050
 ev.open("standoff")
 await wait(2)
 var at=ev.job.AT
 put(at+Vector3(-3.4,.1,0))
 await wait(30)
 check(ev.job.sees() and ev.use_prompt(h).begins_with("Talk"),"standoff: he watches you, you can talk")
 for pick in [0,0,0]:
  ev.use(h)
  await wait(1)
  g.dialog_cb.call(pick,"")
  await wait(1)
 check(await ends("standoff",400),"standoff: talked down")
 ev.open("standoff")
 await wait(2)
 put(at+Vector3(1.6,.1,0))
 await wait(10)
 check(ev.use_prompt(h)=="Take the gun from behind","standoff: a blind side exists")
 ev.use(h)
 check(await ends("standoff",400),"standoff: disarmed from behind")
 # Hideouts.
 for i in g.life.CAMP.CAMPS.size():
  var camp=g.life.CAMP.CAMPS[i]
  ev.cool=9999
  put(camp.at+Vector3(-14,9,14))
  h.flying=true
  await wait(3)
  check(ev.active=="hideout" and ev.gang.quiet and ev.gang.thugs.size()==camp.roster.size(),camp.crew+" are home")
  check(ev.gang.thugs.all(func(t):return absf(t.n.position.y)<.3 and h.ray(t.n.position+Vector3.UP*.4,t.n.position+Vector3.UP*1.7).is_empty()),camp.crew+" stand on open ground")
  var cash=c.data.money
  ev.gang.quiet=false
  put(camp.at+Vector3(0,.1,6))
  h.flying=false
  check(await ends("hideout",900) and camp.crew in c.data.hideouts and c.data.money>cash,camp.crew+" cleared and paid")
 put(g.life.CAMP.CAMPS[0].at)
 await wait(5)
 check(ev.active=="" and g.life.cleared(0),"a cleared hideout stays cleared")
 # Wanted level.
 put(Vector3(5,.1,0))
 g.smash.wrecked+=5
 await wait(2)
 check(not g.life.wanted and g.life.heat>25,"a few broken benches only raise eyebrows")
 g.smash.wrecked+=8
 await wait(2)
 check(g.life.wanted and ev.help.rig!=null,"wrecking the street brings the police")
 for i in 900:
  if ev.help.stage=="scene":break
  await physics_frame
 put(ev.help.rig.position+Vector3(3.4,.1,0))
 await wait(20)
 check(not g.life.wanted,"paying the fine ends it")
 # Match night.
 c.data.day=2
 c.data.clock=1150
 put(Vector3(-60,16,16))
 h.flying=true
 await wait(40)
 check(g.life.stands!=null and g.life.teams.size()==8,"match night fills the stadium")
 h.flying=false
 # Powers, suits, damage, training, photo mode, team-ups.
 var gear=g.gear
 h.civilian=false
 g.profile.data.xp=3000
 var had=gear.points()
 gear.mine("powers").append_array(["swift","battery","tough","wind","chain","heal"])
 check(gear.points()==had-6,"each power costs a point")
 put(Vector3(4,.1,0))
 await wait(3)
 check(h.swift>1.0 and h.hardness<1.0,"powers change the hero")
 g.super_meter=0
 g.charge(10)
 check(is_equal_approx(g.super_meter,14),"faster super charge")
 h.invulnerable=0
 h.hp=5
 h.hit(60)
 check(h.hp==35,"second wind catches one knockout")
 await wait(3)
 h.invulnerable=0
 h.hit(8)
 await wait(2)
 check(gear.wear()>0,"hits leave marks on the suit")
 for i in 9:c.data.wear[str(h.origin)]=i/8.0
 gear.scuff()
 check(gear.tears.size()==6 and gear.patch_up() and gear.tears.is_empty(),"damage shows and a night's sleep repairs it")
 h.hp=40
 check(await until(func():return h.hp>60,900),"quick recovery")
 c.data.money=500
 check(gear.choose(true,1) and int(gear.mine("look"))==1 and c.data.money==300 and h.fx.CYAN.r>.8,"buying a suit recolors the powers")
 check(not gear.choose(true,5) and int(gear.mine("look"))==1 and c.data.money==300,"cannot buy what you cannot afford")
 for who in 2: # each hero has one whole new suit on the same bones
  h.origin=who
  h.visual.equip(who)
  c.data.owned.append(gear.SUITS[who][0])
  gear.choose(true,7)
  var cloth=h.visual.rig.find_child(gear.SUITS[who][5]+"*",true,false)
  check(cloth!=null and cloth.skin.get_bind_count()>10 and cloth.get_node(cloth.skeleton)==h.visual.rig,"new suit moves with hero %d"%who)
 h.origin=0
 h.visual.equip(0)
 var rack=g.wardrobe
 var left={"n":0}
 rack.open(true,func():left.n+=1)
 check(g.page=="wardrobe" and rack.model.rig.find_child("StormCoat*",true,false)!=null,"the wardrobe opens on what you are wearing")
 for i in rack.list().size():
  rack.choose(i)
  await wait(2)
 rack.tab(false)
 check(rack.model.outfit==2 and rack.list()==gear.CLOTHES,"streetwear is one tab over")
 rack.tab(true)
 rack.choose(0)
 rack.wear()
 rack.close()
 check(left.n==1 and int(gear.mine("look"))==0 and not g.get_viewport().disable_3d,"wearing something from it sticks")
 check(h.visual.rig.find_child("StormCoat*",true,false)==null,"and the coat comes off again")
 check(h.fx.CYAN.r<.2,"the original suit brings the blue back")
 g.menu("")
 g.photo.open()
 await wait(3)
 check(g.page=="photo" and g.photo.cam.current,"photo mode takes the camera")
 for i in 3:g.photo.act(i)
 g.photo.close()
 check(g.page=="" and h.camera.current,"and gives it back")
 c.data.day=3
 put(Vector3(-82,.1,0))
 await wait(40)
 check(g.life.prompt().begins_with("Train"),"training waits on the pitch")
 g.life.use()
 for w in 3:
  await until(func():return ev.job.wave==w+1 and not ev.gang.standing().is_empty())
  for t in ev.gang.standing():ev.gang.hurt(t,30,Vector3.RIGHT,true)
  await wait(4)
 await until(func():return ev.job.wave==4)
 gear.spare=false
 h.spare=false
 h.invulnerable=0
 h.hit(900)
 await wait(100) # he goes down first
 check(ev.active=="" and int(c.data.training)==3,"training keeps the best score")
 c.data.hero_relationships={"Overkill":{}}
 ev.open("ambush")
 ev.gang.wake()
 await wait(3)
 put(ev.gang.center+Vector3(0,.1,3))
 g.super_meter=100
 g.try_super()
 check(gear.friend!=null,"a friend joins the super")
 check(await until(func():return gear.friend==null),"and flies home after")
 ev.clear()
 c.data.gone=["Overkill"]
 gear.friend_rest=0
 gear.team_up()
 check(gear.friend==null,"someone who left does not come")
 c.data.gone=[]
 g.name_menu(func():g.menu(""))
 g.dialog_cb.call(1,g.options[1])
 check(g.called()==c.data.name and g.page=="","picking a name sticks")
 # Birds scatter from someone charging in, and dogs can be petted.
 var pets=g.critters
 var flock=pets.flocks[0]
 put(Vector3(-20,.1,-50))
 check(await until(func():return flock.ready),"a flock settles when you come near")
 put(flock.at+Vector3(0,.1,1.5))
 check(await until(func():return flock.state=="up"),"pigeons take off when you walk into them")
 var pup=pets.dogs[0]
 put(pup.owner.position+pup.owner.basis*Vector3(.72,.1,-1.3))
 check(await until(func():return pets.near()!=null),"a dog is close enough to pet")
 pets.pet(pets.near())
 check(int(c.data.pets)==1 and pets.petting>0 and pup.owner.state=="talk","petting counts and the owner stops")
 check(await until(func():return pets.petting<=0) and absf(h.visual.position.y)<.01,"and you stand back up")
 # People with something to do: they show up when you do, react to trouble and sell you a hot dog.
 var town=g.scenes
 c.data.clock=12*60.0
 for id in town.LIST:
  if not town.open(town.LIST[id]):continue
  put(town.LIST[id].at+Vector3(9,.1,6))
  check(await until(func():return town.live.has(id) and town.live[id].wait.is_empty() and town.live[id].root.visible),"the %s scene is there"%id)
 put(town.LIST.cart.at+Vector3(.6,.1,1.6))
 await until(func():return h.is_on_floor() and town.live.cart.root.visible and town.near()!=null)
 h.hp=50
 c.data.money=10
 c.find_prompt()
 check(c.prompt=="Hot dog $4","the cart offers a hot dog")
 c.use()
 check(h.hp==75 and c.data.money==6,"and it patches you up")
 put(town.LIST.hoops.at+Vector3(0,.1,4))
 check(await until(func():return h.is_on_floor() and town.near()!=null and town.near()[0]=="hoops"),"you can join the game")
 town.use("hoops")
 check(await until(func():return town.throw.is_empty()),"your shot lands and the game goes on")
 put(Vector3(0,.1,0))
 check(await until(func():return not town.live.hoops.root.visible and not town.live.hoops.people[0].visible),"scenes sleep when you leave")
 # It all survives a save.
 var kept=JSON.parse_string(JSON.stringify(c.data))
 check(kept.hideouts.size()==g.life.CAMP.CAMPS.size() and int(kept.zones.WESTBROOK)>=3,"hideouts and murals are saved")
 # And a new game starts clean.
 c.load_state({})
 g.start(1)
 g.tutorial.hide()
 if g.page!="":g.menu("")
 await until(func():return g.life.camps.size()==g.life.CAMP.CAMPS.size() and g.life.set_up<=0)
 check(c.data.hideouts.is_empty() and g.life.camps.size()==g.life.CAMP.CAMPS.size() and g.life.walls.is_empty() and g.life.stands==null,"a new game starts with every crew back")
 await suit_link()
 print("City failures ",failed)
 quit(1 if failed else 0)

# Jordan in the suit: the call menu, a guard lured by his own phone, crooks seen through walls, silence in issue 7.
func suit_link():
 ev.clear()
 h.civilian=false
 g.link.reset()
 g.menu("phone")
 check("Call Jordan" in g.options,"the phone can call Jordan while suited")
 g.link.call_him()
 check("Scan the area" in g.options and not "Make some noise" in g.options,"Jordan offers a scan, and no phone trick without a crew")
 g.menu("")
 ev.open("deal")
 put(ev.gang.center+Vector3(0,30,0))
 h.flying=true
 g.link.call_him()
 check("Make some noise" in g.options,"a sneaking hero can ask for a distraction")
 g.link.pick("Scan the area")
 check(g.link.marks().size()==ev.gang.standing().size(),"the scan paints the whole crew")
 g.link.pick("Make some noise")
 check(ev.gang.quiet and ev.gang.thugs.filter(func(t):return t.mode=="look").size()==1,"one guard walks off to answer his phone")
 g.link.call_him()
 check(not "Scan the area" in g.options and not "Make some noise" in g.options,"favors need a moment to recharge")
 g.menu("")
 ev.clear()
 var was=c.data.story.duplicate(true)
 c.data.story["issue"]=6
 g.link.call_him()
 check(g.options==["Hang up"] and not g.earpiece.say("quiet"),"the line is dead while Jordan is missing")
 c.data.story=was
 g.menu("")
 # About to go down in a street fight: he calls real police, and they change the fight.
 g.link.reset()
 h.reset()
 ev.open("ambush")
 ev.gang.wake()
 ev.reported=true
 put(ev.gang.center+Vector3(0,.05,3))
 await wait(3)
 h.hp=20
 await wait(3)
 check(h.cover and ev.help.rig!=null and g.spoken.text.begins_with("JORDAN"),"nearly beaten: Jordan calls the police and shields the suit")
 var facing=ev.gang.standing().size()
 h.invulnerable=0
 h.hit(10)
 check(h.hp==16,"his shield takes most of a hit")
 var came=await until(func():
  h.invulnerable=1
  return ev.help.stage=="scene",1200)
 check(came and h.hp>=50 and (ev.gang==null or ev.gang.standing().size()<facing),"the police arrive, crooks quit, the hero recovers")
 ev.clear()
 h.reset()
 # Same trouble, but this time you have made a friend.
 g.link.reset()
 c.data.hero_relationships["Overkill"]={"trust":30,"talks":2,"teamups":0,"last_day":0}
 ev.open("ambush")
 ev.gang.wake()
 put(ev.gang.center+Vector3(0,.05,3))
 await wait(3)
 h.hp=20
 var crowd=ev.gang.standing().size()
 came=await until(func():
  h.invulnerable=1
  return c.hero_network.guest=="Overkill" and c.hero_network.guest_time>6,900)
 check(came and g.spoken.text!="" and h.hp>=60 and (ev.gang==null or ev.gang.standing().size()<crowd),"a friend drops in and fights beside you")
 check(ev.gang!=null and not ev.gang.standing().is_empty(),"he leaves the last one to you")
 ev.clear()
 came=await until(func():return c.hero_network.guest=="",900)
 check(came and c.hero_network.partners.Overkill.state=="patrol" and c.hero_network.relationship("Overkill").teamups==1,"he goes back to his patrol and remembers the team-up")
 h.reset()
 await comic_scenes()

# Your name, doors that lead into a scene, and questions asked inside a panel.
func comic_scenes():
 var old=c.data.name
 var got=[0]
 g.type_name(func():got[0]+=1)
 var hit=func(k):
  for r in g.typing.ROWS.size():
   var i=g.typing.ROWS[r].find(k)
   if i<0:continue
   var e=InputEventMouseButton.new()
   e.button_index=MOUSE_BUTTON_LEFT
   e.pressed=true
   e.position=g.typing.global_position+g.typing.key(r,i).get_center()
   g._input(e)
 hit.call("DONE")
 check(g.page=="typing" and got[0]==0,"an empty name is not accepted")
 for k in ["Z","O","E","SPACE","SPACE","K","A","Y","S","DEL","DONE"]:hit.call(k)
 check(c.data.name=="Zoe Kay" and got[0]==1 and not g.typing.visible,"your own name can be typed by tapping")
 g.type_name(func():got[0]+=1)
 hit.call("BACK")
 check(g.page=="city" and got[0]==1 and g.options.has("Type my own"),"back returns to the list of names")
 g.menu("")
 c.data.name=old
 var S=g.campaign.issues
 var shot=S.S(Vector3(0,0,20),[Vector3(2,1.6,2),Vector3(0,1.4,0)],[["YOU",Vector3.ZERO,Vector3(1,0,1),"slump"]],[["YOU","Hello?"]])
 g.subtitle("Jordan","Still talking.",9.0,4)
 g.door.begin(Vector3.FORWARD,func():g.cutscene.roll([shot],func():pass))
 await until(func():return g.cutscene.playing,200)
 await wait(3)
 check(g.cutscene.playing and not g.hud_layer.visible,"a door into a scene leaves no box on the picture")
 g.cutscene.stop()
 var picked=[-1]
 shot.ask={"who":"YOU","text":"Left or right?","options":["Left","Right"],"pick":func(k):picked[0]=k}
 g.cutscene.roll([shot],func():got[0]=9)
 await wait(2)
 g.cutscene.press()
 g.cutscene.press() # tapped ahead before the line was said
 g.back()
 await wait(60)
 check(g.cutscene.asking and g.talk.visible and g.talk.bare() and g.cutscene.page.words=="LEFT OR RIGHT?" and not g.hud_layer.visible,"a question is a balloon in the panel and can't be skipped")
 g.index=1
 g.choose()
 await wait(2)
 check(picked[0]==1 and got[0]==9 and not g.cutscene.playing and g.page=="","your answer ends the scene")
