extends Node3D
## The city noticing you: selfies, people filming, hideouts on the map, match nights, thank-you murals and the wanted level.
const CAMP=preload("res://camp.gd")
const DEEDS={"robbery":"You got Okafor's register back! He gave me a free coffee about it.","rescue":"I saw you catch that window washer. I SCREAMED.","accident":"You flipped that car like a pancake.",
 "lost_property":"You found a kid's backpack. Big heroes don't usually do that.","villain":"You fought a SUPERVILLAIN. Outside my BUILDING.","ambush":"Those thugs won't be back on this street.",
 "deal":"Somebody cleaned out the harbor and nobody saw who. Wink.","chase":"You stopped a VAN. With your HANDS.","fire":"You went back for the cat. I'm still crying.","copter":"You carried a helicopter! Who DOES that?",
 "train":"My sister was on that train. Thank you. Really.","parade":"You saved Biscuit! The balloon! His name is Biscuit!","standoff":"You TALKED to that guy. That was cooler than punching.","blackout":"My ice cream survived because of you.","snatch":"You chased a guy on a SKATEBOARD. You could have just flown.","countdown":"I thought those were fireworks! They were BOMBS?","streetrace":"You stopped a race car with your HANDS.","skyheist":"You caught a bank. A BANK.","turfwar":"Both gangs? At the same time? Okay.","bank":"That was my rent money. In the bank. THANK you.","rampage":"I saw you fight that robot. I'm going to talk about it forever.","hideout":"I can walk home the short way now. Thank you."}
const FILMING=["I'm getting ALL of this.","Go go go go!","This is going to break the internet.","Zoom in, zoom IN!"]
# Where each neighborhood says thank you: a point on the street and the wall to paint.
const WALLS={"WESTBROOK":[Vector3(0,8,-6),Vector3.LEFT],"CENTRAL DISTRICT":[Vector3(-6,8,-54),Vector3.LEFT],"THE STRIP":[Vector3(80,8,-82),Vector3.LEFT],
 "IRON HARBOR":[Vector3(80,6,-14),Vector3.LEFT],"BAYVIEW":[Vector3(100,1.56,58),Vector3.LEFT],"UNIVERSITY DISTRICT":[Vector3(-82,8,82),Vector3.LEFT],"EVERGREEN PARK":[Vector3(-20,3,46),Vector3.FORWARD]}
const THANKS=3 # good deeds before a neighborhood paints one
const PITCH=Vector3(-82,0,0)
var game
var camps={}
var walls={}
var fans=[]
var stands
var teams=[]
var ball
var roar=0.0
var beat=0.0
var selfie_rest=0.0
var card
var shot
var lens
var card_time=0.0
var white=ColorRect.new()
var heat=0.0 # wanted level, 0..100
var wrecks=0
var wanted=false
var set_up=0.0

func setup(g):
 game=g
 shot=SubViewport.new()
 shot.size=Vector2i(420,300)
 shot.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(shot)
 lens=Camera3D.new()
 lens.fov=42
 shot.add_child(lens)
 card=PanelContainer.new()
 var paper=StyleBoxFlat.new()
 paper.bg_color=Color("fbf7ea")
 paper.set_content_margin_all(12)
 paper.content_margin_bottom=44
 paper.shadow_size=12
 paper.shadow_color=Color("0007")
 card.add_theme_stylebox_override("panel",paper)
 var pic=TextureRect.new()
 pic.texture=shot.get_texture()
 pic.custom_minimum_size=Vector2(300,214)
 pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 card.add_child(pic)
 g.hud.add_child(card)
 card.mouse_filter=Control.MOUSE_FILTER_IGNORE
 card.hide()
 g.hud.add_child(white)
 white.set_anchors_preset(Control.PRESET_FULL_RECT)
 white.color=Color(1,1,1,0)
 white.mouse_filter=Control.MOUSE_FILTER_IGNORE

# Mika paints you on East Avenue, a bit more after every story issue. Chalk first, finished at the finale.
var scaffold
var painted=-1.0
func your_wall():
 var n=game.block.districts.yours
 var part=clampf(.16+.84*float(game.city.data.story.get("issue",0))/8.0,0,1)
 if painted==part+game.hero.origin*2:return
 if painted>=0 and part+game.hero.origin*2>painted and not game.story.busy():game.notify("Mika added fresh paint to your mural on East Avenue.")
 elif painted>=0 and game.story.busy():return
 painted=part+game.hero.origin*2
 n.material_override.set_shader_parameter("art",load("res://assets/city/mural_you%d.jpg"%game.hero.origin))
 n.material_override.set_shader_parameter("done",part)
 if scaffold==null:
  scaffold=Node3D.new()
  add_child(scaffold)
  scaffold.position=Vector3(48.9,0,22)
  var b=game.block
  for z in [-7.6,-2.6,2.6,7.6]:
   for x in [-.55,.55]:b.box(scaffold,Vector3(x,5.2,z),Vector3(.09,10.4,.09),"d8dde6")
  for y in [3.3,6.3,9.3]:
   b.box(scaffold,Vector3(0,y,0),Vector3(1.25,.1,15.6),"a8764a")
   b.box(scaffold,Vector3(-.55,y+1,0),Vector3(.06,.06,15.6),"f2b33d")
  for i in 7:
   var tin=b.box(scaffold,Vector3(-.1,[3.3,6.3][i%2]+.24,-6.4+i*2.1),Vector3(.3,.36,.3),["ff4f6d","ffb52e","5a6ad0","fff4dc","ffd23c"][i%5])
   tin.rotation.y=i
 scaffold.visible=part<1

func reset():
 painted=-1.0
 for n in camps.values():n.queue_free()
 for n in walls.values():n.queue_free()
 camps.clear()
 walls.clear()
 card.hide()
 white.color.a=0
 heat=0
 wrecks=0
 wanted=false
 set_up=.4 # raycasts need the street to be back in the world first
 full_house(false)

func tick(dt):
 var city=game.city
 var h=game.hero
 card_time-=dt
 selfie_rest-=dt
 white.color.a=move_toward(white.color.a,0,dt*3)
 if card.visible:
  card.position=Vector2(game.screen().x-350,lerpf(card.position.y,150.0,1-exp(-dt*9)))
  if card_time<=0:card.hide()
 if set_up>0:
  set_up-=dt
  if set_up<=0:
   for i in CAMP.CAMPS.size():pitch_camp(i)
   for z in WALLS:if count(z)>=THANKS:paint_wall(z)
   your_wall()
  return
 if city.inside.place!="":return
 beat-=dt
 if beat<=0:
  beat=.5
  watchers()
  stadium()
  your_wall()
 cheer(dt)
 police(dt)
 # Walking in on a crew starts the fight; nothing else has to be going on.
 if city.events.active=="" and game.incident.info.closed and not h.civilian and not game.story.busy():
  var best=26.0 # close enough to see the flag, not just the smoke
  var i=-1
  for k in CAMP.CAMPS.size():
   var far=h.position.distance_to(CAMP.CAMPS[k].at)
   if far<best and not cleared(k):
    best=far
    i=k
  if i>=0:
   city.events.camp=i
   city.events.open("hideout")

# ---------- hideouts ----------
func cleared(i):return CAMP.CAMPS[i].crew in game.city.data.hideouts

func pitch_camp(i):
 if camps.has(i):camps[i].queue_free()
 var c=CAMP.CAMPS[i]
 var n=Node3D.new()
 add_child(n)
 n.position=c.at
 camps[i]=n
 var b=game.block
 var glow=game.smash.paint(c.color,true)
 if cleared(i): # the neighborhood takes the spot back: a table, a string of lights and somebody watering things
  b.box(n,Vector3(0,.42,0),Vector3(2.6,.1,1.1),"b0703c",true)
  for x in [-1.1,1.1]:b.box(n,Vector3(x,.2,0),Vector3(.12,.4,.9),"3a4154")
  for x in [-3.4,3.4]:
   b.box(n,Vector3(x,1.6,-2),Vector3(.12,3.2,.12),"3a4154")
   b.box(n,Vector3(x,.35,2.2),Vector3(1.6,.7,.7),"8b5a3c")
   for k in 4:b.box(n,Vector3(x-.55+k*.36,.9,2.2),Vector3(.24,.4,.24),["ff6fae","ffd23c","63c77a","ff8a3d"][k])
  for k in 9:
   var bulb=b.box(n,Vector3(-3.2+k*.8,3.0-.5*sin(k*PI/8),-2),Vector3(.14,.18,.14),"ffe6a8")
   bulb.material_override=game.smash.paint("ffe6a8",true)
  return
 # Container stacks at two corners: cover on the ground, perches up top.
 for q in [[Vector3(-7.2,1.3,-5),0.0],[Vector3(7,1.3,4.6),0.0],[Vector3(7,3.9,4.6),.18]]:
  var box=b.box(n,q[0],Vector3(5.8,2.6,2.4),c.cloth,true)
  box.rotation.y=q[1]
  for k in 9:for s in [-1,1]:b.box(box,Vector3(-2.6+k*.65,0,1.22*s),Vector3(.12,2.4,.05),Color(c.cloth).lightened(.12).to_html(false))
  for s in [-1,1]:b.box(box,Vector3(0,1.31,1.1*s),Vector3(5.8,.05,.12),c.color).material_override=glow
 # Canopy and the boss's chair.
 for x in [-2.6,2.6]:for z in [-4.6,-1.4]:b.box(n,Vector3(x,1.4,z),Vector3(.1,2.8,.1),"22273a")
 var roof=b.box(n,Vector3(0,2.9,-3),Vector3(5.8,.12,3.8),c.color)
 roof.rotation.x=.08
 for k in 7:b.box(n,Vector3(-2.4+k*.8,2.62,-1.12),Vector3(.4,.4,.05),c.cloth if k%2 else c.color)
 b.box(n,Vector3(0,.5,-4.2),Vector3(1.1,.16,.9),"7c2f3a")
 b.box(n,Vector3(0,1.1,-4.6),Vector3(1.1,1.3,.16),"7c2f3a")
 # Loot, boxes, a radio, a fire.
 for q in [[-3.7,.4,1.4,.8],[-4.5,.4,2.1,.8],[-4.0,1.1,1.7,.6],[3.9,.4,-7.2,.8],[4.7,.35,-6.6,.7]]:
  var crate=b.box(n,Vector3(q[0],q[1],q[2]),Vector3.ONE*q[3],"b0703c",true)
  b.box(crate,Vector3.ZERO,Vector3(1.02,.16,1.02)*q[3],"7a4a28")
 var radio=b.box(n,Vector3(2.0,.95,-3.9),Vector3(.8,.36,.24),"22273a")
 for x in [-.24,.24]:b.box(radio,Vector3(x,0,.13),Vector3(.22,.22,.03),c.color).material_override=glow
 b.box(n,Vector3(2.0,.4,-3.9),Vector3(1.0,.75,.5),"3a4154")
 for p in [Vector3(3.6,0,-1.2),Vector3(-8.2,0,6.4)]:
  var barrel=b.borough.prop("Barrel")
  n.add_child(barrel)
  barrel.position=p
  var fire=b.borough.prop("Flame")
  n.add_child(fire)
  fire.position=p+Vector3.UP*.85
  fire.scale=Vector3.ONE*.55
 # Colors flying from a mast, so you can spot the place from the air.
 b.box(n,Vector3(-9.6,4.2,1),Vector3(.14,8.4,.14),"22273a")
 var flag=b.box(n,Vector3(-8.3,7.4,1),Vector3(2.5,1.6,.06),c.color)
 flag.material_override=glow
 for k in 3:
  var bar=b.box(flag,Vector3(-.7+k*.7,0,0),Vector3(.26,1.0-.25*absf(k-1),.09),c.cloth)
  bar.rotation.z=.5

func camp_cleared(i):
 pitch_camp.call_deferred(i)

# ---------- thank-you walls ----------
func count(z):return int(game.city.data.zones.get(z,0))

func good_deed():
 var z=game.block.districts.zone(game.hero.position)
 game.city.data.last_zone=z
 game.city.data.zones[z]=count(z)+1
 if count(z)==THANKS:
  paint_wall(z)
  game.notify.call_deferred("%s painted you a mural. Go look."%z.capitalize())

# Slide along the street until a stretch of wall is flat enough to paint on.
func flat_wall(from,way,size):
 var side=way.cross(Vector3.UP)
 for k in 17:
  var at=from+side*(ceilf(k*.5)*2.5*(1 if k%2 else -1))
  var hit=game.hero.ray(at,at+way*60)
  if hit.is_empty():continue
  var ok=true
  for q in [[4.6,2.6],[-4.6,2.6],[4.6,-2.4],[-4.6,-2.4]]:
   var p=at+side*q[0]*size+Vector3.UP*q[1]*size
   var h=game.hero.ray(p,p+way*60)
   if h.is_empty() or absf((h.position-hit.position).dot(way))>.12:ok=false
  if ok:return hit
 return {}

func paint_wall(z):
 if walls.has(z) or not WALLS.has(z):return
 var w=WALLS[z]
 var size=1.0
 var hit=flat_wall(w[0],w[1],size)
 if hit.is_empty(): # beach houses have small walls
  size=.4
  hit=flat_wall(w[0],w[1],size)
 if hit.is_empty():return
 var n=Node3D.new()
 add_child(n)
 walls[z]=n
 n.look_at_from_position(hit.position+hit.normal*.34,hit.position-hit.normal,Vector3.UP)
 n.scale=Vector3.ONE*size
 var b=game.block
 # Sunburst, the hero's own symbol, and the skyline underneath.
 var sky=b.box(n,Vector3(0,0,-.13),Vector3(9.4,5.6,.36),"16224a")
 for k in 9:
  var ray=b.box(n,Vector3(0,-.9,.06),Vector3(.5,7.2,.03),"ffb13b" if k%2 else "ff6f59")
  ray.rotation.z=(k-4)*.36
  ray.position+=ray.basis.y*2.1
  ray.scale.y=.52
 var ice="6fe6ff"
 if game.hero.origin==0:
  for q in [[Vector3(.45,1.0,.1),Vector3(.75,2.0,.04),-.5],[Vector3(-.1,.1,.11),Vector3(1.7,.5,.04),.25],[Vector3(-.45,-.8,.1),Vector3(.75,2.0,.04),-.5]]:
   var bolt=b.box(n,q[0],q[1],ice)
   bolt.rotation.z=q[2]
   bolt.material_override=game.smash.paint(ice,true)
 else:
  for s in [-1,1]:
   for k in 3:
    var wing=b.box(n,Vector3(s*(.8+k*.1),.9-k*.62,.1),Vector3(2.3-k*.5,.4,.04),ice)
    wing.rotation.z=s*.42
    wing.material_override=game.smash.paint(ice,true)
 for k in 12:b.box(n,Vector3(-4.3+k*.78,-2.3+.18*(k*7%5),.12),Vector3(.7,1.0+.36*(k*7%5),.04),["2f63b8","38566b","4a3b6b"][k%3])
 for s in [-1,1]:
  b.box(n,Vector3(0,2.84*s,.08),Vector3(9.7,.16,.1),"fbf4e2")
  b.box(n,Vector3(4.78*s,0,.08),Vector3(.16,5.8,.1),"fbf4e2")
 sky.visible=true

# ---------- people ----------
func watchers():
 var h=game.hero
 var ev=game.city.events
 if ev.active=="" and game.incident.info.closed or h.civilian:return
 if game.combo<4 and ev.job==null:return
 var filming=0
 for n in game.city.crowd:if n.state=="phone" and n.has_meta("filming"):filming+=1
 if filming>=3:return
 var zone=ev.danger()
 for n in game.city.crowd:
  if n.tier>1 or n.child or not n.state in ["walk","wait"] or n.has_meta("crossing"):continue
  var d=n.position.distance_to(h.position)
  if d<7 or d>30 or (zone and n.position.distance_to(zone[0])<zone[1]+3):continue
  n.state="phone"
  n.focus=h.position
  n.timer=randf_range(4,8)
  n.set_meta("filming",true)
  if randf()<.5:n.say(FILMING[randi()%FILMING.size()],2.4)
  return

func fan():
 var h=game.hero
 if h.civilian or selfie_rest>0 or not h.is_on_floor() or h.carrying or h.velocity.length()>3:return null
 if game.city.events.active!="" or not game.incident.info.closed or game.city.inside.place!="":return null
 for n in game.city.crowd:
  if n.visible and n.traits in ["fan","chatty","brave"] and n.state in ["react","phone","wait","walk"] and n.position.distance_to(h.position)<2.3 and not n.has_meta("crossing"):return n
 return null

func pitch_free():return stands==null and game.city.events.active=="" and not game.hero.civilian and game.hero.position.distance_to(PITCH)<7 and game.incident.info.closed

func prompt():
 if pitch_free():return "Train   /   best %d waves"%int(game.city.data.training)
 var n=fan()
 return "Selfie with "+n.id if n else ""

func use():
 if pitch_free():
  game.city.events.open("training")
  return
 var n=fan()
 if n==null:return
 var h=game.hero
 selfie_rest=30
 var out=-h.pivot.global_basis.z
 out.y=0
 out=-out.normalized() # they turn to face the player's camera
 var side=out.cross(Vector3.UP)
 h.velocity=Vector3.ZERO
 h.visual.rotation.y=atan2(-out.x,-out.z)
 n.path=[]
 n.position=h.position+side*.72
 n.rotation.y=h.visual.rotation.y
 n.state="react"
 n.focus=n.position+out*4
 n.timer=3.0
 n.set_meta("next","")
 n.set_meta("saw_hero",Time.get_ticks_msec())
 lens.look_at_from_position(h.position+out*2.5+side*.35+Vector3.UP*1.55,h.position+side*.36+Vector3.UP*1.3)
 await get_tree().create_timer(.35).timeout
 shot.render_target_update_mode=SubViewport.UPDATE_ONCE
 if game.profile.data.get("effects",true):white.color.a=.75
 game.sfx.play("click")
 card.rotation=randf_range(-.07,.07)
 card.position=Vector2(game.screen().x-350,700)
 card_time=3.4
 card.show()
 game.city.data.fans=int(game.city.data.fans)+25
 game.charge(8)
 n.say(["Posting this RIGHT NOW.","My mom is going to lose it.","You blinked. It's fine. It's PERFECT."][randi()%3],3)

# What a neighbor says about the last thing you did here, or "".
func gossip():
 var c=game.city
 if c.events.last_result!="success":return ""
 return DEEDS.get(c.events.last_kind,"")

# ---------- match night ----------
func match_on():
 var c=game.city
 return int(c.data.day)%3==2 and c.hour()>=18 and c.hour()<23

func stadium():
 var near=game.hero.position.distance_to(PITCH)<150
 var on=match_on() and near
 if on!=(stands!=null):full_house(on)

func full_house(on):
 for n in teams:n[0].queue_free()
 teams.clear()
 if ball:ball.queue_free()
 ball=null
 if stands:for n in stands:n.queue_free()
 stands=null
 if not on:return
 # Whatever is under the seats decides where people sit.
 var seats=[]
 for x in range(-34,35):
  for z in range(-30,31):
   if (x+z)%2:continue
   var p=PITCH+Vector3(x,0,z)
   var hit=game.hero.ray(p+Vector3.UP*12,p-Vector3.UP)
   if hit and hit.position.y>.8 and hit.position.y<7.0 and hit.normal.y>.8:seats.append(hit.position)
 stands=[]
 for half in 2:
  var m=MultiMeshInstance3D.new()
  m.multimesh=MultiMesh.new()
  m.multimesh.transform_format=MultiMesh.TRANSFORM_3D
  m.multimesh.use_colors=true
  m.multimesh.mesh=CapsuleMesh.new()
  m.multimesh.mesh.radius=.2
  m.multimesh.mesh.height=1.1
  m.multimesh.mesh.radial_segments=6
  m.multimesh.mesh.rings=2
  var mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.vertex_color_is_srgb=true
  m.multimesh.mesh.material=mat
  var mine=[]
  for i in range(half,seats.size(),2):mine.append(seats[i])
  m.multimesh.instance_count=mine.size()
  for i in mine.size():
   m.multimesh.set_instance_transform(i,Transform3D(Basis(),mine[i]+Vector3.UP*.5))
   m.multimesh.set_instance_color(i,Color(["c94f4f","ffd24a","2f63b8","f4e4c1","3f8f6f","22273a"][randi()%6]))
  m.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
  add_child(m)
  stands.append(m)
 var y=game.hero.ray(PITCH+Vector3.UP*6,PITCH-Vector3.UP)
 y=y.position.y if y else 0.0
 for i in 8:
  var n=preload("res://npc.gd").new()
  add_child(n)
  n.setup(840+i,"Player")
  n.tint({"Navy_Fabric":"c94f4f" if i%2 else "2f63b8","Cloth_Fabric":"f7f0e0"}) if n.visual.model.scene_file_path.ends_with("Civilian.glb") else null
  n.position=PITCH+Vector3(randf_range(-14,14),y,randf_range(-9,9))
  teams.append([n,y])
 ball=MeshInstance3D.new()
 ball.mesh=SphereMesh.new()
 ball.mesh.radius=.16
 ball.mesh.height=.32
 add_child(ball)
 ball.position=PITCH+Vector3(0,y+.16,0)
 ball.set_meta("to",PITCH)

func cheer(dt):
 if stands==null:return
 roar=maxf(0,roar-dt)
 for i in 2:stands[i].position.y=maxf(0,sin(game.hero.clock*(9.0 if roar>0 else 2.2)+i*PI))*(.42 if roar>0 else .09)
 var goal=ball.get_meta("to")
 ball.position=ball.position.move_toward(Vector3(goal.x,ball.position.y,goal.z),dt*9)
 ball.rotate_x(dt*8)
 if Vector2(ball.position.x-goal.x,ball.position.z-goal.z).length()<.3:
  var t=teams[randi()%teams.size()][0]
  ball.set_meta("to",Vector3(clampf(t.position.x,-100,-64),0,clampf(t.position.z,-11,11)))
 for i in teams.size():
  var n=teams[i][0]
  n.set_tier(0 if n.position.distance_to(game.hero.camera.global_position)<24 else 1)
  if n.tick(dt) or n.path.is_empty():
   var near=i<3
   var to=ball.position+Vector3(randf_range(-2,2),0,randf_range(-2,2)) if near else PITCH+Vector3(randf_range(-15,15),0,randf_range(-10,10))
   n.go([Vector3(to.x,teams[i][1],to.z)],randf_range(3.2,4.6))
 var h=game.hero
 if roar<=0 and not h.civilian and h.position.y>8 and Vector2(h.position.x-PITCH.x,h.position.z-PITCH.z).length()<26 and not has_meta("roared"):
  set_meta("roared",true)
  roar=6.0
  game.charge(20)
  game.sfx.play("spray",.6,2)
  game.notify("Eleven thousand people just saw you.   Super +20")
 elif h.position.distance_to(PITCH)>90:remove_meta("roared") if has_meta("roared") else null

# ---------- wanted level ----------
# Only pointless wrecking counts. Anything broken while a crime or a villain is on is forgiven.
func police(dt):
 var ev=game.city.events
 var fresh=game.smash.wrecked-wrecks
 wrecks=game.smash.wrecked
 if fresh>0 and ev.active=="":heat=minf(100,heat+fresh*7.0)
 heat=maxf(0,heat-dt*(2.6 if not wanted else 1.6))
 if not wanted and heat>=70:
  wanted=true
  heat=100
  game.notify("CityWatch   /   Complaints about you wrecking the street. Lie low.")
  game.earpiece.say("wanted",1)
  ev.help.dispatch("fine",game.hero.position)
 elif wanted:
  for n in game.city.crowd:
   if n.tier<2 and n.state=="walk" and n.position.distance_to(game.hero.position)<6 and randf()<dt*.5:n.say(["That bench had a family.","You break it, you buy it.","Mom, that's the bench guy."][randi()%3],2.4)
  if ev.help.rig and game.hero.position.distance_to(ev.help.rig.position)<7 and game.hero.is_on_floor():
   var fine=mini(40,int(game.city.data.money))
   game.city.data.money-=fine
   calm("Officer Diaz   /   That's $%d for the benches. Please stop punching the city."%fine)
  elif heat<=0:calm("CityWatch   /   Complaints closed. Everybody's calmed down.")

func calm(line):
 wanted=false
 heat=0
 game.city.events.help.reset()
 game.notify(line)
