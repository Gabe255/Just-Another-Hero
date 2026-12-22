extends Node3D
## Pedestrian built on the Civilian rig. Authored state machine, no external AI.
## States: walk, wait (crossing / bus / browsing), sit, phone, talk, react, flee, inside (hidden in a shop).
const AVATAR=preload("res://avatar.gd")
const TRAITS=["fan","nervous","skeptic","brave","busy","chatty"]
const SKIN=["6a4430","8d5a3b","c68a5e","e8b48c","543628","b07450","f0c6a4"]
const HAIR=["120c0a","2b1a12","5a3a1e","b88a4a","1a1a22","7a2e1e"]
const TOPS=["c94f4f","e0a33a","3f8f6f","5b6cc9","2c2f3a","d9d3c4","8a4fa8","2f7fa3","ef7b45"]
const PANTS=["2a2f45","4a4f5a","1f2433","6b5a44","38425e","2b2b2b"]
const STREET_MODELS=["RobberOlive","RobberBomber","RobberTrack","RobberPunk"]
# Crowd models.
const PEOPLE=["PedSuit","PedStudent","PedDress","PedCommuter","PedKid","PedPuffer","PedSport","PedCrop","PedElder","PedOveralls","PedTourist","PedJogger"]
# Bodies whose clothes have their own cut (blender/supporting/outfits.py): no backpack to hide, no coat to add on top.
const TAILORED=["PedSuit","PedDress","PedPuffer","PedSport","PedOveralls","PedCrop","PedTourist"]
# Named people who dress for themselves.
const BODY={"Jordan":"PedJordan","Dre":"PedSport","Nico":"PedSport","Juno":"PedCrop","Bex":"PedCrop","Gus":"PedOveralls","Dock worker":"PedOveralls","Rocco":"PedSuit","Walt":"PedTourist","Fan one":"PedDress"}
static func crowd_asset(seed_id:int)->String:
 var pick=PEOPLE[posmod(seed_id*7+3,PEOPLE.size())]
 return "res://assets/street_npcs/%s.glb"%pick
const WEAR=preload("res://assets/city/Wear.glb") # hats, hair, vests, coats: blender/environment/wear_kit.py
const FACE=["Glasses","Shades","Beard","Bandana","Headset","Headphones","Sweatband"] # sits on top of the hair they already have
const LOW=["Coat","Skirt","Apron"] # swing free of the legs, so they come off while somebody sits
# People with a job or a name. "Part:colour" puts it on, "-Surface" takes it off.
const NAMED={
 "Jordan":"Headset:e8742f",
 "Rosa":"HairBun:2b1a12 Glasses Apron:2f8f5a -Pack -Hood -String",
 "Theo":"Beanie:c9493f Beard:2b1a12 Apron:24524c -Pack -Hood -String",
 "Mr. Okafor":"HairShort:cfd2da Beard:cfd2da Glasses Apron:c9493f -Pack -Hood -String",
 "Dot":"HairPuffs:7a2e8e Headphones:ff4fae -Pack",
 "Nia":"HairAfro:1a1a22 Glasses Coat:f4f7fa -Pack -Hood -String",
 "Ines":"HairLong:5a2f1e Glasses Scarf:d8434a -Pack -Hood",
 "Professor":"HairShort:dcdfe6 Beard:dcdfe6 Glasses Coat:f4f4f8 Tie:8c1a34 -Pack -Hood -String",
 "Sgt. Park":"HairShort:3a3f4c VestPolice -Pack -Hood -String",
 "Nurse":"HairPony:5a3a1e MedicBag -Pack -Hood -String",
 "Dock worker":"HardHat:ffc93c VestSafety:ff7a2f -Pack -Hood",
 "Night guard":"CapPolice VestSafety:ffd23c -Pack -Hood",
 "Reporter":"HairBob:7a2e1e Coat:d8434a Tie:22407c -Pack -Hood -String",
 "Mika":"BallCap:ff4f6d HairPony:2b1a12 Apron:f4e4c1 -Pack -Hood -String",
 "Walt":"SunHat:8a6a44 Beard:cfd2da",
 "Remy":"HairLocs:2b1a12 Shades Scarf:d8434a -Pack -Hood -String",
 "Abel":"SunHat:d9c9a0 Glasses -Pack -Hood -String",
 "Rocco":"HairShort:cfd2da Beard:cfd2da",
 "Juno":"HairPuffs:1a1a22 Sweatband:ff4fae -Pack -Hood",
 "Tavi":"CapBack:45e0ff Shades -Pack -Hood",
 "Bex":"HairPony:ff4fae Headphones:ffd23c -Pack -Hood",
 "Mrs. Park":"HairBun:cfd2da Glasses Apron:d8434a -Pack -Hood -String",
 "Gus":"HardHat:ffc93c VestSafety:ff7a2f -Pack -Hood -String",
 "Odile":"HairBob:7a2e1e SunHat:8a4fa8 Apron:fbf4e2 -Pack -Hood -String",
 "Kit":"BeaniePom:ff7a2f HairLong:b88a4a -Pack -Hood",
 "Dre":"HairShort:1a1a22 Sweatband:d8434a -Pack -Hood -String",
 "Nico":"HairCrest:2b1a12 -Pack -Hood -String",
 "Big Sal":"BallCap:d8434a Beard:2b1a12 Apron:fbf4e2 -Pack -Hood -String",
 "Yogi":"HairBun:5a3a1e Sweatband:2ba7a5 -Pack -Hood -String",
 "Fan one":"HairPony:b88a4a","Fan two":"CapBack:3c8fff Glasses -Pack"}
const JOBS={2:"HairBun:2b1a12 MedicBag -Pack -Hood -String",3:"CapPolice VestPolice -Pack -Hood -String",4:"HelmetFire:e0392f VestSafety:c99a3a -Pack -Hood -String"}
static var parts={}
static var cloth={}
static var gone
var low=[]
var visual
var id=""
var traits=""
var manner=[1.0,1.0,0.0,1.0]
var state="walk"
var target=Vector3.ZERO
var path=[]
var speed=1.4
var timer=0.0
var memory={}
var focus=Vector3.ZERO
var phase=0.0
var stride=0.0
signal said(speaker,line,duration)
var last_line=""
var tier=0
var skip=0
var home=""
# Children can never be hurt, knocked down or targeted (design rule).
var child=false
var pose={}
var gaze=0.0
var sit_mix=0.0
var clock=0.0

func setup(seed_id:int, name_id:String, look:=-1, asset_path:String=""):
 clock=float(seed_id)*1.37 # desync idle motion without touching the shared RNG
 id=name_id
 var r=RandomNumberGenerator.new()
 r.seed=seed_id
 traits=TRAITS[r.randi()%TRAITS.size()]
 speed=r.randf_range(1.15,1.6)*(1.25 if traits=="busy" else 1.0)
 # Nobody walks quite like anybody else: [arm swing, hip sway, slouch, bounce]
 manner=[r.randf_range(.6,1.35),r.randf_range(.6,1.5),r.randf_range(-.03,.1),r.randf_range(.6,1.5)]
 visual=AVATAR.new()
 add_child(visual)
 if asset_path=="" and look==1:
  asset_path="res://assets/street_npcs/%s.glb"%STREET_MODELS[posmod(seed_id,STREET_MODELS.size())]
 var outfit=str(NAMED.get(name_id.capitalize() if name_id==name_id.to_upper() else name_id,JOBS.get(look,"")))
 if BODY.has(name_id):asset_path="res://assets/street_npcs/%s.glb"%BODY[name_id]
 var own=asset_path==""
 if own:asset_path="res://assets/street_npcs/%s.glb"%("PedStudent" if "Cap" in outfit or "H" in outfit and ("Hat" in outfit or "Helmet" in outfit) or "Beanie" in outfit else "PedCommuter")
 var custom=visual.equip_npc(asset_path)
 if not custom:visual.equip(AVATAR.CIVILIAN)
 child=custom and asset_path.ends_with("PedKid.glb")
 if child:
  traits="fan"
  speed*=.85
 # Navy = yoke and hood, Denim = jacket, Indigo = shirt, Cloth = trousers
 var colors={"Navy_Fabric":TOPS[r.randi()%TOPS.size()],"Cloth_Fabric":PANTS[r.randi()%PANTS.size()],
  "Denim_Fabric":TOPS[r.randi()%TOPS.size()],"Indigo_Fabric":(TOPS+["f4f0e4","f4f0e4","2b2b33"])[r.randi()%(TOPS.size()+3)],"Hair_Fabric":HAIR[r.randi()%HAIR.size()]}
 var skin=Color(SKIN[r.randi()%SKIN.size()])
 colors.merge({"Skin_Skin":skin.to_html(false),"Skin2_Skin":skin.darkened(.18).to_html(false),"Lip_Skin":skin.lerp(Color("8a2f3a"),.35).darkened(.12).to_html(false)})
 if look>=0:colors=look_for(look)
 var cut=asset_path.get_file().get_basename() in TAILORED
 if id=="Jordan":pass # his fit is his own, never recolored
 elif cut:
  if outfit=="":outfit=groom(r,asset_path)
  tint(tailor(r,asset_path.get_file().get_basename(),colors))
 elif look!=1 and "Ped" in asset_path and not child:
  if outfit=="" and "/Ped" in asset_path:outfit=pick_outfit(r,asset_path)
  if "Coat:" in outfit: # one garment: sleeves and collar match the skirt of the coat
   colors.Denim_Fabric=outfit.get_slice("Coat:",1).get_slice(" ",0)
   colors.Navy_Fabric=colors.Denim_Fabric
  colors.merge({"Hood_Fabric":colors.Navy_Fabric,"Pack_Fabric":TOPS[r.randi()%TOPS.size()],"Shoe_Fabric":["f4f4f8","2b2b33","c9493f","f4f4f8"][r.randi()%4]})
  if look>1:colors.Shoe_Fabric="1c1c24"
  tint(colors)
 elif not custom:tint(colors)
 visual.scale=Vector3.ONE*r.randf_range(.92,1.05)
 if look==-1 and not cut:visual.scale*=Vector3(r.randf_range(.88,1.03),1,r.randf_range(.9,1.03))
 if outfit=="" and child:outfit=pick_outfit(r,asset_path)
 if outfit!="":
  if "-Pack" in outfit and "Vest" not in outfit and look!=1 and not cut:outfit+=" Back:"+str(colors.Denim_Fabric)
  if look>1 or "Coat" in outfit or "Apron" in outfit or r.randf()<.6:outfit+=" -Rip"
  wear(outfit,colors.get("Hair_Fabric","2b1a12"))
 phase=r.randf()
 visual.face_clock=clock

## Fixed outfits for named characters (0 = Jordan, 1 = masked robber, 2 = medic, 3 = police, 4 = firefighter).
func look_for(which):
 match which:
  0:return {"Navy_Fabric":"e8742f","Cloth_Fabric":"f4e4c1","Denim_Fabric":"3a5a3a","Hair_Fabric":"0e0a08","Skin_Skin":"6b4430","Skin2_Skin":"6b4430","Lip_Skin":"6b4430"}
  1:return {"Navy_Fabric":"1c1c22","Cloth_Fabric":"b3242f","Denim_Fabric":"18181c","Hair_Fabric":"2b1d19","Skin_Skin":"9e7255","Skin2_Skin":"784c39","Lip_Skin":"805047"}
  2:return {"Navy_Fabric":"2a8a6a","Cloth_Fabric":"1f3a5a","Denim_Fabric":"f2f6f8","Indigo_Fabric":"2a8a6a","Hair_Fabric":"2b1a12","Skin_Skin":"c68a5e","Skin2_Skin":"c68a5e","Lip_Skin":"c68a5e"}
  3:return {"Navy_Fabric":"16203c","Cloth_Fabric":"18223f","Denim_Fabric":"2f57a6","Indigo_Fabric":"dfe6f2","Hair_Fabric":"120c0a","Skin_Skin":"8d5a3b","Skin2_Skin":"8d5a3b","Lip_Skin":"8d5a3b"}
  4:return {"Navy_Fabric":"3a3226","Cloth_Fabric":"b8862e","Denim_Fabric":"c99a3a","Indigo_Fabric":"2b2b33","Hair_Fabric":"2b1a12","Skin_Skin":"c68a5e","Skin2_Skin":"c68a5e","Lip_Skin":"c68a5e"}
 return {}

# Nobody in Westbrook dresses twice the same: hair, hat, glasses, coat, skirt, scarf and bags, by seed.
func pick_outfit(r,asset):
 var any=func(list):return list[r.randi()%list.size()]
 var tone=func():return any.call(TOPS+["f4e4c1","24306a","1f2433"])
 var on=[]
 if child:return any.call(["HairPuffs","HairBraids","HairAfro","BallCap:"+tone.call(),"BeaniePom:"+tone.call(),"","","CapBack:"+tone.call()])
 var old="Elder" in asset
 if "Student" in asset and r.randf()<.6:on.append(any.call(["Beanie:","BeaniePom:","BallCap:","CapBack:","SunHat:"])+tone.call())
 elif not old and r.randf()<.86:on.append(any.call(["HairLong","HairBun","HairPony","HairAfro","HairBob","HairLocs","HairBraids","HairPuffs","HairShort"]))
 if r.randf()<(.5 if old else .2):on.append("Glasses")
 elif r.randf()<.1:on.append("Shades")
 if r.randf()<.16:on.append("Beard")
 var kit=r.randf()
 if "Jogger" in asset:
  on.append("Sweatband:"+tone.call() if on.is_empty() else ("Headphones:"+tone.call() if kit<.5 else ""))
  return " ".join(on)+" -Pack -Hood"
 if kit<.22:on.append("Coat:"+tone.call()+" -Pack -Hood -String"+(" Tie:"+tone.call() if r.randf()<.5 else ""))
 elif kit<.42:on.append("Skirt:"+tone.call()+" -Pack"+(" -Hood" if r.randf()<.6 else ""))
 elif kit<.54:on.append("Scarf:"+tone.call()+" -Pack -Hood")
 elif kit<.64:on.append("Tote:"+tone.call()+" -Pack")
 elif kit<.84:on.append("-Pack"+(" -Hood -String" if r.randf()<.5 else ""))
 return " ".join(on)

# Clothes that were cut together get colored together: a suit is one cloth, a dress has one trim.
func tailor(r,body,c):
 var any=func(list):return list[r.randi()%list.size()]
 var main=Color(c.Denim_Fabric)
 var set={"Fold_Fabric":Color(c.Cloth_Fabric).darkened(.24).to_html(false)}
 match body:
  "PedSuit":
   main=Color(any.call(["33415f","2b2d38","6b5a44","5a6470","4a2f3a","2f4a44","b9a88a"]))
   set={"Cloth_Fabric":main.darkened(.08).to_html(false),"Fold_Fabric":main.darkened(.34).to_html(false),"Navy_Fabric":main.darkened(.22).to_html(false),
    "Indigo_Fabric":any.call(["f2f0ea","f2f0ea","cfe0f2","f2d9d3"]),"Crew_Fabric":any.call(["c9493f","e0a33a","2f7fa3","3f8f6f","1f2433"]),"Shoe_Fabric":any.call(["3a2219","17141a"])}
  "PedDress":
   main=Color(any.call(["e0564c","e0a33a","3f8f6f","5b6cc9","8a4fa8","ef7fa8","2ba7a5","f2e6c8"]))
   set={"Cloth_Fabric":main.to_html(false),"Indigo_Fabric":main.to_html(false),"Fold_Fabric":main.darkened(.2).to_html(false)}
   set["Navy_Fabric"]="fbf4e2" if main.get_luminance()<.72 else "c9493f"
   set["Shoe_Fabric"]=set.Navy_Fabric
  "PedPuffer":set.merge({"Navy_Fabric":main.darkened(.55).to_html(false),"Shoe_Fabric":any.call(["6b4a2c","2b2b33"])})
  "PedSport":set.merge({"Navy_Fabric":"ffffff" if main.get_luminance()<.6 else "1f2433","Shoe_Fabric":any.call(["d8434a","f4f4f8","ffd23c"])})
  "PedOveralls":
   main=Color(any.call(["e6c04a","c9493f","f2f0ea","3f8f6f","ef7b45"]))
   var denim=Color(any.call(["3d5a86","3d5a86","2f3f5c","7a5a3c"]))
   set={"Cloth_Fabric":denim.to_html(false),"Fold_Fabric":denim.darkened(.24).to_html(false),"Navy_Fabric":main.darkened(.18).to_html(false)}
  "PedCrop":set.merge({"Cloth_Fabric":any.call(["5d7fb0","2f3f5c","e8e4d8","1f2433"]),"Navy_Fabric":"f4e4c1","Indigo_Fabric":any.call(["1c1c22","f2f0ea"])},true)
  "PedTourist":set.merge({"Cloth_Fabric":any.call(["d9c7a0","e8e4d8","5a6470"]),"Navy_Fabric":"ffd23c","Indigo_Fabric":"fbf4e2"},true)
 if body in ["PedCrop","PedTourist"]:set["Fold_Fabric"]=Color(set.Cloth_Fabric).darkened(.2).to_html(false)
 set.merge({"Denim_Fabric":main.to_html(false),"Hair_Fabric":c.Hair_Fabric,"Brow_Fabric":c.Hair_Fabric,"Skin_Skin":c.Skin_Skin,"Skin2_Skin":c.Skin2_Skin,"Lip_Skin":c.Lip_Skin})
 return set

func groom(r,asset):
 var any=func(list):return list[r.randi()%list.size()]
 var on=[]
 if "Dress" in asset or "Crop" in asset:on.append(any.call(["HairLong","HairBun","HairPony","HairAfro","HairBob","HairLocs","HairBraids","HairPuffs"]))
 elif "Puffer" in asset and r.randf()<.5:on.append(any.call(["Beanie:","BeaniePom:"])+any.call(TOPS))
 elif "Tourist" in asset and r.randf()<.5:on.append("SunHat:d9c9a0")
 elif r.randf()<.75:on.append(any.call(["HairAfro","HairLocs","HairCrest","HairBraids","HairPony"]))
 if r.randf()<.22:on.append("Glasses")
 elif "Tourist" in asset or r.randf()<.12:on.append("Shades")
 if "Dress" not in asset and "Crop" not in asset and r.randf()<.22:on.append("Beard")
 if "Sport" in asset and r.randf()<.5:on.append("Sweatband:"+any.call(TOPS))
 return " ".join(on)

func wear(list,hair="2b1a12"):
 if parts.is_empty():
  var pack=WEAR.instantiate()
  for n in pack.get_children():parts[str(n.name)]=n.mesh
  pack.free()
  gone=ShaderMaterial.new()
  gone.shader=Shader.new()
  gone.shader.code="shader_type spatial;render_mode unshaded,shadows_disabled;void vertex(){VERTEX=vec3(0.);POSITION=vec4(9.,9.,9.,1.);}"
 var off=[]
 for item in list.split(" ",false):
  if item.begins_with("-"):
   off.append(item.substr(1)+"_Fabric")
   continue
  var id=item.get_slice(":",0)
  var tone=item.get_slice(":",1) if ":" in item else (hair if id.begins_with("Hair") or id=="Beard" else "ffffff")
  var on_head=id not in ["VestPolice","VestSafety","Apron","MedicBag","Coat","Skirt","Scarf","Tie","Tote","Back"]
  if id.begins_with("Hair"):off.append_array(["Hair_Fabric","Cap_Fabric"])
  elif on_head and id not in FACE:off.append("Cap_Fabric")
  var socket=BoneAttachment3D.new()
  socket.bone_name="Head" if on_head else "Spine2"
  visual.rig.add_child(socket)
  var n=MeshInstance3D.new()
  n.mesh=parts[id]
  n.material_override=dye(tone,id!="Glasses")
  n.visibility_range_end=70.0 if on_head else 45.0
  if child:n.scale=Vector3.ONE*1.06
  if id=="Headset":n.scale=Vector3(1.16,1.24,1.12)
  socket.add_child(n)
  if id in LOW:low.append(n)
 if visual.worn:
  visual.paint({},off)
  return
 for mi in visual.model.find_children("*","MeshInstance3D",true,false):
  if mi.mesh==null or mi.get_parent() is BoneAttachment3D:continue
  for i in mi.mesh.get_surface_count():
   if mi.mesh.surface_get_material(i) and str(mi.mesh.surface_get_material(i).resource_name) in off:mi.set_surface_override_material(i,gone)

static func dye(tone,ink=true):
 var key=tone+str(ink)
 if not cloth.has(key):
  var m=ShaderMaterial.new()
  m.shader=preload("res://assets/city/enamel.gdshader")
  m.set_shader_parameter("paint",Color(tone))
  if ink and not preload("res://patrol.gd").lite():
   m.next_pass=ShaderMaterial.new()
   m.next_pass.shader=preload("res://assets/art/shaders/comic_outline.gdshader")
   m.next_pass.set_shader_parameter("width_px",2.0)
  cloth[key]=m
 return cloth[key]

static var _tints={}
func tint(colors):
 if visual.worn:
  visual.paint(colors)
  return
 for mi in visual.model.find_children("*","MeshInstance3D",true,false):
  for i in mi.mesh.get_surface_count():
   var name=str(mi.mesh.surface_get_material(i).resource_name)
   if not colors.has(name):continue
   var key=name+colors[name]
   if not _tints.has(key):
    var m=mi.get_surface_override_material(i).duplicate()
    m.set_shader_parameter("albedo",Color(colors[name]))
    _tints[key]=m
   mi.set_surface_override_material(i,_tints[key])

func say(text,time=3.0):
 last_line=text
 visual.say(time)
 timer=maxf(timer,time) if state in ["talk","react"] else timer
 said.emit(self,text,time)

func go(points,next_speed=-1.0):
 path=points.duplicate()
 state="walk"
 if next_speed>0:speed=next_speed

func face(p,dt):
 var d=p-position
 d.y=0
 if d.length()>.05:rotation.y=lerp_angle(rotation.y,atan2(-d.x,-d.z),1-exp(-dt*8))

## Returns true when the current path is finished.
func tick(dt):
 var moving=0.0
 match state:
  "walk","flee":
   if path.is_empty():return true
   var goal=path[0]
   var d=goal-position
   d.y=0
   var v=(speed*2.6 if state=="flee" else speed)
   if d.length()<=v*dt+.05:
    position=Vector3(goal.x,position.y,goal.z)
    path.pop_front()
    if path.is_empty():
     if state=="flee":state="walk"
     return true
   else:
    position+=d.normalized()*v*dt
    face(goal,dt)
    moving=v
  "react","talk","phone":
   face(focus,dt)
   timer-=dt
   if timer<=0:
    state="walk"
    return path.is_empty()
  _:
   timer-=dt
   if state=="sit" or state=="wait":face(focus,dt)
   if timer<=0:
    state="walk"
    visible=true
    return path.is_empty()
 if tier<2:animate(dt,moving)
 return false

func animate(dt,v):
 skip=(skip+1)%(1 if tier==0 else 3)
 if skip!=0:return
 var step=dt*(1 if tier==0 else 3)
 visual.idle(step)
 stride=move_toward(stride,minf(v/1.65,1.0),step*6)
 var run=smoothstep(2.5,6,v)
 var hz=clampf(.52+v*.22,.66,2.15)
 phase=fposmod(phase+step*hz,1.0)
 var length=minf(.43,v*lerpf(.56,.31,run)/maxf(2*hz,.01))
 clock+=step
 var still=1.0-stride
 var breath=sin(clock*1.6)*still
 var shift=sin(clock*.45)*still*float(state!="sit") # slow weight shift while standing
 visual.bend("Spine",(.16*run+manner[2])*stride+(.2 if state=="flee" else 0.0)) # positive leans forward on the NPC rigs
 var sitting=state=="sit"
 var chat=visual.voice
 var attention=state in ["talk","react","phone","wait"]
 var concern=state=="flee" or (state=="react" and traits=="nervous")
 visual.expression=move_toward(visual.expression,-1.0 if concern else (1.0 if state=="react" else .0),step*6)
 var look=0.0
 if attention and (focus-position).length()>.1:
  look=clampf(wrapf(atan2(position.x-focus.x,position.z-focus.z)-rotation.y,-PI,PI),-.52,.52)
 gaze=lerpf(gaze,look,1-exp(-step*9))
 var nod=.065*chat*sin(clock*8.4)
 visual.bend("Neck",.21 if state=="phone" else nod,0,gaze*.3)
 visual.bend("Head",.04*sin(clock*.7)*still+nod+(.25 if state=="phone" else 0.0),.085*chat*sin(clock*3),gaze*.7+.09*sin(clock*.54)*still)
 var bounce=(.041+.025*run+.018*manner[3]*cos(TAU*(phase*2-lerpf(.56,.31,run))))*stride
 var beat=sin(phase*TAU)*stride
 visual.bend("Hips",0,.055*manner[1]*beat,-.13*beat)
 visual.bend("Spine1",-.02*breath-.07*chat,shift*.05-.045*manner[1]*beat,.23*manner[0]*beat+.05*chat)
 sit_mix=move_toward(sit_mix,1.0 if sitting else 0.0,step*4.0)
 for n in low:n.visible=sit_mix<.3
 for s in [-1,1]:
  var side=".L" if s==1 else ".R"
  var t=fposmod(phase+(.5 if s<0 else 0.0),1)
  var a=visual.leg_cycle(t,run,length,bounce)
  var thigh=a.x*stride
  var knee=a.y*stride
  var pump=cos(TAU*t)
  var shoulder=(pump*lerpf(.4*manner[0],.85,run)+.2*run)*stride
  var elbow=-stride*(lerpf(.32,1.3,run)-pump*lerpf(.18*manner[0],.4,run))
  if sitting:
   thigh=-1.5
   knee=1.5
   shoulder=-.25
   elbow=-.7
  if state=="phone" and s==1:
   shoulder=-1.15
   elbow=-1.9
  if state=="react" and traits=="fan":
   shoulder=-2.65+.24*sin(clock*12+s)
   elbow=-.2
  elif state=="react" and traits in ["skeptic","busy"]:
   shoulder=.2
   elbow=-1.6
  elif state=="react" and s==1:
   shoulder=-1.2
   elbow=-1.8
  if state=="flee":
   shoulder=(.9*cos(TAU*t))*stride
   elbow=-1.3
  if has_meta("armed") and state in ["flee","wait"]:
   if s==-1:
    # Gun hand: tucked up at the chest while running, raised at the hero when cornered.
    shoulder=-1.45 if state=="wait" else -.85
    elbow=-.12 if state=="wait" else -1.35
   elif state=="flee":
    shoulder=.6*cos(TAU*t)*stride # free arm pumps like a sprinter, no panicked flailing
    elbow=-1.0
  if state=="talk" or (chat>.1 and sitting):
   # Talking hands.
   shoulder=-.43+.22*sin(clock*3.1+s*1.7)
   elbow=-1.3+.25*sin(clock*2.3+s)
  if not sitting and stride<.5:
   thigh+=s*shift*.06
   knee+=maxf(0,s*shift)*.1
  var goal=[thigh,knee,shoulder,elbow]
  var last=pose.get(side,goal)
  for k in 4:
   var ease=1-exp(-step*(10+stride*(31 if k<2 else 12)))
   goal[k]=lerpf(last[k],goal[k],ease)
  pose[side]=goal
  thigh=goal[0]
  knee=goal[1]
  shoulder=goal[2]
  elbow=goal[3]
  visual.bend("UpLeg"+side,thigh,-.103*s*stride)
  visual.bend("Leg"+side,knee)
  visual.bend("Foot"+side,clampf(-thigh-knee+visual.foot_roll(t,run)*stride,-.8,.8) if not sitting else 0.0)
  var gesture=.08*chat*(1+sin(clock*4.6+s))
  visual.bend("UpperArm"+side,shoulder,(.04+gesture)*s)
  visual.bend("Hand"+side,gesture*.7,0,s*gesture)
  visual.bend("ForeArm"+side,elbow)
 visual.position.y=.9-.45*smoothstep(0,1,sit_mix)-bounce

func set_tier(t):
 if t==tier:return
 tier=t
 visual.visible=t<2

func remember(what,amount=1):
 memory[what]=memory.get(what,0)+amount
