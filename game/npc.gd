extends Node3D
## Pedestrian built on the Civilian rig. Authored state machine, no external AI.
## States: walk, wait (crossing / bus / browsing), sit, phone, talk, react, flee, inside (hidden in a shop).
const AVATAR=preload("res://avatar.gd")
const TRAITS=["fan","nervous","skeptic","brave","busy","chatty"]
const SKIN=["5a3a2a","8d5a3b","c68a5e","e8b48c","3f2a20","b07450"]
const HAIR=["120c0a","2b1a12","5a3a1e","b88a4a","1a1a22","7a2e1e"]
const TOPS=["c94f4f","e0a33a","3f8f6f","5b6cc9","2c2f3a","d9d3c4","8a4fa8","2f7fa3","ef7b45"]
const PANTS=["2a2f45","4a4f5a","1f2433","6b5a44","38425e","2b2b2b"]
const STREET_MODELS=["RobberOlive","RobberBomber","RobberTrack"]
# Crowd models; "" keeps a tinted Civilian rig for extra variety.
const PEOPLE=["PedCommuter","PedElder","PedJogger","PedStudent","PedKid",""]
static func crowd_asset(seed_id:int)->String:
 var pick=PEOPLE[posmod(seed_id*7+3,PEOPLE.size())]
 return "" if pick=="" else "res://assets/street_npcs/%s.glb"%pick
var visual
var id=""
var traits=""
var state="walk"
var target=Vector3.ZERO
var path=[]
var speed=1.4
var timer=0.0
var memory={}
var focus=Vector3.ZERO
var phase=0.0
var stride=0.0
var bubble
var tier=0
var skip=0
var home=""
# Children can never be hurt, knocked down or targeted (design rule).
var child=false
var pose={}
var clock=0.0

func setup(seed_id:int, name_id:String, look:=-1, asset_path:String=""):
 clock=float(seed_id)*1.37 # desync idle motion without touching the shared RNG
 id=name_id
 var r=RandomNumberGenerator.new()
 r.seed=seed_id
 traits=TRAITS[r.randi()%TRAITS.size()]
 speed=r.randf_range(1.15,1.6)*(1.25 if traits=="busy" else 1.0)
 visual=AVATAR.new()
 add_child(visual)
 if asset_path=="" and look==1:
  asset_path="res://assets/street_npcs/%s.glb"%STREET_MODELS[posmod(seed_id,STREET_MODELS.size())]
 var custom=visual.equip_npc(asset_path)
 if not custom:visual.equip(AVATAR.CIVILIAN)
 child=custom and asset_path.ends_with("PedKid.glb")
 if child:
  traits="fan"
  speed*=.85
 var colors={"Navy_Fabric":TOPS[r.randi()%TOPS.size()],"Cloth_Fabric":TOPS[r.randi()%TOPS.size()],
  "Denim_Fabric":PANTS[r.randi()%PANTS.size()],"Hair_Fabric":HAIR[r.randi()%HAIR.size()]}
 var skin=SKIN[r.randi()%SKIN.size()]
 for k in ["Skin_Skin","Skin2_Skin","Lip_Skin"]:colors[k]=skin
 if look>=0:colors=look_for(look)
 if not custom:tint(colors)
 visual.scale=Vector3.ONE*r.randf_range(.92,1.05)
 bubble=Label3D.new()
 add_child(bubble)
 bubble.position=Vector3(0,1.55 if child else 2.15,0)
 bubble.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 bubble.font_size=34
 bubble.outline_size=10
 bubble.pixel_size=.006
 bubble.no_depth_test=false
 bubble.visibility_range_end=18
 phase=r.randf()

## Fixed outfits for named characters (0 = Jordan, 1 = masked robber, 2 = medic).
func look_for(which):
 match which:
  0:return {"Navy_Fabric":"e8742f","Cloth_Fabric":"f4e4c1","Denim_Fabric":"3a5a3a","Hair_Fabric":"0e0a08","Skin_Skin":"6b4430","Skin2_Skin":"6b4430","Lip_Skin":"6b4430"}
  1:return {"Navy_Fabric":"1c1c22","Cloth_Fabric":"b3242f","Denim_Fabric":"18181c","Hair_Fabric":"2b1d19","Skin_Skin":"9e7255","Skin2_Skin":"784c39","Lip_Skin":"805047"}
  2:return {"Navy_Fabric":"f2f6f8","Cloth_Fabric":"2a8a6a","Denim_Fabric":"2a3a5a","Hair_Fabric":"2b1a12","Skin_Skin":"c68a5e","Skin2_Skin":"c68a5e","Lip_Skin":"c68a5e"}
 return {}

static var _tints={}
func tint(colors):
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
 bubble.text=text
 timer=maxf(timer,time) if state in ["talk","react"] else timer
 bubble.set_meta("until",Time.get_ticks_msec()+int(time*1000))

func go(points,next_speed=-1.0):
 path=points.duplicate()
 state="walk"
 if next_speed>0:speed=next_speed

func face(p,dt):
 var d=p-position
 d.y=0
 if d.length()>.05:rotation.y=lerp_angle(rotation.y,atan2(d.x,d.z),1-exp(-dt*8))

## Returns true when the current path is finished.
func tick(dt):
 if bubble.has_meta("until") and Time.get_ticks_msec()>int(bubble.get_meta("until")):bubble.text=""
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
 var hz=clampf(.57+v*.192,.68,2.08)
 phase=fposmod(phase+step*hz,1.0)
 var length=minf(.5,v*lerpf(.56,.31,run)/maxf(2*hz,.01))
 clock+=step
 var still=1.0-stride
 var breath=sin(clock*1.6)*still
 var shift=sin(clock*.45)*still*float(state!="sit") # slow weight shift while standing
 visual.bend("Spine",-.12*run*stride+(.18 if state=="flee" else 0.0)*-1.0)
 visual.bend("Spine1",-.02*breath,shift*.05)
 visual.bend("Head",.04*sin(clock*.7)*still,0,.12*sin(clock*.31)*still)
 var sitting=state=="sit"
 for s in [-1,1]:
  var side=".L" if s==1 else ".R"
  var t=fposmod(phase+(.5 if s<0 else 0.0),1)
  var a=visual.leg_cycle(t,run,length,.02*stride)
  var thigh=a.x*stride
  var knee=a.y*stride
  var shoulder=(.5*cos(TAU*t)*(.5+run)+.2*run)*stride
  var elbow=-stride*(.3+run*.8)
  if sitting:
   thigh=-1.5
   knee=1.5
   shoulder=-.25
   elbow=-.7
  if state=="phone" and s==1:
   shoulder=-1.15
   elbow=-1.9
  if state=="react" and traits=="fan":
   shoulder=-2.7+.25*sin(Time.get_ticks_msec()*.012+s)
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
  if has_meta("armed") and s==-1 and state in ["flee","wait"]:
   # Gun hand: held low while running, raised at the hero when cornered.
   shoulder=-1.45 if state=="wait" else -.45
   elbow=-.12 if state=="wait" else -.7
  if state=="talk":
   # Talking hands.
   shoulder=-.35+.18*sin(clock*3.1+s*1.7)
   elbow=-1.3+.25*sin(clock*2.3+s)
  if not sitting and stride<.5:
   thigh+=s*shift*.06
   knee+=maxf(0,s*shift)*.1
  var goal=[thigh,knee,shoulder,elbow]
  var last=pose.get(side,goal)
  var ease=1-exp(-step*9)
  for k in 4:goal[k]=lerpf(last[k],goal[k],ease)
  pose[side]=goal
  thigh=goal[0]
  knee=goal[1]
  shoulder=goal[2]
  elbow=goal[3]
  visual.bend("UpLeg"+side,thigh)
  visual.bend("Leg"+side,knee)
  visual.bend("Foot"+side,clampf(-thigh-knee,-.8,.5) if not sitting else 0.0)
  visual.bend("UpperArm"+side,shoulder,.04*s)
  visual.bend("ForeArm"+side,elbow)
 visual.position.y=(.9-.45 if sitting else .9)

func set_tier(t):
 if t==tier:return
 tier=t
 visual.visible=t<2
 bubble.visible=t<2

func remember(what,amount=1):
 memory[what]=memory.get(what,0)+amount
