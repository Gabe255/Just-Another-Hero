extends Node3D
## Breakable street: bodies, cars and landings knock furniture flying, burst hydrants, dent cars and crack walls.
## Everything grows back once the hero is out of sight. A loose street sign doubles as a weapon.
const LOOSE=["Bin","Bench","Barrier","Hydrant","Cone","Postbox","Newsbox","Sign"]
const CHIPS={"Bin":"3f5f58","Bench":"b0703c","Barrier":"ff9a3d","Hydrant":"d8323a","Cone":"f36a2c","Postbox":"2b5fb8","Newsbox":"f0b429","Sign":"8f99ad"}
const REGROW=75.0
const SWINGS=7
var game
var spots=[] # the borough's list: {id, pose, mesh, j, down}
var flying=[] # [node, velocity, spin, life]
var jets=[] # [node, life]
var marks=[]
var weapon=null
var swings=0
var bits=BoxMesh.new()
var paints={}
var wrecked=0 # furniture broken with no crime going on

# One mesh with painted parts: [shape, size, position, color]. Matches the borough's enamel shader.
static func forge(parts):
 var out=ArrayMesh.new()
 var tool=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for p in parts:
  var shape=BoxMesh.new() if p[0]=="box" else CylinderMesh.new()
  if p[0]!="box":
   shape.radial_segments=10
   shape.rings=1
   shape.height=1
   shape.top_radius=.12 if p[0]=="cone" else .5
   shape.bottom_radius=.5
  var a=shape.get_mesh_arrays()
  tool.set_color(Color(p[3]).srgb_to_linear())
  tool.set_uv(Vector2(1,0))
  for i in a[Mesh.ARRAY_INDEX]:
   tool.set_normal((a[Mesh.ARRAY_NORMAL][i]/p[1]).normalized())
   tool.add_vertex(a[Mesh.ARRAY_VERTEX][i]*p[1]+p[2])
 tool.index()
 return tool.commit(out)

static func kit():
 var red="d8323a"
 return {
  "Hydrant":forge([["cyl",Vector3(.42,.08,.42),Vector3(0,.04,0),"8d2029"],["cyl",Vector3(.3,.6,.3),Vector3(0,.36,0),red],["cyl",Vector3(.36,.07,.36),Vector3(0,.64,0),"8d2029"],["cone",Vector3(.28,.16,.28),Vector3(0,.75,0),red],["box",Vector3(.5,.13,.13),Vector3(0,.46,0),"f2e6d0"]]),
  "Cone":forge([["box",Vector3(.42,.05,.42),Vector3(0,.025,0),"c94e18"],["cone",Vector3(.32,.62,.32),Vector3(0,.34,0),"f36a2c"],["cyl",Vector3(.22,.12,.22),Vector3(0,.34,0),"f6efe2"]]),
  "Postbox":forge([["box",Vector3(.56,.92,.5),Vector3(0,.62,0),"2b5fb8"],["cyl",Vector3(.56,.12,.5),Vector3(0,1.1,0),"1f4a94"],["box",Vector3(.36,.06,.02),Vector3(0,.9,-.26),"101526"],["box",Vector3(.3,.2,.02),Vector3(0,.6,-.26),"f6efe2"],["box",Vector3(.5,.16,.44),Vector3(0,.08,0),"16305f"]]),
  "Newsbox":forge([["box",Vector3(.52,.66,.46),Vector3(0,.72,0),"f0b429"],["box",Vector3(.4,.34,.02),Vector3(0,.82,-.24),"f6efe2"],["box",Vector3(.36,.06,.03),Vector3(0,.9,-.25),"c4303b"],["box",Vector3(.09,.4,.09),Vector3(0,.2,0),"4a5266"],["box",Vector3(.44,.05,.4),Vector3(0,.03,0),"4a5266"]]),
  "Sign":forge([["cyl",Vector3(.09,2.7,.09),Vector3(0,1.35,0),"8f99ad"],["box",Vector3(.62,.62,.05),Vector3(0,2.42,-.03),"f6efe2"],["box",Vector3(.52,.52,.06),Vector3(0,2.42,-.035),red],["box",Vector3(.36,.1,.07),Vector3(0,2.42,-.04),"f6efe2"]])}

func setup(g):
 game=g
 spots=g.block.borough.loose

func reset():
 drop()
 for f in flying+jets:f[0].queue_free()
 for m in marks:if is_instance_valid(m):m.queue_free()
 flying.clear()
 jets.clear()
 marks.clear()
 for s in spots:restore(s)
 wrecked=0

func restore(s):
 if s.down<=0:return
 s.down=0
 s.mesh.set_instance_transform(s.j,s.pose)

func remove(s):
 s.down=REGROW
 s.mesh.set_instance_transform(s.j,Transform3D(Basis.from_scale(Vector3.ONE*.001),s.pose.origin))

func paint(code,glow=false):
 var key=code+str(glow)
 if not paints.has(key):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(code)
  if glow:m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  paints[key]=m
 return paints[key]

func chip(at,size,code,v,glow=false,life=1.6):
 if flying.size()>70:return
 var n=MeshInstance3D.new()
 add_child(n)
 n.mesh=bits
 n.material_override=paint(code,glow)
 n.scale=size
 n.position=at
 n.rotation=Vector3(randf()*TAU,randf()*TAU,0)
 flying.append([n,v,Vector3(randf_range(-9,9),randf_range(-9,9),0),life])

func scatter():return Vector3(randf_range(-1,1),randf_range(.3,1),randf_range(-1,1))

# Everything loose within reach goes flying along the push.
func burst(at,radius,push):
 if at.y>2.6:return 0
 var count=0
 for s in spots:
  var o=s.pose.origin
  if s.down<=0 and Vector2(o.x-at.x,o.z-at.z).length()<radius:
   topple(s,push+(o-at).normalized()*2)
   count+=1
 if count:
  game.sfx.play("clatter",randf_range(.85,1.15),-3)
  if game.city.events.active=="" and game.incident.info.closed:wrecked+=count
 return count

func topple(s,push):
 remove(s)
 var o=s.pose.origin
 var v=Vector3(push.x,0,push.z).limit_length(13)*.8+Vector3.UP*randf_range(3.5,6.0)
 var n=MeshInstance3D.new()
 add_child(n)
 n.mesh=game.block.borough.library[s.id]
 n.material_override=game.block.borough.enamel()
 n.transform=s.pose
 n.position.y+=.1
 flying.append([n,v,Vector3(randf_range(-7,7),randf_range(-3,3),randf_range(-7,7)),6.0])
 for i in 4:chip(o+Vector3.UP*.5,Vector3(.16,.05,.12)*randf_range(.7,1.6),CHIPS[s.id],scatter()*4+v*.4)
 if s.id=="Newsbox":
  for i in 5:chip(o+Vector3.UP*.8,Vector3(.24,.01,.3),"f6efe2",scatter()*3+Vector3.UP*3,false,2.6)
 if s.id=="Hydrant":gush(o)

# A burst hydrant throws whoever stands on it and keeps spraying for a while.
func gush(at):
 var root=Node3D.new()
 add_child(root)
 root.position=at
 for i in 9:
  var n=MeshInstance3D.new()
  root.add_child(n)
  n.mesh=bits
  n.material_override=paint("9fe4ff" if i%3 else "f2fcff",true)
 jets.append([root,13.0])
 game.sfx.play("spray",1,-4)
 var gang=game.city.events.gang
 if gang and not gang.quiet:gang.area(at,1.9,2)

# Something solid was hit by a body moving this fast.
func against(wall,speed):
 var car=car_of(wall.collider)
 if car:
  dent(car,wall.position,wall.normal)
  car.knock(-wall.normal*minf(speed*.22,3.0),wall.position)
  return
 crack(wall.position,wall.normal)
 # Street-level fronts in the shopping districts are mostly window.
 var zone=game.block.districts.zone(wall.position)
 if speed>6 and wall.position.y<3.2 and absf(wall.normal.y)<.3 and zone in ["WESTBROOK","THE STRIP","CENTRAL DISTRICT"]:glass(wall.position,wall.normal)

const CAR=preload("res://car.gd")
func car_of(n):
 while n and n!=self:
  if n is CAR:return n
  n=n.get_parent()
 return null

func dent(car,at,normal):
 var body=car.skin
 body.scale.y=maxf(.8,body.scale.y*.93)
 body.rotation.z=clampf(body.rotation.z+randf_range(-.03,.03),-.06,.06)
 glass(at,normal)
 game.sfx.play("clatter",.7,0)
 game.sfx.play("alert",.7,-9)

func glass(at,normal):
 for i in 11:chip(at+scatter()*.35,Vector3(.16,.015,.12)*randf_range(.5,1.5),"c9f1ff",normal*randf_range(1.5,5)+scatter()*2.4,true,1.3)
 game.sfx.play("glass",randf_range(.9,1.15),-4)

# A star-shaped crack where somebody hit the wall.
func crack(at,normal):
 if normal.length()<.5:return # the hit started inside the wall
 var mark=Node3D.new()
 add_child(mark)
 mark.position=at+normal*.02
 mark.look_at(at+normal*2,Vector3.RIGHT if absf(normal.y)>.9 else Vector3.UP)
 for i in 7:
  var a=i*TAU/7+randf()*.5
  var size=randf_range(.35,.85)
  var line=MeshInstance3D.new()
  mark.add_child(line)
  line.mesh=bits
  line.material_override=paint("12141f",true)
  line.position=Vector3(cos(a),sin(a),0)*size*.5
  line.scale=Vector3(size,.05,.02)
  line.rotation.z=a
 marks.append(mark)
 if marks.size()>12:marks.pop_front().queue_free()

# ---------- the sign ----------
func brawling():
 var gang=game.city.events.gang
 return gang!=null and not gang.quiet and not gang.standing().is_empty()

func loose_sign():
 if weapon or not brawling() or game.hero.civilian or game.city.events.hands_full() or not game.hero.is_on_floor():return null
 for s in spots:
  if s.id=="Sign" and s.down<=0 and s.pose.origin.distance_to(game.hero.position)<1.9:return s
 return null

func take():
 var s=loose_sign()
 if s==null:return
 remove(s)
 weapon=MeshInstance3D.new()
 add_child(weapon)
 weapon.mesh=game.block.borough.library.Sign
 weapon.material_override=game.block.borough.enamel()
 swings=SWINGS
 hold()
 game.sfx.play("clatter",.8)
 crack(s.pose.origin+Vector3.UP*.02,Vector3.UP)
 for i in 6:chip(s.pose.origin,Vector3(.12,.1,.12),"9a94a0",scatter()*3.5)

func drop():
 if weapon:weapon.queue_free()
 weapon=null

# Gripped a third of the way up, sign end out.
func hold():
 var v=game.hero.visual
 var out=(v.hand("R")-v.joint("ForeArm.R")).normalized()
 var front=-v.global_basis.z
 var up=(out*.75+front*.35+Vector3.UP*.25).normalized()
 var side=up.cross(front if absf(up.dot(front))<.95 else Vector3.UP).normalized()
 weapon.transform=Transform3D(Basis(side,up,side.cross(up)),v.hand("R")-up*.72)

# One wide sweep: everybody in front leaves.
func sweep(gang):
 var h=game.hero
 var front=-h.visual.global_basis.z
 var hits=0
 for t in gang.standing():
  var gap=gang.chest(t)-h.position-Vector3.UP
  gap.y=0
  if gap.length()<3.9 and gap.normalized().dot(front)>-.25:
   gang.hurt(t,3,gap.normalized(),true,5.5)
   hits+=1
 if hits==0:return false
 game.landed(h.position+front*2+Vector3.UP,"Sweep")
 h.fx.impact(h.position+front*2+Vector3.UP,1.3)
 game.sfx.play("clatter",.6,2)
 swings-=1
 if swings<=0:
  for i in 9:chip(h.visual.hand("R"),Vector3(.2,.05,.1),["8f99ad","d8323a"][i%2],scatter()*5)
  drop()
 return true

func _process(dt):
 if game==null:return
 if weapon:
  if game.hero.civilian or not brawling():drop()
  else:hold()
 for f in flying.duplicate():
  var n=f[0]
  f[3]-=dt
  if f[3]<=0:
   n.queue_free()
   flying.erase(f)
   continue
  f[1].y-=17*dt
  n.position+=f[1]*dt
  n.rotation+=f[2]*dt
  if n.position.y<.1 and f[1].y<0:
   n.position.y=.1
   f[1]=Vector3(f[1].x*.55,-f[1].y*.32,f[1].z*.55)
   f[2]*=.5
   if f[1].length()<1.3:
    f[1]=Vector3.ZERO
    f[2]=Vector3.ZERO
  if f[3]<.4:n.scale*=1-dt*5
 for j in jets.duplicate():
  j[1]-=dt
  var power=clampf(j[1]/2.0,0,1)
  if j[1]<=0:
   j[0].queue_free()
   jets.erase(j)
   continue
  for i in j[0].get_child_count():
   var t=fposmod(j[1]*1.7+i/9.0,1.0)
   var n=j[0].get_child(i)
   var a=i*2.4
   n.position=Vector3(cos(a)*t*t*1.3,(5.6*t-5.4*t*t)*power*1.9+.2,sin(a)*t*t*1.3)
   n.scale=Vector3(.2,.9*(1-t)+.15,.2)*(.5+power*.6)

# Called with the fight clock: running into things at speed, and the street healing itself.
func tick(dt):
 var h=game.hero
 var flat=Vector2(h.velocity.x,h.velocity.z).length()
 if flat>13 and h.position.y<1.3 and not h.civilian:burst(h.position,.85,h.velocity*.7)
 for s in spots:
  if s.down<=0:continue
  s.down-=dt
  if s.down<=0:
   if s.pose.origin.distance_to(h.position)<38:s.down=4.0
   else:
    s.down=.01
    restore(s)
