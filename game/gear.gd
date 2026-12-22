extends Node
## What the hero earns: powers, suit colors, scuffs that show, streetwear, and friends who show up for the big hit.
const BRANCHES=["MOVE","FIGHT","ENDURE"]
# Same nine effects for both heroes, told their own way: [effect, powered name, armored name, what it does]
const POWERS=[
 [["swift","Live Wire","Boost Coils","Run and fly 15% faster."],["shock","Thunderstep","Thruster Burst","Dodging knocks back anyone close to you."],["soar","Storm Runner","Afterburners","Top flight speed and wall climbing go up 25%."]],
 [["battery","Static Field","Capacitor Bank","Your super charges 40% faster."],["chain","Chain Spark","Arc Relay","Heavy hits jump to a second enemy."],["over","Eye of the Storm","Hot Reload","Keep a third of the meter after a super."]],
 [["tough","Thick Skin","Layered Plating","Take 25% less damage."],["heal","Quick Recovery","Repair Swarm","Heal up when nothing has hit you for a few seconds."],["wind","Second Wind","Emergency Power","Once per call, get back up instead of going down."]]]
# [name, price, glow, suit cloth, plates]. The first one is the real suit and never changes.
const LOOKS=[
 ["Original",0],["Black & White",200,"f2f6ff","07070b","f4f4f8"],["Ember",150,"ff7a2a","2b1210","5a2418"],["Evergreen",150,"5dff8f","0f2a1c","1f4d35"],["Ultraviolet",250,"b57bff","1c1033","3a2466"],
 ["Daylight",400,"ffd23c","d9d6cc","f4efe0"],["City's Own",-1,"ff4a7d","101018","d9d6cc"]]
# One fully modeled suit each (blender/suits/suit_kits.py), worn over the same body.
const SUITS=[["Storm Coat",900,"ffd84a","0d1220","26334d","StormCoat"],["Bulwark",900,"9fe8ff","101426","dfe6f7","Bulwark"]]
const CLOTHES=[["Everyday",0],["Campus Green",40,"2f6b4a","1c3f2d"],["Mustard Jacket",40,"c9962b","7a5a18"],["Burgundy",40,"7a2333","451320"],["Gray Day",40,"8b93a3","565d6b"]]
const GLOW={"Blue_Energy":.55,"Arc_Energy":.8,"Ice_Energy":1.0,"Core_Energy":1.5}
const CLOTH=["Body_Suit","Cloth_Fabric","Fold_Fabric","Dark_Suit"]
const PLATES=["Blade_Armor","Heel_Armor","Slate_Armor"]
# Where the suit gives first: [bone, spot on the surface, which way it faces]
const TEARS=[[["Spine2",Vector3(.093,.022,.147),Vector3(0,0,1)],["UpperArm.R",Vector3(-.068,.211,0),Vector3(-1,0,.17)],["UpLeg.L",Vector3(.044,.228,-.124),Vector3(0,.3,-1)],["Leg.R",Vector3(-.038,.188,-.129),Vector3(-.2,0,-1)],["Spine2",Vector3(-.066,-.022,-.132),Vector3(0,0,-1)],["ForeArm.L",Vector3(.068,.095,-.019),Vector3(.8,0,-.6)]],
 [["Spine2",Vector3(.094,.02,.138),Vector3(0,.1,1)],["UpperArm.R",Vector3(-.095,.152,-.024),Vector3(-.86,.5,0)],["UpLeg.L",Vector3(.024,.24,-.117),Vector3(.1,0,-1)],["Leg.R",Vector3(.009,.12,-.111),Vector3(.2,.1,-1)],["ForeArm.L",Vector3(.096,.09,.013),Vector3(1,.1,-.2)],["Hips",Vector3(-.025,.156,.125),Vector3(-.2,-.3,1)]]]
var game
var hero
var was_hp=100
var calm=0.0
var dodging=false
var spare=true
var shown=-1
var tears=[]
var friend=null
var friend_time=0.0
var friend_rest=0.0

func setup(g):
 game=g
 hero=g.hero
 hero.visual.mounted=dress

func mine(key):return game.city.data[key].get_or_add(str(hero.origin),[] if key=="powers" else 0)
func has(effect):return effect in mine("powers") and not hero.civilian
func points():
 var total=int(game.profile.data.get("xp",0))/300+game.city.data.hideouts.size()+int(game.city.data.villains_beaten)
 return total-mine("powers").size()

func tick(dt):
 # A quarter off, on top of the difficulty.
 if has("tough"):hero.hardness*=.75
 hero.swift=1.15 if has("swift") else 1.0
 hero.soaring=1.25 if has("soar") else 1.0
 calm=0.0 if hero.hp<was_hp else calm+dt
 if hero.hp<was_hp:
  var d=game.city.data.wear
  d[str(hero.origin)]=minf(1,float(d.get(str(hero.origin),0))+(was_hp-hero.hp)/420.0)
  scuff()
 was_hp=hero.hp
 if has("heal") and calm>4 and hero.hp<100 and fmod(hero.clock,.25)<dt:
  hero.hp=mini(100,hero.hp+2)
  was_hp=hero.hp
 hero.spare=has("wind") and spare
 if hero.used_spare:
  hero.used_spare=false
  spare=false
  hero.fx.impact(hero.position,5.0)
  blast_near(4.0,2)
  game.notify("Not done yet.")
 elif game.city.events.active=="" and calm>3:spare=true
 var dash=hero.dash_time>0
 if dash and not dodging and has("shock"):
  if blast_near(2.8,1):hero.fx.impact(hero.position,2.8)
 dodging=dash
 friend_rest-=dt
 if friend:help(dt)

func blast_near(radius,amount):
 var ev=game.city.events
 return ev.gang!=null and not ev.gang.quiet and ev.gang.area(hero.position,radius,amount)

# ---------- how the suit looks ----------
func dress():
 shown=-1
 tears.clear() # they rode the old body
 var fx=hero.fx
 fx.BLUE=Color(.06,.37,1,.88)
 fx.CYAN=Color(.14,.91,1,.93)
 fx.FADE=Color(.01,.23,1,0)
 for k in ["deep","bright"]:hero.shield.material_override.set_shader_parameter(k,null)
 if game.city.data.is_empty():return
 var wardrobe=closet(not hero.civilian)
 var look=wardrobe[int(game.city.data.clothes if hero.civilian else mine("look"))]
 if look.size()>2:
  var colors={}
  if hero.civilian:
   for k in ["Indigo_Fabric","Navy_Fabric"]:colors[k]=Color(look[2])
   for k in ["Cloth_Fabric","Fold_Fabric"]:colors[k]=Color(look[3])
  else:
   var glow=Color(look[2])
   for k in GLOW:colors[k]=glow.darkened(1-GLOW[k]) if GLOW[k]<=1 else glow.lightened(.75)
   for k in CLOTH:colors[k]=Color(look[3])
   for k in PLATES:colors[k]=Color(look[4])
   fx.BLUE=Color(glow.darkened(.3),.88)
   fx.CYAN=Color(glow.lightened(.12),.93)
   fx.FADE=Color(glow.darkened(.5),0)
   var pane={"deep":glow.darkened(.25),"bright":glow.lightened(.35)}
   for k in pane:
    var c=pane[k].srgb_to_linear()
    hero.shield.material_override.set_shader_parameter(k,Vector3(c.r,c.g,c.b))
  for mi in hero.visual.model.find_children("*","MeshInstance3D",true,false):
   for i in mi.mesh.get_surface_count():
    var id=str(mi.mesh.surface_get_material(i).resource_name)
    if not colors.has(id):continue
    var m=mi.get_surface_override_material(i).duplicate()
    m.set_shader_parameter("albedo",colors[id])
    if GLOW.has(id):m.set_shader_parameter("emission_color",colors[id])
    mi.set_surface_override_material(i,m)
  if look.size()>5:put_on(look[5])
 scuff()

func closet(suit):return LOOKS+[SUITS[hero.origin]] if suit else CLOTHES

func put_on(kit_name):
 var kit=load("res://assets/heroes/suits/%s.glb"%kit_name).instantiate()
 hero.visual.COMIC.apply(kit,.8)
 var cloth=kit.find_children("*","MeshInstance3D",true,false)[0]
 cloth.owner=null
 cloth.get_parent().remove_child(cloth)
 hero.visual.rig.add_child(cloth)
 cloth.skeleton=NodePath("..")
 kit.free()

func wear():return float(game.city.data.wear.get(str(hero.origin),0)) if not hero.civilian else 0.0

# Torn cloth shows skin; cracked plating shows hot wiring.
func scuff():
 var n=int(wear()*TEARS[hero.origin].size()+.35) if not hero.civilian else 0
 if n==shown:return
 shown=n
 for t in tears:if is_instance_valid(t):t.queue_free()
 tears.clear()
 for i in n:
  var spot=TEARS[hero.origin][i]
  var bone=BoneAttachment3D.new()
  bone.bone_name=spot[0]
  hero.visual.rig.add_child(bone)
  tears.append(bone)
  var up=spot[2].normalized()
  var side=up.cross(Vector3.UP).normalized()
  for layer in 2:
   var m=MeshInstance3D.new()
   m.mesh=rip(i,1.0-layer*.32)
   m.material_override=game.smash.paint(["0a0b14","0a0b14"][layer] if layer==0 else ("7a4630" if hero.origin==0 else "ff7a2a"),layer==1 and hero.origin==1)
   bone.add_child(m)
   m.transform=Transform3D(Basis(side,up.cross(side),up),spot[1]+up*((.012 if int(mine("look"))<LOOKS.size() else .034)+layer*.004))

func rip(seed_id,size):
 var r=RandomNumberGenerator.new()
 r.seed=seed_id+3
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_normal(Vector3.BACK)
 var pts=[]
 for k in 11:pts.append(Vector3(cos(-k*TAU/11)*.088,sin(-k*TAU/11)*.03,0).rotated(Vector3.BACK,.7+seed_id)*r.randf_range(.7,1.3)*size) # a slash, not a star
 for k in 11:
  for p in [Vector3.ZERO,pts[k],pts[(k+1)%11]]:st.add_vertex(p)
  for p in [Vector3.ZERO,pts[(k+1)%11],pts[k]]:st.add_vertex(p)
 return st.commit()

func patch_up():
 var had=wear()>.1
 game.city.data.wear={}
 scuff()
 return had

# ---------- menus ----------
func menu():
 game.dialog("HERO FILE",["Hero rank %d     $%d"%[1+int(game.profile.data.get("xp",0))/300,game.city.data.money]],["Powers   /   %d to spend"%points(),"Suits","Streetwear","My comics","Photo mode","Name   /   "+game.called(),"Back to CityWatch"],func(i,_a):
  [powers,looks.bind(true),looks.bind(false),game.moments.open,game.photo.open,game.name_menu.bind(func():game.menu("phone")),game.menu.bind("phone")][i].call())

func powers(branch=-1):
 var own=mine("powers")
 if branch<0:
  var opts=[]
  for b in 3:opts.append(BRANCHES[b]+"     "+"".join(POWERS[b].map(func(p):return "●" if p[0] in own else "○")))
  game.dialog("POWERS",["%d point%s to spend."%[points(),"" if points()==1 else "s"],"Rank up, clear hideouts and beat villains to earn more."],opts+["Back"],func(i,_a):
   if i<3:powers(i)
   else:menu())
  return
 var lines=[]
 var next=null
 for p in POWERS[branch]:
  if p[0] in own:lines.append("● "+p[1+hero.origin])
  elif next==null:next=p
 if next:lines=[next[1+hero.origin].to_upper()+"     "+next[3]]+lines
 else:lines.append("Everything here is yours.")
 var buy=["Unlock %s   /   1 point"%next[1+hero.origin]] if next and points()>0 else (["Not enough points yet"] if next else [])
 game.dialog(BRANCHES[branch],lines,buy+["Back"],func(_i,a):
  if a.begins_with("Unlock"):
   own.append(next[0])
   game.sfx.play("success")
   game.save()
   powers(branch)
  else:powers())

func looks(suit):
 var list=closet(suit)
 var d=game.city.data
 var owned=d.owned
 var now=int(mine("look") if suit else d.clothes)
 var opts=[]
 for i in list.size():
  var l=list[i]
  var free=i==0 or l[0] in owned
  opts.append(l[0]+("     wearing" if i==now else ("" if free else ("     $%d"%l[1] if l[1]>0 else "     clear every hideout"))))
 game.dialog("SUITS" if suit else "STREETWEAR",["$%d"%d.money],opts+["Back"],func(i,_a):
  if i>=list.size():
   menu()
   return
  var l=list[i]
  if i>0 and not l[0] in owned:
   if l[1]<0 and d.hideouts.size()<game.life.CAMP.CAMPS.size() or d.money<l[1]:
    game.sfx.play("block")
    return
   d.money-=maxi(0,l[1])
   owned.append(l[0])
   game.sfx.play("success")
  if suit:d.look[str(hero.origin)]=i
  else:
   # New clothes, new silhouette: people stop connecting the dots. Works once a day.
   if i!=now and d.disguised!=d.day:
    d.disguised=d.day
    d.suspicion=maxf(0,d.suspicion-15)
   d.clothes=i
  redress()
  game.save()
  looks(suit))

func redress():
 var o=hero.visual.outfit
 hero.visual.outfit=-1
 hero.visual.equip(o)

# ---------- team-ups ----------
# Someone you have met drops in on your super and adds their own.
func team_up():
 if friend or friend_rest>0:return
 var met=game.city.data.hero_relationships.keys().filter(func(k):return game.city.hero_network.partners.has(k) and game.city.hero_network.available(k))
 if met.is_empty():return
 friend_rest=45.0
 friend_time=0.0
 var who=met[randi()%met.size()]
 friend=preload("res://npc.gd").new()
 game.city.add_child(friend)
 friend.setup(690,who,-1,"res://assets/supporting/%s.glb"%who.replace(" ",""))
 friend.said.connect(game.city.speak)
 friend.position=hero.position+hero.visual.global_basis.x*2.2+Vector3.UP*9
 friend.rotation.y=hero.visual.rotation.y
 friend.set_meta("hit",false)
 friend.state="wait"
 friend.timer=1e9
 game.combo_label.text="TEAM-UP"
 game.combo_sub.text="WITH "+who.to_upper()
 game.combo_label.show()
 game.combo_sub.show()
 game.combo_time=maxf(game.combo_time,2.0)

func help(dt):
 friend_time+=dt
 var side=hero.position+hero.visual.global_basis.x*2.2
 var ground=maxf(hero.position.y-.9,0) if not hero.is_on_floor() else hero.position.y
 friend.position=friend.position.lerp(Vector3(side.x,ground,side.z),1-exp(-dt*7)) if friend_time<2.6 else friend.position+Vector3.UP*dt*22
 var p=friend.visual.player
 var clip="Punch" if friend_time>.7 and friend_time<1.6 else ("Fly" if friend_time<.5 or friend_time>2.5 else "Idle")
 if p.has_animation(clip) and p.current_animation!=clip:p.play(clip,.12)
 if friend_time>.95 and not friend.get_meta("hit"):
  friend.set_meta("hit",true)
  blast_near(12.0,4)
  if game.city.events.active=="villain":game.city.events.damage_villain(2)
  hero.fx.impact(friend.position,6.0)
  hero.shake=1.2
  game.sfx.play("boom",1.2)
  friend.say(["We make a good team!","Room for one more?","Heard you could use a hand."][randi()%3],2)
  game.moments.moment(friend.position,10.0,"side")
 if friend_time>3.8:
  friend.queue_free()
  friend=null
