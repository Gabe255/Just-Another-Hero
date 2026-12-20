extends CharacterBody3D

signal attack(kind)
signal recovered
var origin=0
var controls
var pivot=Node3D.new()
var arm=SpringArm3D.new()
var camera=Camera3D.new()
var visual=preload("res://avatar.gd").new()
var civilian=false
var carrying=false
var hook=Vector3.ZERO
var length_limit=0.0
var cable
var blast_pose=0.0
var flying=false
var state="Ground"
var grace=0.0
var dash_time=0.0
var roll=0.0
var guard=false
var parry=0.0
var hp=100
var cooldown=0.0
var queued=""
var buffer=0.0
var jump_buffer=0.0
var invulnerable=0.0
var clock=0.0
var shield
var spawn=Vector3(0,0.05,15)
const TUNING=[{"speed":26,"flight":17,"damage":2},{"speed":21,"flight":20,"damage":3}]

func setup(input):
 controls=input
 var collider=CollisionShape3D.new()
 collider.shape=CapsuleShape3D.new()
 collider.shape.radius=0.38
 collider.shape.height=1.84
 collider.position.y=0.92
 add_child(collider)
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
 length_limit=0
 buffer=0
 cooldown=0
 blast_pose=0
 guard=false
 shield.hide()
 cable.hide()

func reset():
 visual.reset_pose()
 blast_pose=0
 state="Ground"
 position=spawn
 velocity=Vector3.ZERO
 hp=100
 flying=false
 length_limit=0
 if cable:cable.hide()
 pivot.rotation=Vector3(-0.19,0,0)
 guard=false
 invulnerable=1
 dash_time=0
 cooldown=0
 jump_buffer=0
 buffer=0
 roll=0
 reset_physics_interpolation()

func ray(a,b):
 return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1,[get_rid()]))

func hit(damage):
 if invulnerable>0 or guard: return
 hp-=damage
 controls.vibrate()
 invulnerable=0.55
 if hp<=0:
  reset()
  recovered.emit()

func attach():
 var start=position+Vector3.UP*1.5
 var forward=Vector3.FORWARD.rotated(Vector3.UP,pivot.rotation.y)
 var right=pivot.basis.x
 var offsets=[0.0,0.65,-0.65,1.0,-1.0] if controls.cfg.assists.get("swing targeting",true) else [0.0]
 for offset in offsets:
  var direction=(forward+right*offset+Vector3.UP*.68).normalized()
  if offsets.size()==1:direction=-pivot.basis.z
  var contact=ray(start,start+direction*34)
  if contact and contact.position.y>start.y+3:
   hook=contact.position
   length_limit=start.distance_to(hook)
   flying=false
   velocity+=forward*max(0,12-velocity.dot(forward))
   velocity.y=max(velocity.y,11)
   return
 get_parent().notify("Swing   /   Face a nearby building below its roofline.")

func swing(dt,dir):
 state="Swing"
 var radial=position+Vector3.UP*1.5-hook
 var unit=radial.normalized()
 velocity+=(dir*19+Vector3.DOWN*19)*dt
 length_limit=max(4.0,length_limit-dt*(14 if position.y<5 else 3))
 var excess=velocity.dot(unit)+(radial.length()-length_limit)/dt
 velocity-=unit*clamp(excess,0,42)
 velocity=velocity.limit_length(32)
 if velocity.y<0 and is_on_floor():velocity.y=4

func step(dt):
 clock+=dt
 var cfg=controls.cfg
 var assists=cfg.assists
 var look=controls.look*0.003+Input.get_vector("cam_l","cam_r","cam_u","cam_d",cfg.deadzone)*dt*2.8
 controls.look=Vector2.ZERO
 look*=cfg.camera*(cfg.flight if flying else 1.0)
 pivot.rotation.y-=look.x
 pivot.rotation.x=clamp(pivot.rotation.x-look.y,-1.12,0.75)
 var stick=(Input.get_vector("left","right","forward","back",cfg.deadzone)+controls.touch).limit_length()
 var dir=Vector3(stick.x,0,stick.y).rotated(Vector3.UP,pivot.rotation.y)
 var boost=Input.is_action_pressed("boost")
 var jump=Input.is_action_pressed("jump")
 var down=Input.is_action_pressed("descend")
 var grounded=is_on_floor()
 grace=0.13 if grounded else grace-dt
 jump_buffer=0.15 if Input.is_action_just_pressed("jump") else jump_buffer-dt
 dash_time-=dt
 cooldown-=dt
 invulnerable-=dt
 roll-=dt
 parry-=dt
 if Input.is_action_just_pressed("guard"): parry=0.2
 guard=not civilian and Input.is_action_pressed("guard")
 shield.visible=guard
 if not Input.is_action_pressed("swing"):length_limit=0
 if not civilian and Input.is_action_just_pressed("swing"):attach()
 if not civilian and Input.is_action_just_pressed("fly"):
  length_limit=0
  flying=not flying
  if flying and grounded: velocity.y=6
  jump_buffer=0
 if not civilian and Input.is_action_just_pressed("dash") and dash_time < -0.43:
  var dodge=dir.normalized() if dir.length()>0.1 else Vector3.FORWARD.rotated(Vector3.UP,pivot.rotation.y)
  velocity.x=dodge.x*24
  velocity.z=dodge.z*24
  invulnerable=0.27
  dash_time=0.17
 var horizontal=Vector3(velocity.x,0,velocity.z)
 var tuning=TUNING[origin]
 var speed=tuning.speed if boost else (tuning.flight if flying else 7.0)
 if civilian: speed=7 if boost else 4.4
 if guard: speed*=0.48
 if dash_time<=0 and length_limit==0:
  var accel=69 if grounded or flying else (32 if assists.get("air steering",true) else 5)
  if dir.length()<0.1 and not grounded and not flying: accel=3
  horizontal=horizontal.move_toward(dir*speed,dt*accel)
  velocity.x=horizontal.x
  velocity.z=horizontal.z
 if length_limit>0:
  swing(dt,dir)
 elif flying:
  state="Flight"
  var lift=(float(jump)-float(down))*12
  if lift or assists.get("flight stabilization",true):
   velocity.y=move_toward(velocity.y,lift,dt*34)
  if grounded and down: flying=false
 elif jump_buffer>0 and grace>0:
  velocity.y=10
  grace=0
  jump_buffer=0
  state="Jump"
 else:
  velocity.y-=26*dt
  state="Ground" if grounded else "Air"
  if not civilian and origin==1 and jump and velocity.y < -2.2:
   velocity.y=-2.2
   state="Glide"
  if dir.length()>0.2:
   var ahead=dir.normalized()*1.15
   var low=position+Vector3.UP*0.42
   var high=position+Vector3.UP*1.55
   if ray(low,low+ahead) and not ray(high,high+ahead):
    var tall=not ray(low+Vector3.UP*0.5,low+Vector3.UP*0.5+ahead).is_empty()
    if grounded and assists.get("auto vault" if tall else "auto hurdle",true):
     velocity.y=9.6 if tall else 7.6
     state="Vault"
    elif not grounded and velocity.y<0 and jump and assists.get("auto ledge grab",true):
     velocity.y=7
     state="Mantle"
   elif not civilian and is_on_wall() and jump and not grounded:
    if jump_buffer>0:
     velocity+=get_wall_normal()*12
     velocity.y=10
     jump_buffer=0
    elif assists.get("auto climb",true):
     velocity.y=5.5
     state="Climb"
 var fall=velocity.y
 move_and_slide()
 if is_on_floor() and fall < -12:
  if assists.get("auto landing roll",true) and horizontal.length()>3: roll=0.34
  else: state="Landing"
 if position.y< -8 or position.length()>75:
  reset()
  recovered.emit()
 if dash_time>0: state="Dash"
 if roll>0: state="Roll"
 if dir.length()>0.1: visual.rotation.y=lerp_angle(visual.rotation.y,atan2(-dir.x,-dir.z),min(1,dt*16))
 buffer-=dt
 if not civilian and (Input.is_action_just_pressed("blast") or Input.is_action_just_pressed("strike") or Input.is_action_just_pressed("mouse_hit")):
  queued="blast" if Input.is_action_just_pressed("blast") else "strike"
  buffer=0.19
 var fire=buffer>0 and cooldown<=0
 if fire:
  cooldown=0.47 if queued=="blast" else 0.27
  buffer=0
  if queued=="blast":blast_pose=.34
 blast_pose=max(0,blast_pose-dt)
 visual.animate(self,dt,boost,carrying)
 if fire:attack.emit(queued)
 cable.visible=length_limit>0
 if cable.visible:
  var from=visual.hand("L")
  cable.global_position=(from+hook)/2
  cable.scale=Vector3(.045,.045,from.distance_to(hook))
  cable.look_at(hook,Vector3.UP)
  cable.material_override.albedo_color=Color("a7b7d1" if origin else "13edff")
 camera.fov=lerp(camera.fov,78.0 if boost else 68.0,dt*5)
