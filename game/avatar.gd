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
 if model:
  remove_child(model)
  model.queue_free()
 outfit = which
 model = MODELS[which].instantiate()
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
 stride = 0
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
 if player.current_animation_position+dt >= player.current_animation_length:
  player.seek(0.0,true)
 player.advance(dt)

func bend(bone: String, x: float, z: float=0.0):
 # Transform a model-space swing into this bone's local rest axes.
 var axis: Quaternion = axes[bone]
 var delta = Quaternion(Vector3.RIGHT,x)*Quaternion(Vector3.BACK,z)
 var base: Quaternion = rotations[bone]
 rig.set_bone_pose_rotation(ids[bone],base*axis.inverse()*delta*axis)

func hand(side: String) -> Vector3:
 return rig.global_transform * rig.get_bone_global_pose(ids["Hand."+side]).origin

func animate(h,dt,boost,carrying):
 idle(dt)
 var speed = Vector2(h.velocity.x,h.velocity.z).length()
 var airborne = not h.is_on_floor() or h.flying
 var gliding = h.state=="Glide"
 var soar = h.flying or gliding
 var rolling = h.roll>0
 var reach = minf(1,h.blast_pose*7)
 var punch = clampf(h.cooldown*8,0,1) if h.queued=="strike" else 0.0
 var tilt = -1.13 if soar and (boost or gliding) else (-0.42 if soar and speed>2 else 0.0)
 if rolling:
  rotation.x = -TAU*h.roll/.34
 else:
  rotation.x = lerp_angle(rotation.x,tilt,minf(1,dt*10))
 stride = move_toward(stride,0 if airborne or rolling else minf(speed/5,1),dt*9)
 phase = fmod(phase+dt*minf(21,6+speed*1.05),TAU)
 position.y = .9 + stride*.055*abs(sin(phase))
 if soar: position.y += .04*sin(h.clock*3)
 if outfit==ARMORED:
  wing_time = move_toward(wing_time,1.0 if soar else 0.0,dt*2.2)
  helmet_time = move_toward(helmet_time,1.0 if helmet_open else 0.0,dt*1.7)
  sample_parts("Wings",wing_time)
  sample_parts("Unseal",helmet_time)
 for signum in [-1,1]:
  var side = ".L" if signum==1 else ".R"
  var cycle = signum*sin(phase)
  var thigh = -.63*cycle*stride
  var knee = (.15+.93*maxf(0,-signum*cos(phase)))*stride
  var shoulder = .62*cycle*stride
  var elbow = -.85*stride
  var spread = 0.0
  if airborne:
   thigh = -.72 if signum==1 else .06
   knee = .87
   spread = .68
   if soar:
    thigh = -.13 if signum==1 else .05
    knee = .23 if signum==1 else .08
    spread = .78 if gliding else .21
    shoulder = .27
   elif h.length_limit>0 and signum==1:
    shoulder = -2.65
    spread = 0
  if rolling:
   thigh = -1.49
   knee = 1.9
   shoulder = -.87
   elbow = -1.1
  if h.guard:
   shoulder = -.87
   elbow = -1.13
   spread = -.31
  var strike = reach if signum<0 else punch
  shoulder = lerpf(shoulder,-1.56,strike)
  elbow = lerpf(elbow,-.04,strike)
  spread = lerpf(spread,-.24,strike)
  if carrying:
   shoulder = -2.86
   elbow = -.2
   spread = -.17
  bend("UpLeg"+side,thigh)
  bend("Leg"+side,knee)
  bend("UpperArm"+side,shoulder,spread*signum)
  bend("ForeArm"+side,elbow)
 if soar:
  bend("Head",minf(.73,-rotation.x*.72))
