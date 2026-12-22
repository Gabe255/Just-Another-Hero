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
var mounted := func():pass # the hero's colors go back on whenever the body changes

func equip(which: int):
 if which == outfit: return
 _mount(MODELS[which].instantiate(), which)
 for m in model.find_children("*","MeshInstance3D",true,false):m.material_overlay=halo()

# Paper edge around the player, like a cut-out panel: a dark suit on a dark road still reads.
static var edge
static func halo():
 if edge==null:
  edge=ShaderMaterial.new()
  edge.shader=preload("res://assets/art/shaders/comic_rim.gdshader")
  edge.set_shader_parameter("ink",Color("fbf4e2"))
  edge.set_shader_parameter("width_px",3.2)
 return edge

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
 var garments=PEOPLE.get(path.get_file().get_basename(),[])
 if garments.is_empty():return true
 palette.resize(32)
 for i in garments.size():
  palette[i]=Color(Color(garments[i][1]),garments[i][2])
  worn.append(garments[i][0])
 cloth=ShaderMaterial.new()
 cloth.shader=preload("res://assets/art/shaders/people_toon.gdshader")
 cloth.next_pass=ShaderMaterial.new()
 cloth.next_pass.shader=preload("res://assets/art/shaders/people_outline.gdshader")
 cloth.next_pass.set_shader_parameter("width_px",.8)
 model.find_children("*","MeshInstance3D",true,false)[0].set_surface_override_material(0,cloth)
 paint({})
 return true

# Welded street people: recolour garments by name, take the ones in `off` away.
const PEOPLE=preload("res://assets/street_npcs/people.gd").TABLE
var palette=PackedColorArray()
var worn=[]
var cloth
func paint(colors,off=[]):
 for i in worn.size():
  if colors.has(worn[i]):palette[i]=Color(Color(colors[worn[i]]),palette[i].a)
  if worn[i] in off:palette[i].a=0
 for m in [cloth,cloth.next_pass]:m.set_shader_parameter("palette",palette)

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
 palette.clear()
 worn.clear()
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
 mounted.call()

var gesture=preload("res://gestures.gd").new()
var skid:=0.0 # heels dug in after a sprint
var spark:=0.0 # and the shove off the line
var bored:=0.0

# Small stuff on the move is a swipe, standing still it's a proper crouch.
func grab(h):gesture.start("snatch" if Vector2(h.velocity.x,h.velocity.z).length()>2.0 or not h.is_on_floor() else "pickup")

func reset_pose():
 gesture.stop()
 skid=0
 bored=0
 phase = 0
 turn_lean=0
 last_yaw=0
 look_yaw=0
 dip=0
 lift_time=0
 was_flying=false
 face_clock=.32
 speech=0
 voice=0
 expression=0
 air_mix=0
 flight_mix=0
 brace=0
 gait="Idle"
 stride = 0
 smooth.clear()
 fight_mix = 0
 barrel = 0
 flare = 0
 last_speed = 0
 position.z = 0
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
 update_face(dt)

var lift_time:=0.0
var was_flying:=false
var face_clock:=0.0
var speech:=0.0
var voice:=0.0
var expression:=0.0

func say(duration:float):
 speech=duration
 voice=0

func update_face(dt):
 face_clock+=dt
 if not ids.has("FaceEyes"):return
 speech=maxf(0,speech-dt)
 voice=move_toward(voice,1.0 if speech>0 else 0.0,dt*12)
 var beat=fposmod(face_clock,3.73)
 var blink=smoothstep(0,.065,beat)*(1.0-smoothstep(.068,.156,beat))
 var lid=1.0-.91*blink
 rig.set_bone_pose_scale(ids.FaceEyes,Vector3(1,lid,1))
 var syllable=voice*maxf(0,sin(face_clock*25)+.4*sin(face_clock*41))
 var arch=voice*(.55+.45*sin(face_clock*6))
 for key in ["FaceBrowL","FaceBrowR"]:
  var side=1 if key=="FaceBrowL" else -1
  if not ids.has(key):continue # under a hat, bandana or beard
  var i=ids[key]
  var lift=arch*(.009 if side>0 else .003)+expression*.004
  rig.set_bone_pose_position(i,rig.get_bone_rest(i).origin+Vector3.UP*lift)
  rig.set_bone_pose_rotation(i,Quaternion(Vector3.BACK,-side*(.16*arch+.1*expression)))
 if not ids.has("FaceMouth"):return
 var mouth=ids.FaceMouth
 rig.set_bone_pose_scale(mouth,Vector3(1.0-.22*syllable,1+1.24*syllable,1))
 rig.set_bone_pose_position(mouth,rig.get_bone_rest(mouth).origin+Vector3.DOWN*.002*syllable)
 rig.set_bone_pose_rotation(mouth,Quaternion(Vector3.BACK,.065*voice+.08*expression))

# Small asymmetric beats keep the speaker readable in an over-the-shoulder shot.
func converse():
 var nod=voice*sin(face_clock*9)
 bend("Neck",.055*nod)
 bend("Head",.06*nod,-.085*voice,.09*sin(face_clock*3)*voice)
 bend("Spine1",-.07*voice,0,.08*voice)
 bend("UpperArm.R",-.43*voice,-.14*voice)
 bend("ForeArm.R",(-1.1+.28*sin(face_clock*6))*voice)

# Super: powered lifts both fists overhead and rips them down and out; armor squares up and opens both palms.
func power(mix,out):
 for s in [-1,1]:
  var side=".L" if s==1 else ".R"
  var gather=[-2.75,-.9,-.12] if outfit!=ARMORED else [-.35,-2.0,.35]
  var open=[-.75,-.12,1.15] if outfit!=ARMORED else [-1.55,-.05,.16]
  var a=[lerpf(gather[0],open[0],out),lerpf(gather[1],open[1],out),lerpf(gather[2],open[2],out)]
  bend("UpperArm"+side,a[0]*mix,s*a[2]*mix)
  bend("ForeArm"+side,a[1]*mix)
  bend("UpLeg"+side,(-.75 if s==1 else .15)*mix*(1-.6*out),-s*.14*mix)
  bend("Leg"+side,(1.25 if s==1 else .55)*mix*(1-.55*out))
 bend("Spine",lerpf(-.28,.2,out)*mix)
 bend("Head",lerpf(-.35,.05,out)*mix)

# Stopping something enormous: palms out, front knee deep, back leg locked, everything shaking.
func push(mix,strain):
 var shiver=sin(face_clock*47)*.025*strain
 for s in [-1,1]:
  var side=".L" if s==1 else ".R"
  bend("UpperArm"+side,(-1.62+.14*strain+shiver)*mix,s*.1*mix)
  bend("ForeArm"+side,(-.34+.2*strain)*mix)
  bend("UpLeg"+side,(-1.0 if s==1 else .62)*mix,-s*.1*mix)
  bend("Leg"+side,(1.12 if s==1 else .28)*mix)
 bend("Spine",(.34+.16*strain+shiver)*mix)
 bend("Head",(-.34+.2*strain)*mix)

# Silent takedown, laid over the current pose: both arms around him, or one palm pressing him down after a drop.
func subdue(mix,drop):
 for s in [-1,1]:
  var side=".L" if s==1 else ".R"
  if drop and s==1:continue
  bend("Shoulder"+side,0,0,0)
  bend("UpperArm"+side,lerpf(0,-1.15 if drop else -1.5,mix),s*lerpf(.12,-.3,mix))
  bend("ForeArm"+side,lerpf(0,-.2 if drop else -1.05,mix),0)
 if not drop:bend("Spine",.22*mix,0)

func bend(bone: String, x: float, z: float=0.0, yaw: float=0.0):
 # Transform a model-space swing into this bone's local rest axes.
 var axis: Quaternion = axes[bone]
 var delta = Quaternion(Vector3.UP,yaw)*Quaternion(Vector3.RIGHT,x)*Quaternion(Vector3.BACK,z)
 var base: Quaternion = rotations[bone]
 rig.set_bone_pose_rotation(ids[bone],base*axis.inverse()*delta*axis)

# Turn the legs under a chest that keeps facing where it was, on top of whatever clip is playing.
func hips(yaw):
 var way=Quaternion(Vector3.UP,yaw)
 var above=axes.Hips*rotations.Hips.inverse()
 var was=rig.get_bone_pose_rotation(ids.Hips)
 var world=above*was
 rig.set_bone_pose_rotation(ids.Hips,above.inverse()*way*world)
 rig.set_bone_pose_rotation(ids.Spine,world.inverse()*way.inverse()*world*rig.get_bone_pose_rotation(ids.Spine))

func hand(side: String) -> Vector3:
 return joint("Hand."+side)

func joint(bone: String) -> Vector3:
 return rig.global_transform * rig.get_bone_global_pose(ids[bone]).origin

var air_mix:=0.0
var climb:=0.0 # where he is in the hand-over-hand
var climb_mix:=0.0
var scale_mix:=0.0 # running straight up a wall
var leap:=0.0 # how much of a running jump this one is
var lead:=1 # which knee goes up
var aloft:=false
var flight_mix:=0.0
var brace:=0.0
var sneak_mix:=0.0
var splay:=0.0
var gait:="Idle"
var fight_mix:=0.0
var dip:=0.0
var last_yaw:=0.0
var turn_lean:=0.0
var look_yaw:=0.0
var smooth:={}
var barrel:=0.0
var barrel_side:=1.0
var flare:=0.0
var last_speed:=0.0

# A planted foot travels backwards relative to the pelvis. The returning
# foot swings forward under a bent knee. The angle pair uses the rig's
# 38 cm thigh and 47 cm shin rather than a symmetric pendulum.
func leg_cycle(t: float,run: float,travel: float,depth: float) -> Vector2:
 var stance=lerpf(.56,.31,run)
 var return_t=clampf((t-stance)/(1-stance),0,1)
 var z=travel*(1-2*minf(t/stance,1)+2*smoothstep(0,1,return_t))
 # Quick heel lift on toe-off, then extend before the foot returns to the street.
 var lift=sin(PI*return_t)*lerpf(.11,.37,run)*(1.0+.45*run*cos(PI*return_t))
 lift+=.07*push_off(t,stance)
 var height=.85-depth-lift
 var reach=clampf(Vector2(z,height).length(),.11,.85)
 var knee=acos(clampf((reach*reach-.38*.38-.47*.47)/(2*.38*.47),-1,1))
 var thigh=-atan2(z,height)-atan2(.47*sin(knee),.38+.47*cos(knee))
 return Vector2(thigh,knee)

# 0..1 as the weight rolls off the heel and out through the toes.
func push_off(t,stance):return smoothstep(stance*.55,stance,t)*(1-smoothstep(stance,stance+.16,t))

# How far to tip the foot: toes up as the heel lands, heel up as the toes push.
func foot_roll(t,run):
 var stance=lerpf(.56,.31,run)
 return lerpf(.62,.5,run)*push_off(t,stance)-lerpf(.34,.16,run)*(smoothstep(.86,.97,t)+1-smoothstep(0,.09,t))

# Put the end of a limb on a point in the world. pole is the way the elbow or knee should poke out.
func grip(upper,lower,tip,to:Vector3,pole:Vector3,w:=1.0):
 var here=rig.global_transform.affine_inverse()
 to=here*to
 var a=rig.get_bone_global_pose(ids[upper])
 var b=rig.get_bone_global_pose(ids[lower])
 var c=rig.get_bone_global_pose(ids[tip]).origin
 var la=a.origin.distance_to(b.origin)
 var lb=b.origin.distance_to(c)
 var gap=to-a.origin
 var far=clampf(gap.length(),absf(la-lb)+.02,la+lb-.004)
 var way=gap.normalized()
 var along=clampf((la*la+far*far-lb*lb)/(2*la*far),-1,1)
 var out=(here.basis*pole).slide(way).normalized()
 var bend_at=a.origin+way*la*along+out*la*sqrt(1-along*along)
 turn(upper,a,Quaternion((b.origin-a.origin).normalized(),(bend_at-a.origin).normalized()),w)
 b=rig.get_bone_global_pose(ids[lower])
 c=rig.get_bone_global_pose(ids[tip]).origin
 turn(lower,b,Quaternion((c-b.origin).normalized(),(a.origin+way*far-b.origin).normalized()),w)

func turn(bone,now:Transform3D,by:Quaternion,w:float):
 var above=rig.get_bone_global_pose(rig.get_bone_parent(ids[bone])).basis.get_rotation_quaternion()
 var goal=above.inverse()*(by*now.basis.get_rotation_quaternion())
 rig.set_bone_pose_rotation(ids[bone],rig.get_bone_pose_rotation(ids[bone]).slerp(goal,w))

# Hand over hand: each hand and foot keeps hold of the same spot on the wall while the body goes up past it,
# then swings off and reaches for the next one.
const HOLD=.56
const REACH=.76
var crawl_way=Vector2(0,1) # along the wall: x sideways, y up
func scramble(h,w):
 var n=h.cling if h.cling!=Vector3.ZERO else (h.get_wall_normal() if h.is_on_wall() else visual_back())
 if absf(n.y)>.4:return
 var face=h.position-n*.33
 var across=Vector3.UP.cross(n)
 for s in [-1,1]:
  var side=".L" if s==1 else ".R"
  for limb in 2:
   var t=fposmod(climb+(.5 if (s<0)!=(limb==1) else 0.0),1)
   var swing=smoothstep(0,1,(t-HOLD)/(1-HOLD))
   var y=(1-t/HOLD if t<HOLD else swing)*REACH
   var spot=face+n*(.03+.17*sin(PI*swing))+across*(y-REACH*.5)*crawl_way.x
   y=lerpf(REACH*.5,y,absf(crawl_way.y))
   if limb==0:
    grip("UpperArm"+side,"ForeArm"+side,"Hand"+side,spot-across*s*.25+Vector3.UP*(1.2+y),-across*s*.8+n*.5-Vector3.UP*.6,w)
   else:
    grip("UpLeg"+side,"Leg"+side,"Foot"+side,spot+n*.07-across*s*.19+Vector3.UP*(.02+y*.85),-across*s*.9-n*.5+Vector3.UP*.3,w)

func visual_back():return global_basis.z.slide(Vector3.UP).normalized()

func animate(h,dt,boost,carrying):
 idle(dt)
 var speed=Vector2(h.velocity.x,h.velocity.z).length()
 var glide=h.state=="Glide"
 var soar=h.flying or glide
 var walling=h.state=="WallRun"
 var airborne=(not h.is_on_floor() or soar) and not walling # wall runs use the running legs
 var rolling=h.roll>0
 var run=smoothstep(2.5,7,speed)
 var turbo=smoothstep(9,23,speed)
 var dash=sin(PI*clampf(h.dash_time/.17,0,1))
 # Compress into the landing over four physics ticks, then rise out of it.
 var land=smoothstep(0,.30,h.landing)*smoothstep(0,.065,.396-h.landing)
 if soar and not was_flying and not glide:lift_time=.37
 if not soar:lift_time=0
 var takeoff=sin(PI*lift_time/.37)
 lift_time=maxf(0,lift_time-dt)
 was_flying=soar
 var hit=h.combat.extension()
 var launcher=h.combat.move=="Launcher"
 var arm_side=h.combat.hand()
 var side_sign=1 if arm_side=="R" else -1
 var cock=maxf(h.combat.windup(),1.0 if h.lunge_time>0 else 0.0)
 var lunging=smoothstep(0,.06,h.lunge_time)
 var flinch=sin(PI*clampf(h.hurt/.34,0,1))
 var blast=h.combat.ranged()
 var pulse=h.combat.move=="Pulse"
 var comet=h.combat.move=="Comet"
 var counter=h.combat.move=="Counter"
 var hook=h.combat.move=="Hook"
 var kicking=h.combat.kicking()
 var spin=h.combat.move=="Spin"
 var backfist=h.combat.move=="Backfist"
 var elbowing=h.combat.move=="Elbow"
 var kneeing=h.combat.move=="Knee"
 var round_kick=h.combat.move=="Roundhouse"
 var axe=h.combat.move=="Axe"
 # How much of the body goes with it. Feet have to be on the ground to push off.
 var commit=0.0 if airborne or blast or pulse or comet or kicking or h.combat.move=="" else (.6 if h.combat.move=="Jab" else 1.0)
 var hop=.3*sin(PI*clampf(h.combat.elapsed/.36,0,1)) if (spin or axe) and not airborne else 0.0
 var recoil=0.0
 if blast:recoil=smoothstep(.065,.13,h.combat.elapsed)*(1.0-smoothstep(.13,.28,h.combat.elapsed))
 var twist=side_sign*(hit*(.33 if blast else .52)-cock*.25)
 if pulse:
  twist=0.
  recoil=1.27*smoothstep(.105,.17,h.combat.elapsed)*(1.-smoothstep(.17,.36,h.combat.elapsed))
 if counter:twist=.71*hit-.45*cock
 if hook:twist=.8*hit-.6*cock
 if kicking:twist=-side_sign*.3*hit
 if backfist:twist=side_sign*(1.05*hit-.75*cock)
 if elbowing:twist=side_sign*(1.05*hit-.55*cock)
 twist+=side_sign*.16*commit*hit
 if comet:twist=.53*hit-.32*cock
 if ids.has("MaskLenses"):
  var focus=maxf(brace,maxf(hit,flinch))
  rig.set_bone_pose_scale(ids.MaskLenses,Vector3(1,1.0-.37*focus,1))
 expression=move_toward(expression,-maxf(flinch,brace),dt*6)
 var damp=1-exp(-dt*14)
 stride=move_toward(stride,0 if airborne or rolling else minf(speed/1.65,1),dt*8)
 flight_mix=move_toward(flight_mix,float(soar),dt*6)
 air_mix=move_toward(air_mix,float(airborne),dt*9)
 brace=move_toward(brace,float(h.guard),dt*13)
 # Fists stay up between punches while someone is still squaring up to you.
 var squared=float(h.combat.move!="" or h.guard)
 if h.lock_time>2.0 and h.position.distance_to(h.lock)<6:squared=maxf(squared,.8*(1-run))
 fight_mix=move_toward(fight_mix,squared if not airborne else 0.0,dt*(10 if h.combat.move!="" else 3))
 gait="Idle"
 if airborne:gait="Flight" if soar else "Jump"
 elif speed>.2:gait="Boost" if speed>11 else ("Run" if speed>3.5 else "Walk")
 if land>0:gait="Landing"
 if rolling:gait="Roll"
 if dash>0:gait="Dodge"
 var hz=clampf(.52+speed*.22,.66,2.15)+turbo*.95
 if speed>.12:phase=fposmod(phase+dt*hz,1.0)
 # Up a wall at speed: feet on the bricks, body hung out behind them.
 var scaling=h.climbing and boost and h.velocity.y>6
 climb_mix=move_toward(climb_mix,float(h.climbing and not scaling),dt*8)
 scale_mix=move_toward(scale_mix,float(scaling),dt*7)
 # Hands move only as far as he does, in whichever direction he's going. Hanging still, they hold still.
 var along=Vector2(h.velocity.dot(Vector3.UP.cross(h.cling)),h.velocity.y)
 if h.climbing and along.length()>.4:crawl_way=crawl_way.lerp(Vector2(along.x,absf(along.y))/(absf(along.x)+absf(along.y)),1-exp(-dt*12))
 climb=fposmod(climb+along.length()*(-1.0 if along.y<-.4 and absf(along.y)>absf(along.x) else 1.0)*dt*HOLD/REACH*float(h.climbing),1.0)
 if scaling:
  phase=fposmod(phase+dt*2.5,1.0)
  stride=move_toward(stride,1.0,dt*16)
  run=1.0
  speed=maxf(speed,12.0)
 if airborne and not aloft and not soar:
  leap=smoothstep(7.5,15,speed)
  lead=-1 if phase<.5 else 1
 aloft=airborne
 var stride_length=minf(.43+.16*turbo,speed*lerpf(.56,.31,run)/maxf(2*hz,.01))
 var support=cos(TAU*(phase*2-lerpf(.56,.31,run)))
 var drop=stride*(.041+.025*run+(.015+.044*run)*support)
 sneak_mix=move_toward(sneak_mix,(1.45 if h.crouched else float(h.sneak))*float(not airborne and h.combat.move==""),dt*6)
 drop+=.87*(1-cos(.69*sneak_mix))
 var swing=sin(TAU*(phase+.07))*stride*(1.0-fight_mix)
 var rock=.038*swing*(1-run)
 position.x=rock
 # Spinning kick: one full turn through the hips that finishes on the hit.
 var whirl=TAU*smoothstep(0,h.combat.MOVES.Spin[0]+.03,h.combat.elapsed) if spin else 0.0
 if round_kick:whirl=lerpf(-.95,.55,smoothstep(.2,1.0,h.combat.elapsed/h.combat.MOVES.Roundhouse[0]))*maxf(cock,hit)
 whirl+=side_sign*.22*commit*hit
 gesture.give_way(h.combat.move!="" or h.guard or h.lunge_time>0,airborne or speed>3)
 var g=gesture.step(dt)
 var gw=0.0
 var gl=0.0 # legs only join in when they aren't busy walking
 if g:
  gw=g[0]
  gl=gw*(1-air_mix)*(1.0 if gesture.kind in gesture.WHOLE else 1-stride)
 # Flight reads its own motion: bodies curl into turns and flare back to brake.
 var accel=(speed-last_speed)/maxf(dt,.001)
 last_speed=speed
 var planted=not airborne and not rolling and not h.climbing and land<=0
 if planted and accel<-45 and speed+absf(accel)*dt>8 and h.combat.move=="" and h.lunge_time<=0:skid=1.0
 skid=maxf(0,skid-dt/.38) if planted else 0.0
 spark=lerpf(spark,clampf(accel/70.0,0,1) if planted and speed<14 else 0.0,1-exp(-dt*11))
 var dig=sin(PI*sqrt(skid))*(1-.6*float(h.steer>.2)) if skid>0 else 0.0
 # Nobody stands perfectly still.
 bored=bored+dt if planted and speed<.1 and h.combat.move=="" and not h.guard and fight_mix<.05 and not carrying and h.act.is_empty() else 0.0
 if bored>7.0 and gesture.kind=="":
  bored=randf_range(-4.0,0.0)
  gesture.start(["fists","roll"].pick_random())
 flare=lerpf(flare,clampf(-accel/45.0,0,1)*flight_mix*float(speed>1.5),1-exp(-dt*7))
 var curl_in=clampf(h.bank,-.8,.8)*flight_mix
 var float_on=sin(h.clock*2.1)*flight_mix
 bend("Hips",-.05*float_on,rock*1.5,-(.15-.04*run)*swing+whirl)
 var cruise=smoothstep(3,17,speed)*flight_mix
 var rocket=smoothstep(20,32,speed)*flight_mix # flat out: everything in one line
 var lean=flight_mix*(1.12 if glide else lerpf(.08,.98,smoothstep(0,19,speed))+.28*rocket)-.75*flare
 # Going up, he points up. The body follows where he's headed.
 if soar and not glide and h.velocity.y>2:
  lean=lerpf(lean,clampf(PI/2-.2-asin(h.velocity.y/maxf(h.velocity.length(),.01)),.02,1.4),smoothstep(3,14,h.velocity.y)*flight_mix)
 var dive=smoothstep(6,20,-h.velocity.y)*flight_mix
 lean+=.45*dive
 if comet:
  lean=lerpf(lean,.58 if outfit==ARMORED else .87,maxf(cock,hit)*(1.-.83*hit))
 lean+=.12*takeoff-.2*recoil
 var roll_angle=-TAU*h.roll/.34 if rolling else 0.0
 rotation.x=roll_angle if rolling else lerp_angle(rotation.x,-lean+1.2*scale_mix,damp)
 if h.trick_time>0 and h.trick==1:rotation.x=-lean-TAU*smoothstep(0,1,1-h.trick_time/h.TRICK_LENGTH)
 # Lean into ground turns, proportional to how fast the body is turning at speed.
 var turn=wrapf(rotation.y-last_yaw,-PI,PI)/maxf(dt,.001)
 last_yaw=rotation.y
 turn_lean=lerpf(turn_lean,clampf(turn*.045*run*(1-air_mix),-.32,.32),1-exp(-dt*8))
 var vault=sin(PI*clampf(1-h.vault_time/.34,0,1)) if h.vault_time>0 else 0.0
 if barrel>0:barrel=maxf(0,barrel-dt/.46)
 if soar and h.dash_time>.12 and barrel<=0: # an air dodge is a barrel roll
  barrel=1
  barrel_side=signf(h.dash_side) if absf(h.dash_side)>.1 else (1.0 if h.bank>=0 else -1.0)
 if barrel>0:
  if not soar:barrel=0
  rotation.z=-barrel_side*TAU*smoothstep(0,1,1-barrel)
 elif h.trick_time>0 and h.trick==2:rotation.z=TAU*smoothstep(0,1,1-h.trick_time/h.TRICK_LENGTH)
 else:rotation.z=lerpf(wrapf(rotation.z,-PI,PI),-dash*h.dash_side*.55+h.bank*flight_mix+turn_lean+(-h.wall_side*.42 if walling else 0.0)+.32*vault,damp)
 # Eyes on the enemy during a fight.
 var want=0.0
 if h.lunge_to!=Vector3.ZERO and fight_mix>0:
  var to=h.lunge_to-h.position
  want=clampf(wrapf(atan2(-to.x,-to.z)-rotation.y,-PI,PI),-.8,.8)*fight_mix
 look_yaw=lerpf(look_yaw,want,1-exp(-dt*10))
 var breath=sin(h.clock*1.7)*(1-stride)*(1-air_mix)
 dip=maxf(0,dip-dt)
 var soft=sin(PI*dip/.2) if dip>0 else 0.0
 # Weight: load back, drive through the target, then recover into the stance.
 var shove=(.24+.12*commit)*hit-.13*cock if h.combat.move!="" and not blast and not pulse and not comet else 0.0
 shove-=.52*scale_mix
 position.x-=sin(rotation.y)*shove
 position.z=-cos(rotation.y)*shove
 position.y=.9-.015*hit*float(shove>0)+(.01+.007*sin(h.clock*8))*fight_mix*(1-stride)-.11*soft-drop-.42*land-.1*dash-.23*float(rolling)+.053*sin(h.clock*3.4)*flight_mix-.06*fight_mix*(1-stride)+hop-.065*commit*hit*float(not launcher)-.17*cock*float(launcher and not airborne)
 var trunk=-.3*run*stride*(.55 if outfit==CIVILIAN else 1.0)-.38*turbo*stride-.2*dash-.67*land-.12*brace
 trunk=lerpf(trunk,-.5,lunging)
 trunk+=-.14*cock+(.24*hit if launcher else -.1*hit)+.5*flinch+.24*recoil+.19*takeoff
 if pulse:trunk+=.23*recoil-.15*cock
 if counter:trunk-=.17*hit
 if hook:trunk-=.12*hit
 if kicking:trunk+=(.52 if not kneeing else .2)*hit*(-.4 if axe else 1.0) # lean away as the leg comes up
 if axe:trunk+=.4*cock
 if commit>0 and not launcher:trunk-=.2*commit*hit
 trunk+=.42*dig-.26*spark
 position.y-=.16*dig
 trunk+=.3*flare
 trunk-=.42*sneak_mix
 if rolling:trunk=-.43
 if h.climbing:trunk=lerpf(-.1,.12,scale_mix)
 # Jump: open up on the push, fold over the tuck, spread out on a long drop.
 var push=smoothstep(3.5,9,h.velocity.y)
 var drop_in=smoothstep(-1.5,-8,h.velocity.y)
 var plunge=smoothstep(-13,-21,h.velocity.y)
 var sail=air_mix*(1-flight_mix)*float(not rolling and not h.climbing)
 trunk+=sail*(lerpf(lerpf(-.3,.14,push),-.2,drop_in)-.2*leap-.28*plunge)
 var mantle=clampf(1-h.mantle_time/.42,0,1) if h.mantle_time>0 else -1.0
 if mantle>=0:trunk=lerpf(-.55,-.1,mantle)
 if g:
  trunk=lerpf(trunk,g[1][0],gw)
  position.y-=g[1][1]*gl
  twist=lerpf(twist,g[1][2],gw)
 trunk=-trunk # above, negative reads as "into it"; on this rig a positive spine bend is the forward one
 bend("Spine",trunk*.57,-.3*curl_in)
 bend("Spine1",trunk*.43-.025*breath,-rock*.6,twist+(.27-.05*run)*swing)
 bend("Neck",-.11*cruise-.07*takeoff-.22*climb_mix,0,look_yaw*.3)
 bend("Head",clampf(-trunk*.78+rotation.x*.68-.25*flinch,-.83,.5)+(g[1][3]*gw if g else 0.0) if not rolling else .64,0,-twist*.75+look_yaw)
 if outfit==ARMORED:
  wing_time=move_toward(wing_time,1.0 if soar else 0.0,dt*2.2)
  helmet_time=move_toward(helmet_time,1.0 if helmet_open else 0.0,dt*1.7)
  sample_parts("Wings",wing_time)
  sample_parts("Unseal",helmet_time)
 for s in [-1,1]:
  var side=".L" if s==1 else ".R"
  var t=fposmod(phase+(.5 if s<0 else 0.0),1)
  var angles=leg_cycle(t,run,stride_length,drop+.085*soft)
  var thigh=angles.x*stride
  var knee=angles.y*stride
  # Arms swing from the shoulder: the elbow folds as the hand comes up in front and opens behind him.
  var pump=cos(TAU*t)
  var shoulder=(pump*lerpf(.46,.92,run)+.2*run)*stride
  var elbow=-stride*(lerpf(.36,1.35,run)-pump*lerpf(.2,.42,run))
  var spread=.03+stride*(.05+.1*run*maxf(0,pump))+(.09 if outfit==ARMORED else 0.0)
  var drift=sin(h.clock*3.4+s)*.09
  # Jump: one knee drives up while the other leg pushes, tuck over the top, then feet reach for the ground.
  # At a sprint the legs split into a leap instead. [thigh, knee, shoulder, elbow, spread]
  var front=s==lead
  var kick=[-1.4,1.5,.6,-.7,.2] if front else [.42,.1,-2.35,-.75,.12]
  var tuck_in=[-1.5,1.95,.25,-1.0,.8] if front else [-.55,1.6,-.6,-1.1,.7]
  if leap>0:
   var split=[-1.5,.55,.75,-.55,.35] if front else [.85,.55,-1.35,-.7,.25]
   for k in 5:
    kick[k]=lerpf(kick[k],split[k],leap)
    tuck_in[k]=lerpf(tuck_in[k],split[k],leap*.8)
  var circle=h.clock*6.5+s*1.7
  var down_to=[-.42 if front else -.08,.5 if front else .28,-.35+.3*sin(circle),-.55,1.0+.25*cos(circle)]
  var far_down=[-1.0 if front else .1,1.45 if front else .45,.35,-.4,1.2]
  var jump=[]
  for k in 5:jump.append(lerpf(lerpf(lerpf(tuck_in[k],kick[k],push),down_to[k],drop_in),far_down[k],plunge))
  # Floating: one leg hangs, the other rides a little higher. Fast: legs trail and flutter behind the hips.
  var lag=sin(h.clock*2.1-1.1)
  var shiver=.02*sin(h.clock*41+s)*smoothstep(25,40,speed)
  # Loose, with one knee drawn up, until he really goes for it.
  var ride_leg=lerpf((-.5 if s==1 else .12)+.1*lag+.06*s*sin(h.clock*1.6),.06+.03*lag,rocket)
  var ride_knee=lerpf((1.05 if s==1 else .28)-.14*lag*s,.1-.05*lag*s,rocket)
  var float_leg=lerpf(-.42 if s==1 else .02,ride_leg,cruise)+drift*.5*(1-cruise)+shiver
  var float_knee=lerpf(.62 if s==1 else .2,ride_knee,cruise)+sin(h.clock*1.3+s*1.6)*.08*(1-cruise)
  thigh=lerpf(thigh,lerpf(jump[0],float_leg,flight_mix),air_mix)
  knee=lerpf(knee,lerpf(jump[1],float_knee,flight_mix),air_mix)
  shoulder=lerpf(shoulder,lerpf(jump[2],(.12 if outfit==ARMORED else -.06)+drift+(.42+.09*sin(h.clock*1.9+s*.8))*cruise,flight_mix),air_mix)
  elbow=lerpf(elbow,lerpf(jump[3],-.42+drift+.2*cruise,flight_mix),air_mix)
  spread=lerpf(spread,lerpf(jump[4],.82 if glide else lerpf(.42,.52-.34*rocket,cruise)+.07*sin(h.clock*1.7+s),flight_mix),air_mix)
  # Armor streams both arms back by its jets. Powered leads with one fist.
  if soar:
   var reach=rocket*(1-dive)*(1-flare) if outfit==0 and s==1 else 0.0
   shoulder=lerpf(shoulder,-2.93,reach)
   elbow=lerpf(elbow,-.16,reach)
   spread=lerpf(spread,-.18,reach)
   thigh-=takeoff*(.68 if s>0 else .14)
   knee+=takeoff*(.53 if s>0 else .22)
   spread+=.38*takeoff
   # Dive: arms pinned back. Brake: arms wide, feet swing forward. Turn: the outside arm rides out.
   shoulder=lerpf(shoulder,.62,dive)
   elbow=lerpf(elbow,-.08,dive)
   spread=lerpf(spread,.1,dive)+.75*flare+maxf(0,-s*curl_in)*.6
   thigh-=.85*flare
   knee+=.55*flare
  if land>0:
   thigh=lerpf(thigh,-1.64 if s>0 else -.15,land)
   knee=lerpf(knee,1.79 if s>0 else 1.93,land)
   shoulder=lerpf(shoulder,.65 if s>0 else 1.59,land)
   elbow=lerpf(elbow,-.14,land)
   spread=lerpf(spread,.2,land)
  if rolling:
   thigh=-1.83
   knee=2.19
   shoulder=-.98
   elbow=-1.35
  # Parkour poses: hand-over-hand climb, side vault with one hand planted, push-up-and-step mantle.
  if h.climbing:
   if scaling:
    thigh=angles.x-.28
    knee=angles.y
    shoulder=pump*1.0+.1
    elbow=-1.3+.4*pump
    spread=.3
   else:
    thigh=-1.0
    knee=1.3
    shoulder=-2.5
    elbow=-.5
    spread=.15
  if vault>0:
   thigh=lerpf(thigh,-1.35,vault)
   knee=lerpf(knee,1.7,vault)
   shoulder=lerpf(shoulder,-.85 if s==1 else -1.6,vault)
   elbow=lerpf(elbow,-.1 if s==1 else -.6,vault)
   spread=lerpf(spread,.15 if s==1 else .9,vault)
  if mantle>=0:
   shoulder=lerpf(-2.5,.25,smoothstep(0,.7,mantle))
   elbow=lerpf(-1.3,-.15,mantle)
   spread=.25
   thigh=lerpf(-1.4 if s==1 else -.3,-.2,smoothstep(.4,1,mantle))
   knee=lerpf(1.8 if s==1 else .6,.3,smoothstep(.4,1,mantle))
  # Sneaking: hips low (the standing half of the bend; steps get theirs from leg_cycle), hands ready.
  thigh-=.69*sneak_mix*(1-stride)
  knee+=1.38*sneak_mix*(1-stride)
  shoulder=lerpf(shoulder,-.5+shoulder*.35,minf(sneak_mix,1))
  elbow=lerpf(elbow,-1.25,minf(sneak_mix,1))
  if h.trick_time>0:
   var show=sin(PI*clampf(h.trick_time/h.TRICK_LENGTH,0,1))
   var tuck=h.trick==1
   thigh=lerpf(thigh,-1.9 if tuck else (-.1 if h.trick==2 else -.35),show)
   knee=lerpf(knee,2.1 if tuck else .12,show)
   shoulder=lerpf(shoulder,-1.2 if tuck else (.1 if h.trick==2 else -.5),show)
   elbow=lerpf(elbow,-1.7 if tuck else -.1,show)
   spread=lerpf(spread,.1 if tuck else (.12 if h.trick==2 else 1.75),show)
   splay=(.75*show if h.trick==3 else 0.0)
  else:splay=0.0
  # Dodge: legs split wide in a quick side-step.
  thigh-=soft*.38
  knee+=soft*.62
  thigh-=dash*(.42+s*.38)
  knee+=dash*.55
  spread+=dash*.35
  thigh=lerpf(thigh,-.98 if s==1 else .1,dig)
  knee=lerpf(knee,.3 if s==1 else 1.15,dig)
  shoulder=lerpf(shoulder,-.75 if s==1 else .55,dig)
  spread+=dig*.6
  shoulder=lerpf(shoulder,-.77,brace)
  elbow=lerpf(elbow,-1.28,brace)
  spread=lerpf(spread,-.34,brace)
  # Fighting stance: lead leg forward, rear leg back, both knees soft.
  var lead=1.0 if s==1 else -1.0
  thigh=lerpf(thigh,-.52 if lead>0 else .14,fight_mix*(1-stride))
  knee=lerpf(knee,.57 if lead>0 else .36,fight_mix*(1-stride))
  # Dash-in: long lunge stride instead of the sprint cycle.
  thigh=lerpf(thigh,-.8 if lead>0 else .62,lunging)
  knee=lerpf(knee,.7 if lead>0 else .2,lunging)
  shoulder=lerpf(shoulder,-.62,fight_mix*(1-hit))
  elbow=lerpf(elbow,-1.75,fight_mix*(1-hit))
  spread=lerpf(spread,-.18,fight_mix*(1-hit))
  if comet:
   var curl=maxf(hit,cock)
   thigh=lerpf(thigh,-1.02 if lead>0 else .48,curl)
   knee=lerpf(knee,1.38 if lead>0 else .32,curl)
  if commit>0: # long, low step into the punch
   if launcher: # sink, then stand up through the punch
    thigh=lerpf(thigh,-.36 if lead>0 else .34,hit)-.35*cock*(1-hit)
    knee=lerpf(knee,.36 if lead>0 else .16,hit)+.7*cock*(1-hit)
   else:
    thigh=lerpf(thigh,-.88 if lead>0 else .55,commit*hit)
    knee=lerpf(knee,.82 if lead>0 else .2,commit*hit)
  elif h.combat.move!="" and not kicking and not airborne: # push off the back foot, sink onto the front one
   thigh+=(.2 if lead<0 else -.1)*hit
   knee+=(-.2 if lead<0 else .16)*hit
  if kicking:
   if arm_side==side.substr(1): # chamber the knee, then snap the leg straight
    var up=maxf(cock,hit)
    thigh=lerpf(lerpf(thigh,-1.3,up),-1.85 if not spin else -1.7,hit)
    knee=lerpf(lerpf(knee,1.95,up),.06,hit)
    if kneeing:
     thigh=lerpf(thigh,-2.0,hit)
     knee=lerpf(knee,2.25,maxf(up,hit))
    if axe: # straight up past the shoulder, then down through him
     var high=smoothstep(0,.6,h.combat.elapsed/h.combat.MOVES.Axe[0])*float(hit>.02)
     thigh=lerpf(-2.65,-1.05,smoothstep(.62,1.0,h.combat.elapsed/h.combat.MOVES.Axe[0]))*high if h.combat.elapsed<h.combat.MOVES.Axe[0]+.06 else lerpf(thigh,-1.05,hit)
     knee=.05
   else:
    thigh=lerpf(thigh,.12-.6*float(hop>0),hit)
    knee=lerpf(knee,.22+1.0*float(hop>0),hit)
  var attack_arm=not kicking and (pulse or (h.combat.move!="" and arm_side==side.substr(1)))
  var drive=hit if attack_arm else 0.0
  bend("Shoulder"+side,-drive*.08,.07*s*drive,-s*(drive*.12-.18*cock))
  bend("Hand"+side,-.62*drive if blast else .1*drive,0,-s*.1*drive)
  if h.combat.move!="":
   if attack_arm:
    shoulder=lerpf(shoulder,.42,cock*(1-hit))
    elbow=lerpf(elbow,-2.05,cock*(1-hit))
    shoulder=lerpf(shoulder,(-2.18 if launcher else -1.55)-trunk+rotation.x,hit)
    elbow=lerpf(elbow,-.34 if launcher else -.06,hit)-.62*recoil
    spread=lerpf(spread,-.23+.46*commit,hit) # the deeper turn already carries the fist across
    if pulse:
     spread=lerpf(spread,-.06 if outfit==ARMORED else .14,hit)
     elbow-=.23*hit
    if counter:elbow-=.28*hit
    if backfist: # winds up across the chest, opens like a door
     shoulder=lerpf(shoulder,-1.2,hit)
     elbow=lerpf(elbow,-.12,hit)
     spread=lerpf(-.75*cock,1.15,hit)
    if elbowing: # folded tight, the point of the elbow leads
     shoulder=lerpf(shoulder,-1.72,hit)
     elbow=lerpf(elbow,-2.45,hit)
     spread=lerpf(.6*cock,-.35,hit)
    if hook: # wide, bent and level, whipping across the body
     elbow=lerpf(elbow,-1.35,hit)
     spread=lerpf(.95*cock,-.5,hit)
    if (comet or counter) and h.lunge_to!=Vector3.ZERO:
     var gap=h.lunge_to-h.position-Vector3.UP*1.52
     shoulder-=hit*clampf(atan2(gap.y,Vector2(gap.x,gap.z).length()),-.72,.72)
   else:
    elbow=lerpf(elbow,-1.85,maxf(hit,cock))
    shoulder=lerpf(shoulder,-.7,maxf(hit,cock))
  if flinch>0:
   shoulder=lerpf(shoulder,-1.2,flinch*.6)
   elbow=lerpf(elbow,-1.9,flinch*.6)
  if carrying:
   shoulder=-2.86-trunk if not h.cradle else -.5-trunk
   elbow=-.2 if not h.cradle else -1.32
   spread=-.17 if not h.cradle else .02
  if g:
   var limb=g[2] if s==1 else g[3]
   thigh=lerpf(thigh,limb[0],gl)
   knee=lerpf(knee,limb[1],gl)
   shoulder=lerpf(shoulder,limb[2],gw)
   elbow=lerpf(elbow,limb[3],gw)
   spread=lerpf(spread,limb[4],gw)
  # Ease every joint toward its target so state changes blend instead of snapping (rolls stay crisp).
  var pose=[thigh,knee,shoulder,elbow,spread]
  var last=smooth.get(side,pose)
  for k in 5:
   var rate=24.0
   if k<2:rate=70.0 if kicking else lerpf(27,62,stride)
   elif attack_arm:rate=lerpf(36,150,hit)
   pose[k]=lerpf(last[k],pose[k],1.0 if rolling else 1-exp(-dt*rate))
  smooth[side]=pose
  # Bring the wide model rest stance under the hips while moving.
  var narrow=.112*stride+.08*cruise
  bend("UpLeg"+side,pose[0],-s*narrow+.22*curl_in+s*splay)
  bend("Leg"+side,pose[1])
  var tip_foot=foot_roll(t,run)*stride*(1-minf(sneak_mix,1)*.5)
  bend("Foot"+side,clampf(-pose[0]-pose[1]+tip_foot,-.93,.8)*(1-air_mix)+lerpf(.62*push+.15*(1-drop_in),.4+.3*cruise,flight_mix)*air_mix,s*narrow)
  bend("Toes"+side,-.45*push_off(t,lerpf(.56,.31,run))*stride)
  bend("UpperArm"+side,pose[2],pose[4]*s,s*.22*drive if not launcher and not blast else 0.0)
  bend("ForeArm"+side,pose[3])
 if climb_mix>.01:scramble(h,climb_mix)
 # Running along a wall, the near hand skims it.
 if walling:
  var side=".L" if h.wall_side>0 else ".R"
  var from=joint("UpperArm"+side)
  var brick=h.ray(from,from-h.wall_normal*.75+Vector3.UP*.12)
  if brick:grip("UpperArm"+side,"ForeArm"+side,"Hand"+side,brick.position+h.wall_normal*.03,Vector3.DOWN,.85)
