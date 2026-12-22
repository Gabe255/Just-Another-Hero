extends MeshInstance3D
## Transient strips share one dynamic surface. All endpoints are in world space.
var lines:=ImmediateMesh.new()
var material:=StandardMaterial3D.new()
var pulses: Array=[]
var bolts: Array=[]
var active:=false
var eye:=Vector3.ZERO
var count:=0
var mode:="off"
static var BLUE=Color(.06,.37,1,.88)
static var CYAN=Color(.14,.91,1,.93)
const WHITE=Color(.91,1,1)
static var FADE=Color(.01,.23,1,0)

func _ready():
 top_level=true
 global_transform=Transform3D.IDENTITY
 physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 material.vertex_color_use_as_albedo=true
 material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 material.cull_mode=BaseMaterial3D.CULL_DISABLED
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 mesh=lines

func clear():
 lines.clear_surfaces()
 bolts.clear()
 pulses.clear()
 mode="off"
 count=0

func bolt(a,b,electric):
 bolts.append([a,b,electric,.17])

func impact(p,r):
 pulses.append([p,r,.26])

func vertex(v,c):
 lines.surface_set_color(c)
 lines.surface_add_vertex(v)

func strip(a: Vector3,b: Vector3,w: float,t: float,c: Color,d: Color):
 if a.distance_squared_to(b)<.000001:return
 if not active:
  lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES,material)
  active=true
 var normal=(b-a).cross(eye-a).normalized()
 var x=normal*w
 var y=normal*t
 vertex(a+x,c)
 vertex(a-x,c)
 vertex(b+y,d)
 vertex(a-x,c)
 vertex(b-y,d)
 vertex(b+y,d)
 count+=1

func spark(a: Vector3,b: Vector3,width: float,seed_value: float,scatter: float):
 var last=a
 for j in range(1,8):
  var t=j/7.0
  var v=seed_value+j*18.17
  var next=a.lerp(b,t)+Vector3(sin(v),cos(v*4.5),sin(v*3.3))*sin(PI*t)*scatter
  strip(last,next,width*1.8,width*1.9,BLUE,BLUE)
  strip(last,next,width,width*.65,WHITE,CYAN)
  last=next

# Cuffs follow the live hand bones. Segmented rings distinguish armor from the energy suit.
func cuff(h,side,radius,clockwise):
 var palm=h.visual.hand(side)
 var axis=(palm-h.visual.joint("ForeArm."+side)).normalized()
 var a=axis.cross(h.visual.global_basis.x).normalized()
 var b=axis.cross(a)
 var start=h.clock*clockwise*9.
 for j in 16:
  if h.origin==1 and j%4==3:continue
  var t=start+TAU*j/16
  var radial=a*cos(t)+b*sin(t)
  var next=a*cos(t+TAU/16)+b*sin(t+TAU/16)
  var point=palm+radial*radius
  var end=palm+next*radius
  strip(point,end,.033,.032,BLUE,CYAN)
  strip(point,end,.011,.009,WHITE,WHITE)
  if j%4==0:
   strip(point,point+axis*.19,.022,0,WHITE,FADE)

func tick(h,dt):
 lines.clear_surfaces()
 active=false
 count=0
 mode="off"
 if not h.controls.cfg.get("effects",true):
  clear()
  return
 eye=h.camera.global_position
 for burst in pulses.duplicate():
  burst[2]-=dt
  if burst[2]<=0:
   pulses.erase(burst)
   continue
  var t=1-burst[2]/.26
  var center=burst[0]+Vector3.UP*.09
  var radius=burst[1]*(1-pow(1-t,3))
  var color=WHITE.lerp(FADE,t)
  for j in 22:
   var angle=j*TAU/22
   var a=Vector3(cos(angle),0,sin(angle))
   var b=a.rotated(Vector3.UP,-TAU/22)
   strip(center+a*radius,center+b*radius,.036,.036,color,color)
   if j%2==0:
    strip(center+a*radius*.54,center+a*radius*1.35+Vector3.UP*(.31+.16*sin(j)),.041,0,CYAN.lerp(FADE,t),color)
 for ray in bolts.duplicate():
  ray[3]-=dt
  if ray[3]<=0:
   bolts.erase(ray)
   continue
  var size=ray[3]*.55
  strip(ray[0],ray[1],size,size*.55,BLUE,CYAN)
  strip(ray[0],ray[1],size*.46,size*.22,WHITE,WHITE)
  if ray[2]:spark(ray[0],ray[1],size*.22,floor(h.clock*32),.23)
 if not h.civilian:
  var speed=h.velocity.length()
  var fast=speed>11 or h.dash_time>0
  var time=floor(h.clock*22)
  var back=h.visual.global_basis.z
  for side in ["L","R"]:
   if h.combat.move=="Pulse":
    cuff(h,side,.115+.12*h.combat.extension(),1 if side=="L" else -1)
   elif side=="R" and (h.combat.counter_time>0 or h.combat.move in ["Comet","Counter"]):
    cuff(h,side,.16+.075*h.combat.extension(),1)
   var foot=h.visual.joint("Foot."+side)
   var palm=h.visual.hand(side)
   if h.origin==1 and (h.flying or fast):
    mode="thrusters"
    var axis=(back*.23- h.visual.global_basis.y).normalized() if h.flying else back
    var nozzle=foot+axis*.11
    var length=(.39+minf(speed*.032,.81))*(1+.09*sin(h.clock*38))
    strip(nozzle,nozzle+axis*length,.115,.006,CYAN,FADE)
    strip(nozzle,nozzle+axis*length*.75,.059,0,WHITE,CYAN)
    strip(nozzle,nozzle+axis*length*.43,.035,0,WHITE,WHITE)
   elif h.origin==0 and (fast or h.guard or h.flying or h.combat.move!=""):
    mode="lightning"
    spark(palm,h.visual.joint("UpperArm."+side),.013,time,.082)
    if fast:
     var trail=-h.velocity.normalized()*minf(speed*.082,2.2)
     spark(palm,palm+trail,.016,time+8,.11)
     strip(foot,foot+trail,.062,0,CYAN,FADE)
     spark(foot,foot+trail*.78,.014,time+13,.088)
 if active:lines.surface_end()
