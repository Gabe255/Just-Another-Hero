extends MultiMeshInstance3D
## Pocket change. It jumps out of beaten crooks, bounces, then comes to whoever earned it.
const WORTH=2
const MOST=40
var coins=[] # [position, velocity, age]
var game
var ring=0.0 # the chime climbs while they keep coming

func _ready():
 top_level=true
 var disc=CylinderMesh.new()
 disc.top_radius=.085
 disc.bottom_radius=.085
 disc.height=.03
 disc.radial_segments=10
 disc.rings=1
 var gold=StandardMaterial3D.new()
 gold.albedo_color=Color("ffd23c")
 gold.emission_enabled=true
 gold.emission=Color("c98a12")
 gold.metallic_specular=0
 disc.material=gold
 multimesh=MultiMesh.new()
 multimesh.transform_format=MultiMesh.TRANSFORM_3D
 multimesh.mesh=disc
 multimesh.instance_count=MOST
 multimesh.visible_instance_count=0
 cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF

func drop(at,n):
 for i in n:
  if coins.size()>=MOST:return
  var a=TAU*randf()
  coins.append([at+Vector3.UP*.5,Vector3(cos(a)*randf_range(1,2.6),randf_range(3.6,5.6),sin(a)*randf_range(1,2.6)),-i*.05])

func clear():coins.clear()

func tick(dt):
 ring=maxf(0,ring-dt*1.5)
 var to=game.hero.position+Vector3.UP*1.0
 for c in coins.duplicate():
  c[2]+=dt
  var gap=to-c[0]
  if c[2]>.65 and gap.length()<18:
   c[1]=c[1].lerp(gap.normalized()*(9+c[2]*9),1-exp(-dt*9))
   if gap.length()<.6:
    coins.erase(c)
    game.city.data.money+=WORTH
    ring=minf(ring+.12,1.0)
    game.sfx.play("coin",1.0+ring*.5,-9)
    continue
  else:
   c[1].y-=20*dt
   if c[0].y<.09 and c[1].y<0:c[1]=Vector3(c[1].x*.5,-c[1].y*.42 if c[1].y<-1.2 else 0.0,c[1].z*.5)
  c[0]+=c[1]*dt
  if c[2]>12:coins.erase(c)
 multimesh.visible_instance_count=coins.size()
 for i in coins.size():multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,coins[i][2]*7+i)*Basis(Vector3.RIGHT,PI/2),coins[i][0]))
