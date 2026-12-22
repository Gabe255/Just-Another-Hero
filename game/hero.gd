extends CharacterBody3D

signal attack(kind)
signal cue(sound) # one-shot sound requests for the game's sfx player
signal recovered
signal beaten # knees just went; recovered follows once the page has turned
var origin=0
var controls
var pivot=Node3D.new()
var arm=SpringArm3D.new()
var camera=Camera3D.new()
var visual=preload("res://avatar.gd").new()
var civilian=false
var carrying=false
var cradle=false # a person in both arms, not a car overhead
var haul=0.0 # extra camera distance for something huge
const STRIKE_GAP=.94 # Centre to centre, including the drone shell.
const TARGET_HEIGHT=1.26
var combat=preload("res://combat.gd").new()
var brawl:=0.0
var brawl_time:=0.0
var fx=preload("res://power_fx.gd").new()
var landing=0.0
var camera_lag=Vector2.ZERO
var dash_side=0.0
var bank=0.0
var fast_vault=false
var vault_time=0.0 # traversal pose timers read by avatar.gd
var mantle_time=0.0
var climbing=false
var cling=Vector3.ZERO # out of the wall he is holding on to
var let_go=0.0 # just jumped off: don't grab it straight back
var corner={} # going round the edge of a building: {"to","n"}
var crouched=false
var plunge=0.0
var wall_run=0.0 # seconds spent on the current wall
var wall_side=0.0
var wall_normal=Vector3.ZERO
var overhang=0.0
var overhang_out=Vector3.ZERO
var state_was=""
var sneak=false # set each tick by a crew that hasn't noticed you
var act={} # a takedown or super in progress owns the body until it ends
var trick=0 # 1 flip, 2 corkscrew, 3 starfish
var trick_time=0.0
var wall_kick=0.0 # hits launched off a wall land harder
var swift=1.0 # earned speed, set by gear.gd
var soaring=1.0
var spare=false # one more chance this call
var used_spare=false
var hardness=1.0 # damage taken: story .5, normal 1, hard 1.6
const TRICK_LENGTH=.55
signal tricked(kind)
var lock=Vector3.ZERO # soft lock-on: the foe you last attacked
var lock_time=0.0
var flying=false
var state="Ground"
var grace=0.0
var dash_time=0.0
var roll=0.0
var guard=false
var parry=0.0
var hp=100
var jump_buffer=0.0
var invulnerable=0.0
var clock=0.0
var shield
var spawn=Vector3(0,0.05,15)
# Centre of the playable area: the street, or an interior while inside one.
var bounds=Vector3.ZERO
var at_edge=false
var toss=false # true for the one tick a throw lets go
var toss_in=0.0
var toss_wait=false
var steer=0.0 # how hard the stick is pushed
var foes=func():return []
var lunge_to=Vector3.ZERO
var lunge_time=0.0
var shake=0.0
var finish_punch=0.0
var hurt=0.0
# Powered Human: quick climber with long wall runs. Armored Hero: heavier on walls, glides and flies better.
const TUNING=[{"speed":26,"flight":17,"soar":48,"damage":2,"climb":10.0,"wall_run":1.4},{"speed":21,"flight":20,"soar":54,"damage":3,"climb":7.5,"wall_run":.85}]

func setup(input):
 controls=input
 var collider=CollisionShape3D.new()
 collider.shape=CapsuleShape3D.new()
 collider.shape.radius=0.38
 collider.shape.height=1.84
 collider.position.y=0.92
 add_child(collider)
 add_child(fx)
 add_child(visual)
 visual.equip(0)
 add_child(pivot)
 pivot.position.y=1.55
 pivot.rotation.x=-0.19
 pivot.add_child(arm)
 arm.spring_length=4.35
 arm.margin=0.2
 arm.add_excluded_object(get_rid())
 arm.add_child(camera)
 camera.fov=68
 floor_snap_length=0.25
 reset()

func change_outfit(streetwear):
 civilian=streetwear
 visual.equip(visual.CIVILIAN if civilian else origin)
 flying=false
 lunge_time=0
 lunge_to=Vector3.ZERO
 parry=0
 combat.clear()
 fx.clear()
 guard=false
 shield.hide()

func reset():
 lunge_time=0
 lunge_to=Vector3.ZERO
 vault_time=0
 mantle_time=0
 lock_time=0
 overhang=0
 climbing=false
 cling=Vector3.ZERO
 corner={}
 crouched=false
 wall_run=0
 visual.reset_pose()
 combat.clear()
 combat.book=0
 fx.clear()
 act={}
 sneak=false
 trick_time=0
 landing=0
 bank=0
 camera_lag=Vector2.ZERO
 controls.look=Vector2.ZERO
 camera.fov=68
 shake=0.0
 finish_punch=0.0
 fast_vault=false
 state="Ground"
 position=spawn
 velocity=Vector3.ZERO
 hp=100
 flying=false
 if shield:shield.hide()
 pivot.rotation=Vector3(-0.19,0,0)
 guard=false
 parry=0
 invulnerable=1
 dash_time=0
 jump_buffer=0
 roll=0
 reset_physics_interpolation()

func ray(a,b,mask=1): # 5 also finds cars
 return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,mask,[get_rid()]))

# The first way with room in it, starting from the one asked for and turning.
func open_way(way,room,mask=1):
 way=(way*Vector3(1,0,1)).normalized()
 for turn in 8:
  var to=way.rotated(Vector3.UP,(turn+1)/2*PI/4*(1 if turn%2 else -1))
  if ray(position+Vector3.UP*.7,position+Vector3.UP*.7+to*room,mask).is_empty():return to
 return way

var cover=false # Jordan has rerouted the suit into its shield until the police get here
func hit(damage):
 if invulnerable>0 or guard or not act.is_empty(): return
 hp-=roundi(damage*hardness*(.4 if cover else 1.0))
 hurt=.34
 controls.vibrate()
 invulnerable=0.55
 if hp<=0 and spare:
  hp=35
  spare=false
  used_spare=true
  invulnerable=1.5
  return
 if hp<=0:
  hp=0
  act={"down":true,"t":0.0}
  combat.clear()
  fx.clear()
  shield.hide()
  flying=false
  guard=false
  carrying=false
  lunge_time=0
  trick_time=0
  toss_in=0
  visual.gesture.start("down")
  beaten.emit()

const DOWN=1.45
func step_down(dt):
 clock+=dt
 act.t+=dt
 velocity=Vector3(move_toward(velocity.x,0,dt*30),velocity.y-30*dt,move_toward(velocity.z,0,dt*30))
 move_and_slide()
 state="Down"
 hurt=maxf(0,hurt-dt)
 visual.rotation.x=0
 visual.animate(self,dt,false,false)
 fx.tick(self,dt)
 arm.spring_length=lerpf(arm.spring_length,3.0,1-exp(-dt*2.5))
 shake=move_toward(shake,0,dt*3)
 if act.t<DOWN:return
 reset()
 visual.gesture.start("rise")
 recovered.emit()

# Travel in an arc, land next to him, hold the pose, hand control back.
func step_act(dt):
 if act.has("super"):
  step_super(dt)
  return
 if act.has("strain"):
  step_hold(dt)
  return
 if act.has("down"):
  step_down(dt)
  return
 clock+=dt
 act.t+=dt
 var p=clampf(act.t/act.travel,0,1)
 var was=position
 var flat=act.from.lerp(act.to,smoothstep(0,1,p))
 position=Vector3(flat.x,lerpf(act.from.y,act.to.y,p*p)+(sin(PI*p)*.9*(1-p) if act.drop else 0.0),flat.z)
 velocity=(position-was)/maxf(dt,.001) if p<1 else Vector3.ZERO
 flying=false
 var to=act.look-position
 if Vector2(to.x,to.z).length()>.1:visual.rotation.y=lerp_angle(visual.rotation.y,atan2(-to.x,-to.z),1-exp(-dt*24))
 # Swing the camera behind the shoulder and lean in for the moment it lands.
 pivot.rotation.y=lerp_angle(pivot.rotation.y,visual.rotation.y+.55,1-exp(-dt*3.5))
 pivot.rotation.x=lerpf(pivot.rotation.x,-.16,1-exp(-dt*4))
 camera.fov=lerpf(camera.fov,54.0 if p>=1 else 62.0,1-exp(-dt*6))
 landing=.3*smoothstep(1.0,.35,(act.t-act.travel)/act.hold) if act.drop and p>=1 else 0.0
 state="Landing" if landing>0 else "Air"
 visual.animate(self,dt,false,false)
 if p>=1:visual.subdue(sin(PI*clampf((act.t-act.travel)/act.hold,0,1)),act.drop)
 fx.tick(self,dt)
 if act.t>=act.travel+act.hold:
  act={}
  velocity=Vector3.ZERO
  invulnerable=maxf(invulnerable,.25)

# The big one: rise, gather, let go. Damage is dealt by the game at the release.
const SUPER_RELEASE=.62
const SUPER_LENGTH=1.25
# Feet planted, both palms on something enormous. Whoever started it moves act.at.
func brace(at,facing):
 act={"t":0.0,"at":at,"yaw":atan2(-facing.x,-facing.z),"strain":0.0}
 combat.clear()
 velocity=Vector3.ZERO
 flying=false
 lunge_time=0
 trick_time=0
 landing=0

func release():
 if act.has("strain"):act={}

func straining():return Input.is_action_pressed("boost") or controls.touch_boost

func step_hold(dt):
 clock+=dt
 act.t+=dt
 invulnerable=.3
 velocity=Vector3.ZERO
 position=position.lerp(act.at,1-exp(-dt*40))
 act.strain=move_toward(act.strain,1.0 if straining() else .25,dt*4)
 visual.rotation.y=lerp_angle(visual.rotation.y,act.yaw,1-exp(-dt*20))
 var pad=Input.get_vector("cam_l","cam_r","cam_u","cam_d",controls.cfg.deadzone)
 pivot.rotation.y-=controls.look.x*.003+pad.x*dt*2.4
 pivot.rotation.x=clamp(pivot.rotation.x-controls.look.y*.003-pad.y*dt*2.0,-1.12,.75)
 controls.look=Vector2.ZERO
 if act.t<.9: # swing round behind the hero, off one shoulder, so what they are holding fills the frame
  var turn=1-exp(-dt*9)
  pivot.rotation.y=lerp_angle(pivot.rotation.y,act.yaw+.62,turn)
  pivot.rotation.x=lerpf(pivot.rotation.x,-.1,turn)
 arm.spring_length=lerpf(arm.spring_length,5.4,1-exp(-dt*6))
 state="Idle"
 visual.animate(self,dt,false,false)
 visual.push(smoothstep(0,.16,act.t),act.strain)
 fx.tick(self,dt)
 shake=move_toward(shake,0,dt*4)
 camera.h_offset=randf_range(-1,1)*shake*.09
 camera.v_offset=randf_range(-1,1)*shake*.09
 camera.fov=lerpf(camera.fov,72.0,1-exp(-dt*4))

func unleash():
 act={"super":true,"t":0.0,"fired":false,"y":position.y}
 combat.clear()
 lunge_time=0
 trick_time=0
 landing=0

func step_super(dt):
 clock+=dt
 act.t+=dt
 invulnerable=.4
 var rise=smoothstep(0,.4,act.t)*(1-smoothstep(SUPER_RELEASE,SUPER_LENGTH,act.t))
 velocity=Vector3(0,(act.y+rise*1.5-position.y)/maxf(dt,.001),0).limit_length(14)
 move_and_slide()
 state="Air"
 visual.rotation.y=lerp_angle(visual.rotation.y,pivot.rotation.y,1-exp(-dt*12))
 camera.fov=lerpf(camera.fov,60.0 if act.t<SUPER_RELEASE else 84.0,1-exp(-dt*(5 if act.t<SUPER_RELEASE else 16)))
 arm.spring_length=lerpf(arm.spring_length,6.2 if act.t>SUPER_RELEASE else 3.6,1-exp(-dt*8))
 visual.animate(self,dt,false,false)
 visual.power(smoothstep(0,.35,act.t)*(1-smoothstep(SUPER_LENGTH-.25,SUPER_LENGTH,act.t)),smoothstep(SUPER_RELEASE-.09,SUPER_RELEASE+.02,act.t))
 fx.tick(self,dt)
 shake=move_toward(shake,0,dt*4)
 camera.h_offset=randf_range(-1,1)*shake*.09
 camera.v_offset=randf_range(-1,1)*shake*.09
 if not act.fired and act.t>=SUPER_RELEASE:
  act.fired=true
  attack.emit("super")
 if act.t>=SUPER_LENGTH:
  act={}
  velocity=Vector3.ZERO

func step(dt):
 if not act.is_empty():
  step_act(dt)
  return
 clock+=dt
 hurt=maxf(0,hurt-dt)
 var cfg=controls.cfg
 var assists=cfg.assists
 # Consume drag displacement once, keeping the residual across physics ticks.
 var pad=Input.get_vector("cam_l","cam_r","cam_u","cam_d",cfg.deadzone)
 camera_lag+=controls.look*.003+pad*(.45+.55*pad.length())*dt*2.8
 var look=camera_lag*(1-exp(-42.0*dt))
 camera_lag-=look
 controls.look=Vector2.ZERO
 look*=cfg.camera*(cfg.flight if flying else 1.0)
 pivot.rotation.y-=look.x
 pivot.rotation.x=clamp(pivot.rotation.x-look.y,-1.12,0.75)
 track_lock(dt,look)
 if climbing and look.length()<.002: # tilt the camera up the wall so you can see where you're climbing
  pivot.rotation.x=lerpf(pivot.rotation.x,.32 if velocity.y>1 else -.1,1-exp(-dt*2.5))
  if cling!=Vector3.ZERO:pivot.rotation.y=lerp_angle(pivot.rotation.y,atan2(cling.x,cling.z),1-exp(-dt*(7.0 if let_go<0 else 1.6)))
 bank=lerpf(bank,clampf(-look.x/dt*.16,-.38,.38),1-exp(-7*dt))
 var stick=(Input.get_vector("left","right","forward","back",cfg.deadzone)+controls.touch).limit_length()
 steer=stick.length()
 var dir=Vector3(stick.x,0,stick.y).rotated(Vector3.UP,pivot.rotation.y)
 var boost=Input.is_action_pressed("boost") or controls.touch_boost
 var jump=Input.is_action_pressed("jump")
 var down=Input.is_action_pressed("descend")
 var grounded=is_on_floor()
 grace=0.13 if grounded else grace-dt
 jump_buffer=0.15 if Input.is_action_just_pressed("jump") else jump_buffer-dt
 dash_time-=dt
 landing=max(0.0,landing-dt)
 invulnerable-=dt
 roll-=dt
 vault_time-=dt
 mantle_time-=dt
 parry-=dt
 if Input.is_action_just_pressed("guard"): parry=0.2
 guard=not civilian and Input.is_action_pressed("guard")
 shield.visible=guard
 if guard:
  shield.material_override.set_shader_parameter("phase",clock*1.55 if cfg.get("effects",true) else 0.0)
  shield.material_override.set_shader_parameter("counter",clampf(parry*5,0,1))
 if not civilian and Input.is_action_just_pressed("fly"):
  flying=not flying
  if flying:
   cue.emit("takeoff")
   landing=0
   roll=0
   if grounded: velocity.y=7
  jump_buffer=0
 if not civilian and Input.is_action_just_pressed("dash") and dash_time < -0.43:
  var dodge=dir.normalized() if dir.length()>0.1 else Vector3.FORWARD.rotated(Vector3.UP,pivot.rotation.y)
  dash_side=dodge.dot(pivot.basis.x)
  velocity.x=dodge.x*24
  velocity.z=dodge.z*24
  invulnerable=0.27
  dash_time=0.17
  cue.emit("dash")
  landing=0
  roll=0
 state_was=state
 var horizontal=Vector3(velocity.x,0,velocity.z)
 var tuning=TUNING[origin]
 var speed=(tuning.soar*soaring if flying else tuning.speed*swift) if boost else (tuning.flight*swift if flying else 7.0) # boosted flight is the fastest way across town
 if civilian: speed=7 if boost else 4.4
 if boost and not flying and not civilian and stick.length()>.1:
  # Fast initial push, longer stride into top speed.
  speed=lerpf(12,tuning.speed*swift,smoothstep(4,13,horizontal.length()))
 if guard: speed*=0.48
 if sneak and grounded and not boost:speed=minf(speed,4.6)
 if grounded and not flying and not civilian and Input.is_action_just_pressed("descend"):crouched=not crouched
 if not grounded or flying or boost or guard or dash_time>0 or lunge_time>0 or combat.move!="" or carrying:crouched=false
 if crouched:speed=minf(speed,3.3)
 pivot.position.y=lerpf(pivot.position.y,1.1 if crouched else 1.55,1-exp(-dt*7))
 if grounded or flying:fast_vault=false
 if dash_time<=0:
  var accel=69 if grounded or flying else (32 if assists.get("air steering",true) else 5)
  if dir.length()<0.1 and not grounded and not flying: accel=3
  if boost and horizontal.length()>10 and dir.dot(horizontal)>0 and (grounded or flying or assists.get("air steering",true)):
   accel=54 if grounded else (59 if flying else accel)
  horizontal=horizontal.move_toward(dir*speed,dt*accel)
  velocity.x=horizontal.x
  velocity.z=horizontal.z
 let_go=move_toward(let_go,0,dt)
 if flying:cling=Vector3.ZERO
 if flying:
  state="Flight"
  # Hold descend and he drops like a stone. Let go to pull up, or keep holding and hit the street hard.
  plunge=plunge+dt if down else 0.0
  var lift=float(jump)*12-float(down)*(12+34*smoothstep(.1,.4,plunge))
  var tilt=pivot.rotation.x+.19 # camera pitch relative to the default view
  if boost and stick.y<-.1 and absf(tilt)>.1:lift+=sin(tilt)*speed*-stick.y # boosted flight follows the camera: look down to dive, up to climb
  if lift or assists.get("flight stabilization",true):
   velocity.y=move_toward(velocity.y,lift,dt*(70 if boost or down else 34))
  if grounded and down: flying=false
 elif cling!=Vector3.ZERO and crawl(dir,boost,jump,down,grounded,tuning,dt):pass
 elif jump_buffer>0 and grace>0:
  landing=0
  roll=0
  # Sprint jumps go higher and carry forward momentum.
  var sprint=smoothstep(9.0,tuning.speed,horizontal.length()) if not civilian else 0.0
  velocity.y=10+1.6*sprint
  velocity+=horizontal.normalized()*3.0*sprint
  grace=0
  jump_buffer=0
  state="Jump"
 else:
  velocity.y-=((32 if fast_vault else 26)+(44 if down and not civilian else 0))*dt
  state="Ground" if grounded else "Air"
  if not civilian and origin==1 and jump and velocity.y < -2.2:
   velocity.y=-2.2
   state="Glide"
  if dir.length()>0.2:
   # At boost speed, allow time to clear the barrier before capsule contact.
   var approach=maxf(0,horizontal.dot(dir.normalized()))
   var predicted=minf(speed,approach+5) if boost else approach
   var ahead=dir.normalized()*(maxf(1.15,.48+predicted*.235) if grounded else 1.15)
   var low=position+Vector3.UP*0.42
   var high=position+Vector3.UP*1.55
   var obstacle=ray(low,low+ahead)
   var top=position+Vector3.UP*2.6
   # While climbing, a window gap is not the top: keep climbing until the wall above is clear too.
   if obstacle and not ray(high,high+ahead) and not (climbing and ray(top,top+ahead)):
    var tall=not ray(low+Vector3.UP*0.5,low+Vector3.UP*0.5+ahead).is_empty()
    var takeoff=maxf(1.15,.48+predicted*(.235 if tall else .174))
    if grounded and low.distance_to(obstacle.position)<=takeoff and assists.get("auto vault" if tall else "auto hurdle",true):
     fast_vault=approach>12
     velocity.y=(10.3 if fast_vault else 9.6) if tall else (8.25 if fast_vault else 7.6)
     state="Vault"
     vault_time=.34
    elif not grounded and ((velocity.y<0 and jump) or climbing or mantle_time>0) and assists.get("auto ledge grab",true):
     # Top of a climb or a caught ledge: keep pulling up until the feet clear the lip, then step over.
     velocity.y=maxf(velocity.y,7.0)
     velocity.x=dir.x*maxf(speed*.3,4.0)
     velocity.z=dir.z*maxf(speed*.3,4.0)
     state="Mantle"
     if mantle_time<=0:mantle_time=.42
   elif not civilian and (not grounded or (boost and is_on_wall())):
    var into=is_on_wall() and dir.normalized().dot(-get_wall_normal())>.5
    var side=Vector3(-horizontal.z,0,horizontal.x).normalized()
    var chest=position+Vector3.UP*1.1
    var wall=ray(chest,chest+side*1.5) # generous reach so you don't have to hug the wall to start a run
    if wall.is_empty():wall=ray(chest,chest-side*1.5)
    if (is_on_wall() or state_was=="WallRun") and jump_buffer>0:
     # Wall jump, also straight out of a wall run, so runs can be chained wall to wall.
     var away=get_wall_normal() if is_on_wall() else wall_normal
     velocity+=away*12
     velocity.y=10.5
     jump_buffer=0
     wall_run=0
     state="Jump"
     cue.emit("dash")
    elif boost and not grounded and not into and not wall.is_empty() and horizontal.length()>9 and wall_run<tuning.wall_run:
     # Wall run: sprinting alongside a wall in the air keeps you up on it for a moment.
     wall_run+=dt
     velocity.y=maxf(velocity.y,.8 if wall_run<.15 else -1.2)
     wall_side=signf(wall.normal.dot(visual.global_basis.x))
     wall_normal=wall.normal
     state="WallRun"
    elif (jump or into) and is_on_wall() and let_go<=0 and lunge_time<=0 and (jump or boost or velocity.y<4) and assists.get("auto climb",true):
     # Touch a wall and he sticks to it. crawl() takes it from the next tick.
     if absf(get_wall_normal().y)<.35:cling=(get_wall_normal()*Vector3(1,0,1)).normalized()
     velocity.y=tuning.climb*soaring if boost else 5.5
     if is_on_ceiling(): # under an awning or balcony: swing out past its edge, then climb its face and mantle onto it
      overhang=.35
      overhang_out=get_wall_normal()
     else: # climb straight up instead of skating sideways along the wall
      velocity.x*=.5
      velocity.z*=.5
     state="Climb"
 if guard or dash_time>0 or carrying or civilian:lunge_time=0
 if lunge_time>0 and combat.move=="Comet":
  intercept(dt)
 elif lunge_time>0:
  lunge_time-=dt
  var gap=lunge_to-position
  gap.y=0
  if gap.length()>STRIKE_GAP+.04 and lunge_time>0:
   var pull=gap.normalized()*minf(20.0,(gap.length()-STRIKE_GAP)/maxf(lunge_time,dt))
   velocity.x=pull.x
   velocity.z=pull.z
  else:
   # Arrived: plant the feet instead of sliding past the target.
   lunge_time=0
   velocity.x=0
   velocity.z=0
 if overhang>0:
  overhang-=dt
  velocity=Vector3(overhang_out.x*5,6,overhang_out.z*5)
  state="Climb"
 if grounded:wall_run=0
 climbing=state=="Climb"
 var fall=velocity.y
 var stood=position
 var going=velocity
 move_and_slide()
 if position.distance_to(stood)>8: # the taxi you were on went round to the start of the street
  position=stood
  velocity=going
 if grounded and not is_on_floor() and boost and not civilian and velocity.y<=0 and ray(position,position+Vector3.DOWN*1.5).is_empty():
  velocity.y=10 # sprinting off a roof edge leaps instead of dropping; curbs and steps don't trigger it
 if is_on_floor() and not grounded and fall < -10.5:
  flying=false
  if fall < -24 and not civilian: # big drop: three-point superhero landing with a ground slam
   landing=.38
   shake=1.2
   cue.emit("slam")
   fx.impact(position,3.2)
  elif assists.get("auto landing roll",true) and horizontal.length()>3:
   roll=0.34
  else:
   landing=.38
   cue.emit("thud")
   if not civilian:fx.impact(position,1.65)
 elif is_on_floor() and not grounded and fall < -3.5:
  visual.dip=.2 # soft landing: quick knee bend
 if landing>0 and is_on_floor():
  state="Landing"
  if dir.length()>.1:landing=maxf(0,landing-dt*3)
 at_edge=false
 if bounds==Vector3.ZERO: # invisible wall at the edge of the city ground (x -130..120 plus the bay, z -130..130)
  var inside=Vector3(clampf(position.x,-129,180),minf(position.y,140),clampf(position.z,-129,129))
  at_edge=inside!=position
  position=inside
 if position.y< -8 or (position-bounds).length()>(75 if bounds!=Vector3.ZERO else 230):
  reset()
  recovered.emit()
 if dash_time>0: state="Dash"
 if roll>0: state="Roll"
 if cling!=Vector3.ZERO:visual.rotation.y=lerp_angle(visual.rotation.y,atan2(cling.x,cling.z),min(1,dt*16))
 elif dir.length()>0.1: visual.rotation.y=lerp_angle(visual.rotation.y,atan2(-dir.x,-dir.z),min(1,dt*16))
 var request=""
 if Input.is_action_just_pressed("blast"): request="blast"
 elif Input.is_action_just_pressed("strike") or controls.mouse_strike: request="strike"
 if request!="" and toss_in<=0:toss_wait=true
 toss_wait=toss_wait and carrying and not cradle
 if toss_wait and visual.gesture.kind!="lift": # asked for halfway up, it goes as soon as it's up
  toss_wait=false
  toss_in=visual.gesture.RELEASE
  visual.gesture.start("heave")
 toss=carrying and toss_in>0 and toss_in<=dt
 toss_in=maxf(0,toss_in-dt)
 trick_time=maxf(0,trick_time-dt)
 combat.pace=1.0 if civilian else (.9 if origin==1 else 1.08)
 # Showing off: strike in open air, nobody around to hit.
 if request=="strike" and not civilian and not carrying and trick_time<=0 and combat.move=="" and not is_on_floor() and state in ["Flight","Air","Jump","Glide"] and ray(position,position+Vector3.DOWN*4).is_empty():
  if not foes.call().any(func(p):return p.distance_to(position)<16):
   trick=trick%3+1
   trick_time=TRICK_LENGTH
   tricked.emit(trick)
 if trick_time>0:request=""
 # Kick off the wall you are running along or climbing, straight into the nearest enemy.
 if request=="strike" and state in ["WallRun","Climb"] and not civilian:
  var push=wall_normal if state=="WallRun" else (get_wall_normal() if is_on_wall() else visual.global_basis.z)
  velocity+=push*9+Vector3.UP*3
  cling=Vector3.ZERO
  let_go=.5
  state="Jump"
  wall_run=0
  climbing=false
  wall_kick=.8
  cue.emit("dash")
 wall_kick=maxf(0,wall_kick-dt)
 controls.mouse_strike=false
 var busy=civilian or dash_time>0 or carrying
 var aerial=flying or (not is_on_floor() and state in ["Air","Glide","Jump"])
 var fire=combat.step(dt,request,busy or guard,aerial,guard and not busy)
 # Resolve the target on the first frame of the committed move. Queuing cannot steer a live swing.
 if combat.started:aim_at_foe("blast" if combat.ranged() else "strike")
 if lunge_to!=Vector3.ZERO and combat.move!="":
  var face=lunge_to-position
  visual.rotation.y=lerp_angle(visual.rotation.y,atan2(-face.x,-face.z),1-exp(-dt*30))
 elif combat.move!="" or guard:
  visual.rotation.y=lerp_angle(visual.rotation.y,pivot.rotation.y,1-exp(-dt*26))
 visual.animate(self,dt,boost,carrying)
 sneak=false
 if fire:
  cue.emit("blast" if combat.ranged() else "swing")
  attack.emit("blast" if combat.ranged() else "strike")
 fx.tick(self,dt)
 # In a fight the camera slides over the shoulder, so you can see who you're hitting.
 brawl_time=1.8 if combat.move!="" and not flying else maxf(0,brawl_time-dt)
 brawl=lerpf(brawl,1.0 if brawl_time>0 and not flying and not civilian else 0.0,1-exp(-dt*3.5))
 camera.h_offset=.85*brawl+randf_range(-1,1)*shake*.09
 camera.v_offset=.22*brawl+randf_range(-1,1)*shake*.09
 shake=move_toward(shake,0,dt*5)
 camera.rotation.z=lerpf(camera.rotation.z,-wall_side*.09 if state=="WallRun" else 0.0,1-exp(-dt*6)) # tilt with the wall run
 var pace=smoothstep(7.0,24.0,horizontal.length())
 var rush=smoothstep(26.0,50.0,horizontal.length()) # extra punch only above sprint speed
 # Small optical push on a finishing blow. Keep stick control and spring-arm collision live.
 finish_punch=maxf(0,finish_punch-dt) if cfg.get("effects",true) else 0.
 var push=5.5*sin(PI*finish_punch/.32)
 camera.fov=lerpf(camera.fov,(68 if bounds==Vector3.ZERO else 58)+10*pace+12*rush-push,1-exp(-dt*(18 if finish_punch>0 else 6)))
 # Indoors the camera sits closer. After a wall squeezes it in, ease back out instead of popping.
 arm.spring_length=lerpf(minf(arm.spring_length,arm.get_hit_length()+.12),4.35+.7*pace+.35*brawl+haul if bounds==Vector3.ZERO else 3.5,1-exp(-dt*7))

# Holding on to a wall, no button needed: stick towards it is up, away is down, sideways is sideways, nothing is hang there.
# Jump leaps up the wall if you're pushing up, off it if you're not. Down lets go.
func crawl(dir,boost,jump,down,grounded,tuning,dt):
 if not corner.is_empty():
  velocity=Vector3.ZERO
  position=position.move_toward(corner.to,dt*7)
  state="Climb"
  if position.distance_to(corner.to)<.02:
   cling=corner.n
   corner={}
  return true
 var up=dir.dot(-cling)
 var wall={}
 for y in [.95,1.5,.35]: # a window ledge or a gap between bricks is not the end of the wall
  if wall.is_empty():wall=ray(position+Vector3.UP*y,position+Vector3.UP*y-cling*1.3)
 var off=down or guard or dash_time>0 or lunge_time>0 or civilian or (grounded and up<=.25 and not jump)
 if off or wall.is_empty() or absf(wall.normal.y)>.4:
  cling=Vector3.ZERO
  if off:let_go=.4
  return false
 cling=(wall.normal*Vector3(1,0,1)).normalized()
 if jump_buffer>0:
  jump_buffer=0
  velocity=Vector3.UP*15 if up>.4 else cling*12+dir*7+Vector3.UP*10.5
  let_go=.3 if up>.4 else .45
  cling=Vector3.ZERO
  state="Jump"
  cue.emit("dash")
  return true
 if jump:up=1.0
 var across=Vector3.UP.cross(cling)
 var over=dir.dot(across)
 if up>.3 and is_on_ceiling(): # under an awning or balcony: swing out past its edge, then climb its face and mantle onto it
  overhang=.35
  overhang_out=cling
  cling=Vector3.ZERO
  state="Climb"
  return true
 if absf(up)<.3:up=0.0 # thumbs are never exactly straight
 if absf(over)<.3:over=0.0
 if up>0 and dir.length()>.2 and ray(position+Vector3.UP*1.55,position+Vector3.UP*1.55-cling*1.2).is_empty() and ray(position+Vector3.UP*2.6,position+Vector3.UP*2.6-cling*1.2).is_empty():
  cling=Vector3.ZERO # the top: the ledge grab below pulls him over it
  return false
 if over!=0:
  var way=across*signf(over)
  var chest=position+Vector3.UP*.95
  var inner=ray(chest,chest+way*.8)
  var beyond=chest+way*.6
  if inner and absf(inner.normal.y)<.35:cling=(inner.normal*Vector3(1,0,1)).normalized()
  elif ray(beyond,beyond-cling*1.4).is_empty():
   # The edge of the building: reach round it, or stop there.
   var from=chest+way*1.0-cling*1.0
   var next=ray(from,from-way*1.6)
   if next and next.normal.dot(way)>.7:corner={"to":next.position+next.normal*.47-Vector3.UP*.95,"n":(next.normal*Vector3(1,0,1)).normalized()}
   over=0.0
 var pace=tuning.climb*soaring if boost else 5.5
 velocity=Vector3.UP*up*pace+across*over*pace*.85-cling*1.5
 state="Climb"
 return true

# Pull the torso toward the target in three dimensions. Movement still goes through
# move_and_slide, with a short braking phase to prevent overshooting during windup.
func intercept(dt):
 lunge_time=maxf(0,lunge_time-dt)
 var gap=lunge_to-position-Vector3.UP*TARGET_HEIGHT
 var flat=Vector3(gap.x,0,gap.z)
 var remaining=gap-flat.normalized()*minf(STRIKE_GAP,flat.length())
 if lunge_time<=0 or remaining.length()<.12:
  velocity=Vector3.ZERO
  lunge_time=0
 else:
  velocity=(remaining/maxf(lunge_time,dt)).limit_length(25.)

func aim_at_foe(kind):
 lunge_to=Vector3.ZERO
 lunge_time=0
 combat.hold=0
 if not controls.cfg.assists.get("combat targeting",true):return
 var dive=combat.move=="Comet"
 var reach=18.0 if kind=="blast" else (9.0 if dive else 7.0)
 var aim=-pivot.global_basis.z
 var best=reach
 for p in foes.call():
  var gap=p-position-Vector3.UP
  if not dive and kind=="strike" and absf(gap.y)>2.6:continue
  var d=gap.length()
  var cone=.12 if kind=="blast" else -.2
  if d>3.0 and gap.normalized().dot(aim)<cone:continue
  if d<=best and not ray(position+Vector3.UP*1.35,p):
   best=d
   lunge_to=p
 if lunge_to==Vector3.ZERO:return
 lock=lunge_to
 lock_time=4.0
 if kind=="blast":return
 var flat=Vector2(position.x-lunge_to.x,position.z-lunge_to.z).length()
 if dive:
  var climb=lunge_to.y-position.y-TARGET_HEIGHT
  var travel=Vector2(maxf(0,flat-STRIKE_GAP),climb).length()
  lunge_time=clampf(travel/23.,.04,.36)
  combat.hold=lunge_time
 elif flat>STRIKE_GAP+.04:
  lunge_time=clampf((flat-STRIKE_GAP)/18.0,.042,.35)
  if best>2.8:combat.hold=lunge_time

# Follow the locked foe as it moves and ease the camera round to keep it in view; looking around yourself wins.
func track_lock(dt,look):
 if lock_time<=0:return
 lock_time-=dt
 var near=null
 for p in foes.call():
  if p.distance_to(lock)<3.0 and (near==null or p.distance_to(lock)<near.distance_to(lock)):near=p
 if near==null or near.distance_to(position)>25 or flying:
  lock_time=0
  return
 lock=near
 var to=lock-position
 var off=wrapf(atan2(-to.x,-to.z)-pivot.rotation.y,-PI,PI)
 if look.length()<.002 and absf(off)>.55:pivot.rotation.y+=(off-signf(off)*.55)*(1-exp(-dt*3.5)) # only turn when the foe is leaving the view
 elif look.length()<.002 and brawl_time>0 and off>-.42:pivot.rotation.y+=(off+.42)*(1-exp(-dt*2.6)) # not straight behind the hero, or his back hides the punch
