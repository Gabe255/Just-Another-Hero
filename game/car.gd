extends RigidBody3D
## Every car in town. It sits or drives frozen until something hits it. Then it is a ton of metal: it
## slides, rolls, knocks the next one along, and somebody tows it home once you've left.
const LAYER=4 # cars have their own, so cameras, aim and wall runs don't trip over them
const HALF=Vector3(.93,.48,2.0)
signal crunched(car,at,speed)
signal loosened(car)
var skin # the painted body
var lane=0.0 # which side of Loop Street it drives on
var driven=false # somebody's inside: it gets shoved, never flipped
var loose=false
var still=0.0
var alarm=0.0
var was=Vector3.ZERO
var fresh=0
var drift=0.0 # 1 when it starts steering back into its lane, 0 once it's there
var from:Transform3D

func _init():
 collision_layer=LAYER
 collision_mask=1|LAYER
 mass=1100
 freeze_mode=RigidBody3D.FREEZE_MODE_KINEMATIC
 freeze=true
 continuous_cd=true
 center_of_mass_mode=RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
 center_of_mass=Vector3(0,-.25,0)
 physics_material_override=PhysicsMaterial.new()
 physics_material_override.friction=.75
 physics_material_override.bounce=.15
 max_contacts_reported=4
 body_entered.connect(bump)

func _ready():
 for q in [[Vector3(0,-.05,0),HALF*2],[Vector3(0,.76,-.1),Vector3(1.5,.68,2.0)]]:
  var s=CollisionShape3D.new()
  s.shape=BoxShape3D.new()
  s.shape.size=q[1]
  s.position=q[0]
  add_child(s)

# push is the speed it leaves with, at is where it was hit.
func knock(push,at):
 if collision_layer==0:return
 if driven:push=Vector3(push.x,0,push.z).limit_length(5.5)
 elif not has_meta("home"):set_meta("home",transform)
 if not loose:loosened.emit(self)
 loose=true
 freeze=false
 contact_monitor=true
 sleeping=false
 still=0
 fresh=3
 if not driven and alarm<=0:alarm=5.0
 apply_impulse(push*mass,(at-global_position).limit_length(1.5)*(.35 if driven else 1.0))

func bump(o):
 if o is RigidBody3D and o.has_method("knock") and not o.loose and was.length()>3:o.knock(was*.55+Vector3.UP*minf(was.length()*.12,2.5),(global_position+o.global_position)*.5)

# One tick of being nobody's car.
func roll(dt):
 var v=linear_velocity
 var jolt=(was-v).length()
 was=v
 fresh-=1
 if fresh<0 and jolt>4:crunched.emit(self,global_position,jolt)
 still=still+dt if v.length()<.4 else 0.0

func upright():return global_basis.y.y>.75

func park(to=null):
 loose=false
 freeze=true
 contact_monitor=false
 was=Vector3.ZERO
 alarm=0
 collision_layer=LAYER
 linear_velocity=Vector3.ZERO
 angular_velocity=Vector3.ZERO
 if to==null:return
 transform=to
 skin.scale=Vector3.ONE
 skin.rotation.z=0
 reset_physics_interpolation()

# The driver shakes it off and pulls back into the lane.
func recover():
 from=transform
 drift=1.0
 park()

# Where the lane wants it this tick.
func steer(p,yaw,dt,shown=true):
 var to=Transform3D(Basis(Vector3.UP,yaw),p)
 if drift>0:
  drift=maxf(0,drift-dt*.7)
  to=to.interpolate_with(Transform3D(from.basis,Vector3(from.origin.x,p.y,from.origin.z)),smoothstep(0,1,drift))
 transform=to
 visible=shown
 collision_layer=LAYER if shown else 0

# Closest bit of bodywork to a point.
func nearest(p):return to_global(to_local(p).clamp(-HALF,HALF))
