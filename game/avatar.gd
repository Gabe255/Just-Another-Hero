extends Node3D
## The visual root rotates with the hero. Imported feet sit below the roll pivot.
const MODELS = [
 preload("res://assets/heroes/PoweredHuman.glb"),
 preload("res://assets/heroes/ArmoredHero.glb"),
 preload("res://assets/heroes/Civilian.glb")
]
const COMIC = preload("res://assets/art/comic_apply.gd")
const CIVILIAN = 2
const ARMORED = 1
const NPC_OUTFIT = 3

var model: Node3D
var rig: Skeleton3D
var player: AnimationPlayer
var outfit := -1
var phase := 0.0
var wing_time := 0.0
var helmet_time := 0.0
var helmet_open := false
var ids := {}
var axes := {}
var rotations := {}
var layers := {}
var stride := 0.0

func equip(which: int):
 if which == outfit: return
 _mount(MODELS[which].instantiate(), which)

# Optional NPC assets do not become mandatory imports or alter hero selection.
func equip_npc(path: String) -> bool:
 if path.is_empty() or not ResourceLoader.exists(path, "PackedScene"):return false
 var packed=load(path) as PackedScene
 if packed==null:return false
 var candidate=packed.instantiate() as Node3D
 if candidate==null:return false
 var rigs=candidate.find_children("*", "Skeleton3D", true, false)
 var players=candidate.find_children("*", "AnimationPlayer", true, false)
 if rigs.is_empty() or players.is_empty():
  candidate.free()
  return false
 if not players[0].has_animation("Idle"):
  candidate.free()
  return false
 for bone in ["Spine","UpLeg.L","UpLeg.R","Leg.L","Leg.R","Foot.L","Foot.R","UpperArm.L","UpperArm.R","ForeArm.L","ForeArm.R"]:
  if rigs[0].find_bone(bone)<0:
   candidate.free()
   return false
 _mount(candidate,NPC_OUTFIT)
 return true

# Props ride a bone (e.g. Pistol on GunHand / GunHolster). Returns the attachment; set bone_name to move it.
func attach(path: String, bone: String) -> BoneAttachment3D:
 if rig==null or rig.find_bone(bone)<0 or not ResourceLoader.exists(path):return null
 var socket=BoneAttachment3D.new()
 socket.bone_name=bone
 rig.add_child(socket)
 var prop=load(path).instantiate()
 socket.add_child(prop)
 COMIC.apply(prop,0.8)
 return socket

func _mount(next_model: Node3D, which: int):
 if model:
  remove_child(model)
  model.queue_free()
 outfit = which
 model = next_model
 model.position.y = -0.9
 model.rotation.y = PI
 add_child(model)
 COMIC.apply(model, 0.8)
 rig = model.find_children("*", "Skeleton3D", true, false)[0]
 player = model.find_children("*", "AnimationPlayer", true, false)[0]
 player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 ids.clear()
 axes.clear()
 rotations.clear()
 layers.clear()
 for i in rig.get_bone_count():
  var bone = rig.get_bone_name(i)
  ids[bone] = i
  axes[bone] = rig.get_bone_global_rest(i).basis.orthonormalized().get_rotation_quaternion()
 if which == ARMORED:
  # Both clips include full-body keys. Only sample the matching mechanical tracks.
  for clip in ["Wings","Unseal"]:
   var anim = player.get_animation(clip)
   layers[clip] = []
   for track in anim.get_track_count():
    var path = anim.track_get_path(track)
    if path.get_subname_count() == 0: continue
    var bone = String(path.get_subname(0))
    if (clip=="Wings" and bone.begins_with("Wing")) or (clip=="Unseal" and bone in ["Helmet","Hair"]):
     layers[clip].append([track,ids[bone]])
 reset_pose()

func reset_pose():
 phase = 0
 air_mix=0
 flight_mix=0
 brace=0
 gait="Idle"
 stride = 0
 smooth.clear()
 fight_mix = 0
 wing_time = 0
 helmet_time = 0
 helmet_open = false
 rotation = Vector3.ZERO
 position = Vector3.UP * 0.9
 rig.reset_bone_poses()
 player.play("Idle")
 player.advance(0)
 for bone in ids:
  rotations[bone] = rig.get_bone_pose_rotation(ids[bone])
 reset_physics_interpolation()

func sample_parts(clip: String, t: float):
 var anim = player.get_animation(clip)
 for item in layers[clip]:
  var track = item[0]
  var idx = item[1]
  match anim.track_get_type(track):
   Animation.TYPE_ROTATION_3D: rig.set_bone_pose_rotation(idx,anim.rotation_track_interpolate(track,t))
   Animation.TYPE_SCALE_3D: rig.set_bone_pose_scale(idx,anim.scale_track_interpolate(track,t))
   Animation.TYPE_POSITION_3D: rig.set_bone_pose_position(idx,anim.position_track_interpolate(track,t))

func idle(dt):
 # Loop the current clip unless another is queued (Blast/Hit then Hover).
 if player.current_animation_position+dt >= player.current_animation_length and player.get_queue().is_empty():
  player.seek(0.0,true)
 player.advance(dt)

func bend(bone: String, x: float, z: float=0.0, yaw: float=0.0):
 # Transform a model-space swing into this bone's local rest axes.
 var axis: Quaternion = axes[bone]
 var delta = Quaternion(Vector3.UP,yaw)*Quaternion(Vector3.RIGHT,x)*Quaternion(Vector3.BACK,z)
 var base: Quaternion = rotations[bone]
 rig.set_bone_pose_rotation(ids[bone],base*axis.inverse()*delta*axis)

func hand(side: String) -> Vector3:
 return joint("Hand."+side)

func joint(bone: String) -> Vector3:
 return rig.global_transform * rig.get_bone_global_pose(ids[bone]).origin

var air_mix:=0.0
var flight_mix:=0.0
var brace:=0.0
var gait:="Idle"
var fight_mix:=0.0
var dip:=0.0
var last_yaw:=0.0
var turn_lean:=0.0
var look_yaw:=0.0
var smooth:={}

# A planted foot travels backwards relative to the pelvis. The returning
# foot swings forward under a bent knee. The angle pair uses the rig's
# 38 cm thigh and 47 cm shin rather than a symmetric pendulum.
func leg_cycle(t: float,run: float,travel: float,depth: float) -> Vector2:
 var stance=lerpf(.56,.31,run)
 var return_t=clampf((t-stance)/(1-stance),0,1)
 var z=travel*(1-2*minf(t/stance,1)+2*smoothstep(0,1,return_t))
 var lift=sin(PI*return_t)*lerpf(.13,.42,run)
 var height=.85-depth-lift
 var reach=clampf(Vector2(z,height).length(),.11,.85)
 var knee=acos(clampf((reach*reach-.38*.38-.47*.47)/(2*.38*.47),-1,1))
 var thigh=-atan2(z,height)-atan2(.47*sin(knee),.38+.47*cos(knee))
 return Vector2(thigh,knee)

func animate(h,dt,boost,carrying):
 idle(dt)
 var speed=Vector2(h.velocity.x,h.velocity.z).length()
 var glide=h.state=="Glide"
 var soar=h.flying or glide
 var airborne=not h.is_on_floor() or soar
 var rolling=h.roll>0
 var run=smoothstep(2.5,7,speed)
 var turbo=smoothstep(9,23,speed)
 var dash=sin(PI*clampf(h.dash_time/.17,0,1))
 var land=smoothstep(0,.27,h.landing)
 var hit=h.combat.extension()
 var launcher=h.combat.move=="Launcher"
 var arm_side=h.combat.hand()
 var side_sign=1 if arm_side=="R" else -1
 var cock=maxf(h.combat.windup(),1.0 if h.lunge_time>0 else 0.0)
 var lunging=smoothstep(0,.06,h.lunge_time)
 var flinch=sin(PI*clampf(h.hurt/.34,0,1))
 var twist=side_sign*(hit*.42-cock*.26)
 var damp=1-exp(-dt*14)
 stride=move_toward(stride,0 if airborne or rolling else minf(speed/1.65,1),dt*8)
 flight_mix=move_toward(flight_mix,float(soar),dt*6)
 air_mix=move_toward(air_mix,float(airborne),dt*9)
 brace=move_toward(brace,float(h.guard),dt*13)
 fight_mix=move_toward(fight_mix,float(h.combat.move!="" or h.guard) if not airborne else 0.0,dt*(10 if h.combat.move!="" else 3))
 gait="Idle"
 if airborne:gait="Flight" if soar else "Jump"
 elif speed>.2:gait="Boost" if speed>11 else ("Run" if speed>3.5 else "Walk")
 if land>0:gait="Landing"
 if rolling:gait="Roll"
 if dash>0:gait="Dodge"
 var hz=clampf(.57+speed*.192,.68,2.08)+turbo*.96
 phase=fposmod(phase+dt*hz,1.0)
 var stride_length=minf(.55+.22*turbo,speed*lerpf(.56,.31,run)/maxf(2*hz,.01))
 var settle=(.024+.05*run+turbo*.012)*stride
 var drop=settle*(1+.5*cos(phase*TAU*2-1.4))
 var lean=flight_mix*(1.12 if glide else lerpf(.08,1.24,smoothstep(0,19,speed)))
 var roll_angle=-TAU*h.roll/.34 if rolling else 0.0
 rotation.x=roll_angle if rolling else lerp_angle(rotation.x,-lean,damp)
 # Lean into ground turns, proportional to how fast the body is turning at speed.
 var turn=wrapf(rotation.y-last_yaw,-PI,PI)/maxf(dt,.001)
 last_yaw=rotation.y
 turn_lean=lerpf(turn_lean,clampf(turn*.045*run*(1-air_mix),-.32,.32),1-exp(-dt*8))
 rotation.z=lerpf(rotation.z,-dash*h.dash_side*.55+h.bank*flight_mix+turn_lean,damp)
 # Eyes on the enemy during a fight.
 var want=0.0
 if h.lunge_to!=Vector3.ZERO and fight_mix>0:
  var to=h.lunge_to-h.position
  want=clampf(wrapf(atan2(-to.x,-to.z)-rotation.y,-PI,PI),-.8,.8)*fight_mix
 look_yaw=lerpf(look_yaw,want,1-exp(-dt*10))
 var breath=sin(h.clock*1.7)*(1-stride)*(1-air_mix)
 dip=maxf(0,dip-dt)
 var soft=sin(PI*dip/.2) if dip>0 else 0.0
 position.y=.9-.11*soft-drop-.42*land-.1*dash-.23*float(rolling)+.053*sin(h.clock*3.4)*flight_mix-.06*fight_mix*(1-stride)+(.1*hit if launcher else 0.0)
 var trunk=-.3*run*stride*(.55 if outfit==CIVILIAN else 1.0)-.14*turbo*stride-.2*dash-.67*land-.12*brace
 trunk=lerpf(trunk,-.5,lunging)
 trunk+=-.14*cock+(.24*hit if launcher else -.1*hit)+.5*flinch
 if rolling:trunk=-.43
 bend("Spine",trunk*.57)
 bend("Spine1",trunk*.43-.025*breath,0,twist+.13*stride*sin(phase*TAU))
 bend("Head",clampf(-trunk*.78-rotation.x*.68-.25*flinch,-.5,.83) if not rolling else -.64,0,-twist*.75+look_yaw)
 if outfit==ARMORED:
  wing_time=move_toward(wing_time,1.0 if soar else 0.0,dt*2.2)
  helmet_time=move_toward(helmet_time,1.0 if helmet_open else 0.0,dt*1.7)
  sample_parts("Wings",wing_time)
  sample_parts("Unseal",helmet_time)
 for s in [-1,1]:
  var side=".L" if s==1 else ".R"
  var t=fposmod(phase+(.5 if s<0 else 0.0),1)
  var angles=leg_cycle(t,run,stride_length,drop)
  var thigh=angles.x*stride
  var knee=angles.y*stride
  var shoulder=(.55*cos(TAU*t)*(.52+run)+.27*run)*stride
  var elbow=-stride*(.32+run*.85)
  var spread=.02
  var drift=sin(h.clock*3.4+s)*.09
  # Jump arc: tuck on the way up, reach the legs down and lift the arms for balance on the way down.
  var rise=smoothstep(-3.0,3.0,h.velocity.y)
  var up_leg=lerpf(-.38 if s==1 else -.12,-1.06 if s==1 else .24,rise)
  var up_arm=lerpf(-1.05+.2*s,-.48 if s==-1 else .46,rise)
  if h.length_limit>0 and s==1:up_arm=-2.68
  thigh=lerpf(thigh,lerpf(up_leg,(-.44 if s==1 else .03)*(1-lean*.67)+drift,flight_mix),air_mix)
  var hover_knee=(.55 if s==-1 else .12)*(1-lean)+sin(h.clock*1.3+s*1.6)*.12 # relaxed hover: one knee bent, slow leg sway
  knee=lerpf(knee,lerpf(lerpf(.42,1.07,rise),.32+drift-lean*.14+hover_knee,flight_mix),air_mix)
  shoulder=lerpf(shoulder,lerpf(up_arm,.24+drift if outfit==ARMORED else .39+drift,flight_mix),air_mix)
  elbow=lerpf(elbow,-.32+drift,air_mix)
  spread=lerpf(spread,.82 if glide else .27,air_mix)
  if land>0:
   thigh=lerpf(thigh,-1.85 if s>0 else -.15,land)
   knee=lerpf(knee,1.93,land)
   shoulder=lerpf(shoulder,.58 if s>0 else 1.59,land)
   elbow=lerpf(elbow,-.14,land)
   spread=lerpf(spread,.2,land)
  if rolling:
   thigh=-1.83
   knee=2.19
   shoulder=-.98
   elbow=-1.35
  # Dodge: legs split wide in a quick side-step.
  thigh-=soft*.38
  knee+=soft*.62
  thigh-=dash*(.42+s*.38)
  knee+=dash*.55
  spread+=dash*.35
  shoulder=lerpf(shoulder,-.77,brace)
  elbow=lerpf(elbow,-1.28,brace)
  spread=lerpf(spread,-.34,brace)
  # Fighting stance: lead leg forward, rear leg back, both knees soft.
  var lead=1.0 if (side==".L")==(arm_side=="R") else -1.0
  thigh=lerpf(thigh,-.36 if lead>0 else .22,fight_mix*(1-stride))
  knee=lerpf(knee,.42 if lead>0 else .3,fight_mix*(1-stride))
  # Dash-in: long lunge stride instead of the sprint cycle.
  thigh=lerpf(thigh,-.8 if lead>0 else .62,lunging)
  knee=lerpf(knee,.7 if lead>0 else .2,lunging)
  shoulder=lerpf(shoulder,-.62,fight_mix*(1-hit))
  elbow=lerpf(elbow,-1.75,fight_mix*(1-hit))
  spread=lerpf(spread,-.18,fight_mix*(1-hit))
  if h.combat.move!="":
   if arm_side==side.substr(1):
    shoulder=lerpf(shoulder,.42,cock*(1-hit))
    elbow=lerpf(elbow,-2.05,cock*(1-hit))
    shoulder=lerpf(shoulder,(-1.99 if launcher else -1.54)-trunk+lean,hit)
    elbow=lerpf(elbow,-.29 if launcher else -.05,hit)
    spread=lerpf(spread,-.23,hit)
   else:
    elbow=lerpf(elbow,-1.85,maxf(hit,cock))
    shoulder=lerpf(shoulder,-.7,maxf(hit,cock))
  if flinch>0:
   shoulder=lerpf(shoulder,-1.2,flinch*.6)
   elbow=lerpf(elbow,-1.9,flinch*.6)
  if carrying:
   shoulder=-2.86-trunk
   elbow=-.2
   spread=-.17
  # Ease every joint toward its target so state changes blend instead of snapping (rolls stay crisp).
  var pose=[thigh,knee,shoulder,elbow,spread]
  var rate=1.0 if rolling else 1-exp(-dt*24)
  var last=smooth.get(side,pose)
  for k in 5:pose[k]=lerpf(last[k],pose[k],rate)
  smooth[side]=pose
  bend("UpLeg"+side,pose[0])
  bend("Leg"+side,pose[1])
  bend("Foot"+side,clampf(-pose[0]-pose[1],-.83,.53)*(1-air_mix)+.52*flight_mix)
  bend("UpperArm"+side,pose[2],pose[4]*s)
  bend("ForeArm"+side,pose[3])
