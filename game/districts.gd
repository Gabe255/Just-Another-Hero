extends "res://westbrook.gd"
## The wider city ringed around Westbrook: Central District (N), The Strip (NE), Iron Harbor (E, docks on the bay),
## Bayview (SE), Evergreen Park (S), University District (W, SW). Avenues at x=±40, z=40, z=-42.
## Visuals batch per district (lit and neon); every solid piece is a box shape on one static body.
const NEON=["ff3fa4","3fe8ff","ffd23f","9b5bff","4dff8a","ff7a3f"]
const PASTEL=["f2d7c4","c9e2f2","f6eab0","d6ecc9","e8cde6","f4f1ea","bfd8d2"]
const PAINTS=["c94f4f","3a7bd5","f2b33d","3f8f6f","e8742f","8357be","e8e2d0","2f3f6a"]
var block
var body=StaticBody3D.new()
var glowkit
var flatkit
var rng=RandomNumberGenerator.new()
# Ring-road traffic on the avenues: [car, lane(0 outer clockwise / 1 inner counter), distance along lane].
var ring=[]
const RING=[Vector2(-40,-42),Vector2(40,-42),Vector2(40,40),Vector2(-40,40)]
const LANE_OFFSET=[1.75,-1.75]
var roads=[Rect2(-8.5,-35.5,17,71)] # asphalt footprints; parked cars must fit inside one
var kerbside=[]

# Loops traffic drives: the ring first, then harbor side, uptown and Bayview.
const LOOPS=[RING,
 [Vector2(40,-42),Vector2(82,-42),Vector2(82,40),Vector2(40,40)],
 [Vector2(-80,-82),Vector2(40,-82),Vector2(40,-42),Vector2(-80,-42)],
 [Vector2(40,40),Vector2(82,40),Vector2(82,82),Vector2(40,82)]]
# Crossings and the sides traffic can enter from: N, S, W, E.
const JUNCTIONS=[[-40,-42,"NSWE"],[40,-42,"NSWE"],[-40,40,"NSWE"],[40,40,"NSWE"],[-80,-42,"NWE"],[0,-42,"NWE"],[80,-42,"NSWE"],[82,40,"NSWE"],[0,40,"NWE"],[-80,-82,"NSWE"],[0,-82,"NSWE"],[-40,-82,"NSWE"],[40,-82,"NSW"],[82,82,"NSWE"],[40,82,"NSE"]]
const HEADING={"N":Vector2(0,1),"S":Vector2(0,-1),"W":Vector2(1,0),"E":Vector2(-1,0)}
const BEND=5.5 # cars start turning this far from the middle of a crossing
const LAMP={"red":"ff3425","amber":"ffce22","green":"16ff92","off":"2a2f45"}
var beat=0.0
var lamps=[] # [axis, color slot, material]
var stops={} # loop -> lane -> [distance, axis]
var blockers=[] # parked emergency vehicles
var sirens=[] # moving ones: traffic pulls over

# A car the camera has backed into would fill the screen with its insides.
func clear_of(p):
 var eye=get_viewport().get_camera_3d() if is_inside_tree() else null
 return eye==null or eye.global_position.distance_squared_to(p)>6.0

func ring_corners(loop,lane):
 var c=LOOPS[loop]
 return c if lane==0 else [c[0],c[3],c[2],c[1]]

# 2 go, 1 slow, 0 stop. Axis 0 runs north-south, axis 1 east-west.
func light(axis):
 var t=fposmod(beat-(10.0 if axis==1 else 0.0),20.0)
 return 2 if t<7.6 else (1 if t<9.4 else 0)

func spot(corners,i,u,off):
 var a=corners[i%4]
 var way=(corners[(i+1)%4]-a).normalized()
 return a+way*u+Vector2(-way.y,way.x)*off

func ring_point(lane,t,loop=0):
 var corners=ring_corners(loop,lane)
 var off=LANE_OFFSET[lane]
 var total=0.0
 for i in 4:total+=corners[i].distance_to(corners[(i+1)%4])
 t=fposmod(t,total)
 for i in 4:
  var a=corners[i]
  var b=corners[(i+1)%4]
  var len=a.distance_to(b)
  if t<=len:
   var side=off*(1 if lane==0 else -1)
   var from=i if t>=BEND else i+3
   if t>=BEND and t<=len-BEND:
    var p=spot(corners,i,t,side)
    return [Vector3(p.x,0,p.y),atan2((b-a).x,(b-a).y),total]
   # Round the corner on a curve instead of snapping through it.
   var seg=corners[from%4].distance_to(corners[(from+1)%4])
   var one=spot(corners,from,seg-BEND,side)
   var three=spot(corners,from+1,BEND,side)
   var in_way=(corners[(from+1)%4]-corners[from%4]).normalized()
   var two=one+in_way*in_way.dot(three-one)
   var k=(t+BEND)/(BEND*2) if t<BEND else (t-len+BEND)/(BEND*2)
   var p=one.lerp(two,k).lerp(two.lerp(three,k),k)
   var way=(two-one).lerp(three-two,k)
   return [Vector3(p.x,0,p.y),atan2(way.x,way.y),total]
  t-=len
 return [Vector3(corners[0].x,0,corners[0].y),0.0,total]

func spawn_traffic():
 var lite=preload("res://patrol.gd").lite()
 for loop in LOOPS.size():
  for lane in 2:
   stops[[loop,lane]]=stop_lines(loop,lane)
   var count=[7,2 if lite else 3,2 if lite else 4,1 if lite else 2][loop]
   var total=ring_point(lane,0,loop)[2]
   for k in count:
    var car=block.vehicle(0,0,PAINTS[(k*3+lane+loop)%PAINTS.size()])
    beam(car)
    car.driven=true
    ring.append([car,lane,k*total/count+lane*20,loop,total,0.0,Vector3.FORWARD])
 advance(0)

var beam_mat
func beam(car):
 if not beam_mat:
  beam_mat=ShaderMaterial.new()
  beam_mat.shader=preload("res://assets/city/beam.gdshader")
  kit.windows.append(beam_mat)
 var n=MeshInstance3D.new()
 n.mesh=PlaneMesh.new()
 n.mesh.size=Vector2(4.2,8.5)
 n.material_override=beam_mat
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.visibility_range_end=60
 n.position=Vector3(0,-.48,6.4)
 car.add_child(n)

# Where each lane has to wait: just short of the stripes of every crossing it drives into.
func stop_lines(loop,lane):
 var out=[]
 var corners=ring_corners(loop,lane)
 var base=0.0
 for i in 4:
  var a=corners[i]
  var way=corners[(i+1)%4]-a
  var len=way.length()
  way/=len
  for j in JUNCTIONS:
   var gap=Vector2(j[0],j[1])-a
   var along=gap.dot(way)
   if absf(gap.cross(way))<3.0 and along>12 and along<len+3:out.append([base+along-10.6,0 if absf(way.y)>.5 else 1])
  base+=len
 return out

func advance(dt):
 beat+=dt
 for l in lamps:
  var s=light(l[0])
  l[2].albedo_color=Color(LAMP[["red","amber","green"][l[1]]] if l[1]==s else (LAMP.off if l[1]<3 else ("f4fbff" if s==2 else "ff8a3a")))
 for c in ring:
  if c[0].loose:continue
  var here=c[0].position
  var travel=8.5*dt
  var pull=0.0
  for s in sirens:
   if is_instance_valid(s) and s.position.distance_to(here)<26:
    pull=1.0
    travel=2.2*dt
  for line in stops[[c[3],c[1]]]:
   var room=fposmod(line[0]-c[2]+c[4]*.5,c[4])-c[4]*.5
   if room>-.4 and room<20 and (light(line[1])==0 or (light(line[1])==1 and room>4)):travel=minf(travel,maxf(0,room))
  for o in ring:
   if o==c:continue
   if o[3]==c[3] and o[1]==c[1]:
    var gap=fposmod(o[2]-c[2],c[4])
    if gap>0:travel=minf(travel,maxf(0,gap-6.5))
   else: # other loops share some of the same lanes
    var d=o[0].position-here
    if absf(d.x)+absf(d.z)>12 or o[6].dot(c[6])<.5:continue
    var ahead=d.dot(c[6])
    if ahead>.5 and d.length_squared()-ahead*ahead<2.2:travel=minf(travel,maxf(0,ahead-6.5))
  for b in blockers:
   if not is_instance_valid(b):continue
   var d=b.position-here
   var ahead=d.dot(c[6])
   if ahead>0 and ahead<20 and d.length_squared()-ahead*ahead<5.5:travel=minf(travel,maxf(0,ahead-8.5))
  travel=block.room_for(c[0],c[6],travel)
  c[2]=fposmod(c[2]+travel,c[4])
  c[5]=move_toward(c[5],pull,dt*1.4)
  var at=ring_point(c[1],c[2],c[3])
  c[6]=Vector3(sin(at[1]),0,cos(at[1]))
  c[0].steer(at[0]+Vector3(-c[6].z,.53,c[6].x)*Vector3(c[5]*1.6,1,c[5]*1.6),at[1]+sin(c[5]*PI)*.12,dt,clear_of(c[0].position))

func build(b):
 block=b
 kit=b.borough
 srgb=true
 rng.seed=2026
 add_child(body)
 var earth=ShaderMaterial.new()
 earth.shader=preload("res://assets/city/ground.gdshader")
 earth.set_shader_parameter("ink",preload("res://assets/city/ground_ink.png"))
 spawn_traffic()
 for part in ["ground","central","strip","harbor","bayview","park","university","horizon"]:
  glowkit=preload("res://westbrook.gd").new()
  glowkit.srgb=true
  flatkit=preload("res://westbrook.gd").new()
  flatkit.srgb=true
  call(part)
  preload("res://block_art.gd").district(self,part)
  var node=Node3D.new()
  node.name=part
  add_child(node)
  batch(node)
  var before=node.get_child_count()
  glowkit.batch(node)
  for i in range(before,node.get_child_count()):
   node.get_child(i).multimesh.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  glowkit.free()
  # Ground layers cast no shadows: avoids acne stripes on thin slabs and saves shadow draw cost.
  before=node.get_child_count()
  flatkit.batch(node)
  for i in range(before,node.get_child_count()):
   node.get_child(i).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   node.get_child(i).material_override=earth
  flatkit.free()
 savings()
 kit.flush()
 set_time(1050.)

static func zone(p):
 if p.z<-500:return "STARLIGHT THEATER"
 if p.z<-300:return "WESTBROOK UNIVERSITY"
 if absf(p.x)<36 and absf(p.z)<37:return "WESTBROOK"
 if p.z<-37:return "THE STRIP" if p.x>40 else "CENTRAL DISTRICT"
 if p.x>40:return "BAYVIEW" if p.z>40 else "IRON HARBOR"
 if p.x<-40:return "UNIVERSITY DISTRICT"
 if p.z>40:return "EVERGREEN PARK"
 return "WESTBROOK"

func g(x,y,z,w,h,d,color,kind="box",yaw=0.0):glowkit.detail(x,y,z,w,h,d,color,kind,yaw)

func solid(x,y,z,w,h,d,color,kind="box"):
 detail(x,y,z,w,h,d,color,kind)
 var s=CollisionShape3D.new()
 s.shape=BoxShape3D.new()
 s.shape.size=Vector3(w,h,d)
 s.position=Vector3(x,y,z)
 body.add_child(s)

func words(p,yaw,text,color,px=.02,reach=160.0):
 var l=Label3D.new()
 add_child(l)
 l.position=p
 l.rotation.y=yaw
 l.text=text
 l.font_size=64
 lettering(l,clampf(px*548.,1.5,21.0),px)
 l.modulate=Color(color)
 l.outline_size=4
 l.outline_modulate=Color(color).darkened(.75)
 l.double_sided=false
 l.visibility_range_end=reach
 return l

func road(x,z,w,d):
 roads.append(Rect2(x-w*.5,z-d*.5,w,d))
 flatkit.detail(x,-.008,z,w,.01,d,"7282a8")
 flatkit.pieces[-1][3]=.2
 var along=d>w
 var n=int((d if along else w)/6)
 for k in n:
  var t=-(d if along else w)*.5+3+k*6
  if along:flatkit.detail(x,-.002,z+t,.14,.01,2.4,"fff4cb")
  else:flatkit.detail(x+t,-.002,z,2.4,.01,.14,"fff4cb")

# Wide greens are lawn, other surfaces are slabs, thin strips stay plain paint.
func pave(x,z,w,d,color,y=-.012):
 flatkit.detail(x,y,z,w,.01,d,color)
 var c=Color(color)
 if minf(w,d)>1:flatkit.pieces[-1][3]=.6 if c.g>c.r*1.2 and c.g>c.b*1.2 else .4

# A painting on a big blank wall. p is the middle of it, yaw the way it faces.
func mural(art,p,yaw,w=16.0,h=8.0):
 var n=MeshInstance3D.new()
 n.mesh=QuadMesh.new()
 n.mesh.size=Vector2(w,h)
 var m=ShaderMaterial.new()
 m.shader=preload("res://assets/city/mural.gdshader")
 m.set_shader_parameter("art",load("res://assets/city/mural_%s.jpg"%art))
 n.material_override=m
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.visibility_range_end=230
 add_child(n)
 n.position=p
 n.rotation.y=yaw
 return n

# Street posters, one mesh for the whole row. from..to runs along the wall, normal points at the street.
func pasteup(from,to,normal,count,by=.0034):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var along=Vector3.UP.cross(normal)
 var t=0.0
 for i in count:
  t+=rng.randf_range(.82,.98) if i%5<3 else rng.randf_range(1.6,4.2)
  var c=from+(to-from).normalized()*t+Vector3.UP*rng.randf_range(-.07,.07)
  if t>(to-from).length():break
  var k=[0,1,2,3,4,5,6,7,8,9,10,11][rng.randi()%12]
  var lean=rng.randf_range(-.05,.05)
  var x=(along*cos(lean)+Vector3.UP*sin(lean))*110*by
  var y=(Vector3.UP*cos(lean)-along*sin(lean))*150*by
  var uv=Vector2((k%7)/7.0,(k/7)*.5)
  for q in [[-1,1],[1,1],[1,-1],[-1,1],[1,-1],[-1,-1]]:
   st.set_normal(normal)
   st.set_uv(uv+Vector2((q[0]*.5+.5)/7.0,(.5-q[1]*.5)*.5))
   st.add_vertex(c+x*q[0]+y*q[1])
 var n=MeshInstance3D.new()
 n.mesh=st.commit()
 var m=StandardMaterial3D.new()
 m.albedo_texture=preload("res://assets/city/posters.jpg")
 m.roughness=1
 m.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
 n.material_override=m
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.visibility_range_end=60
 add_child(n)

# Nothing gets planted in the middle of a road.
func on_road(x,z):
 return absf(absf(x)-40)<5.5 or absf(z-40)<5.5 or absf(z+42)<5.5 or (absf(z+82)<5.5 and x<45) or (absf(z-82)<4.5 and x>40) or (absf(x+80)<5.5 and z<-42) or (absf(x)<5.5 and z<-42) or (absf(x)<9 and absf(z)<41) or (absf(x-81)<7.5 and z<45) or (absf(x-82)<4.5)

func junctions():
 var spots={}
 for j in JUNCTIONS:
  var wide=4.0 if j[0]==82 else 5.0
  for side in j[2]:
   var d=HEADING[side]
   var r=Vector2(-d.y,d.x)
   var c=Vector2(j[0],j[1])
   for k in range(-4,5): # stripes across the road this side
    var p=c-d*7+r*k
    if absf(k)<wide:flatkit.detail(p.x,-.001,p.y,.5 if d.x==0 else 2.0,.01,2.0 if d.x==0 else .5,"dfe9f2")
   var line=c-d*8.8+r*2.5
   flatkit.detail(line.x,-.001,line.y,4.6 if d.x==0 else .3,.01,.3 if d.x==0 else 4.6,"ffe7c8")
   var at=c+d*6.3+r*6.3
   var yaw=atan2(-d.x,-d.y)
   kit.place("Signal",Vector3(at.x,0,at.y),yaw,Vector3.ONE,110)
   var frame=Transform3D(Basis(Vector3.UP,yaw),Vector3(at.x,0,at.y))
   var axis=0 if d.x==0 else 1
   for i in 4: # red, amber, green, then the walk box on the pole
    var key=[axis,i]
    if not spots.has(key):spots[key]=[]
    spots[key].append(frame*(Vector3(-3.9,5.16-.38*i,.25) if i<3 else Vector3(0,2.75,.28)))
 for key in spots:
  var m=MultiMesh.new()
  m.transform_format=MultiMesh.TRANSFORM_3D
  m.mesh=SphereMesh.new()
  m.mesh.radius=.135
  m.mesh.height=.27
  m.mesh.radial_segments=10
  m.mesh.rings=5
  m.instance_count=spots[key].size()
  for i in m.instance_count:m.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(1,1,1)*(1.0 if key[1]<3 else .8)),spots[key][i]))
  var mat=StandardMaterial3D.new()
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  var n=MultiMeshInstance3D.new()
  n.multimesh=m
  n.material_override=mat
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(n)
  lamps.append([key[0],key[1],mat])

# The elevated line: steel legs on both kerbs of the north avenue, a shed at each end and a platform at the station.
func elevated():
 var steel="38566b"
 var z=-42.0
 solid(0,9.62,z,236,.24,4.6,"2c3f52")
 for e in [-1,1]:
  detail(0,9.22,z+e*2.0,236,.7,.3,steel)
  detail(0,9.84,z+e*.76,236,.12,.09,"a9bccb")
  detail(0,9.8,z+e*2.24,236,.14,.12,"ef9c32")
 for k in range(-58,59):detail(k*2,9.76,z,.32,.07,2.5,"4a3b36")
 for k in range(-7,8):
  var x=k*16.0
  if on_road(x,z+20) or absf(absf(x)-40)<5.5 or absf(absf(x)-80)<8 or k==0:continue
  for e in [-1,1]:
   solid(x,4.4,z+e*5.75,.5,8.8,.5,steel)
   detail(x,.25,z+e*5.75,.85,.5,.85,"6f7889")
   detail(x,8.2,z+e*4.7,.34,.5,1.6,steel)
  detail(x,8.7,z,.55,.6,12.1,steel)
  detail(x,8.98,z,.75,.12,12.3,"ef9c32")
 for e in [-1,1]:
  var x=e*117.0
  for s in [-1,1]:solid(x,13,z+s*3.1,10,7.4,.5,"7c4038")
  solid(x,16.9,z,10.6,.5,7.2,INK)
  solid(x+e*4.8,13,z,.5,7.4,6.0,"7c4038")
  detail(x-e*5.05,15.9,z,.12,1.3,6.0,steel)
  for s in [-1,1]:solid(x,4.7,z+s*3.1,1.2,9.4,1.2,"6f7889")
 # Platform over the sidewalk, reached from the station roof or by jumping up.
 solid(0,9.72,-35.2,26,.34,8.6,"8f98a8")
 detail(0,9.91,-39.2,26,.03,.4,"ffc25d")
 for k in range(-2,3):
  detail(k*5.6,11.5,-36.4,.16,3.2,.16,INK)
  detail(k*5.6,13.0,-37,.16,.2,4.4,INK)
 solid(0,13.2,-37,25,.18,4.6,"c9543f")
 for k in [-1,1]:
  detail(k*6.6,10.35,-35.9,3.0,.1,.55,"b0703c")
  detail(k*6.6,10.1,-35.9,2.6,.4,.12,INK)

# Westbrook Savings, on the blank corner across from the stadium. bank.gd robs it.
func savings():
 var at=preload("res://bank.gd").AT
 kit.place("BankFront",at,PI/2,Vector3.ONE,130)
 words(at+Vector3(1.93,4.5,0),PI/2,"WESTBROOK SAVINGS","fff4d0",.0135,90.0)
 for q in [[1.35,.075,0,2.7,.15,8.0],[1.15,.225,0,2.3,.15,8.0],[.95,.375,0,1.9,.15,8.0],[.95,5.0,0,1.9,1.3,8.1],[.2,2.5,0,.4,4.2,7.7],[1.4,2.4,-3.3,.6,3.6,.6],[1.4,2.4,-1.75,.6,3.6,.6],[1.4,2.4,1.75,.6,3.6,.6],[1.4,2.4,3.3,.6,3.6,.6]]:
  var c=CollisionShape3D.new()
  c.shape=BoxShape3D.new()
  c.shape.size=Vector3(q[3],q[4],q[5])
  c.position=at+Vector3(q[0],q[1],q[2])
  body.add_child(c)

func shelter(x,z,yaw):
 kit.place("Shelter",Vector3(x,0,z),yaw,Vector3.ONE,85)
 var back=Vector3(x,1.35,z)+Vector3(0,0,-.6).rotated(Vector3.UP,yaw)
 var turned=absf(sin(yaw))>.5
 var s=CollisionShape3D.new()
 s.shape=BoxShape3D.new()
 s.shape.size=Vector3(.12 if turned else 4.0,2.6,4.0 if turned else .12)
 s.position=back
 body.add_child(s)

func streetlamp(x,z,dx,dz):
 if on_road(x,z):return
 detail(x,2.6,z,.14,5.2,.14,INK)
 detail(x+dx*.55,5.15,z+dz*.55,.14+absf(dx)*1.1,.12,.14+absf(dz)*1.1,INK)
 g(x+dx*1.1,5.04,z+dz*1.1,.45,.08,.45,"fff2c8")
 kit.pool(Vector3(x+dx*1.1,0,z+dz*1.1))

func tree(x,z,s=1.0):
 kit.place("Linden",Vector3(x,0,z),x+z,Vector3.ONE*s*.81,85)

func car(x,z,yaw):
 var c=block.vehicle(x,z,PAINTS[rng.randi()%PAINTS.size()])
 c.rotation.y=yaw
 return c

func bench(x,z,yaw):
 kit.place("Bench",Vector3(x,0,z),yaw,Vector3.ONE,54)

# Decorative struts can be angled freely without enlarging the parkour collision.
func strut(a,b,thickness,paint):
 var axis=(b-a).normalized()
 var side=axis.cross(Vector3.UP).normalized()
 var basis=Basis(side,axis,side.cross(axis))*Basis.from_scale(Vector3(thickness,a.distance_to(b),thickness))
 pieces.append([Transform3D(basis,(a+b)*.5),Color(paint).srgb_to_linear(),"box",0.])

# Facade windows: glass bands for towers, punched windows (some lit) for low buildings.
# Street level for a glass tower: plinth, lit shopfront bays, awnings and one sign per face.
const SHOPS=["NOODLE BAR","CITY GYM","WBK BANK","BAGEL & CO","PRINT SHOP","FLOWERS","ESPRESSO","TAILOR","PHARMACY","TOY CORNER","OPTICAL","DUMPLINGS"]
const AWNING=["d1495b","edae49","00798c","66a182","8d6cab","e07a3f"]
func podium(x,z,w,d,lobby):
 for face in 4:
  var out=[Vector3(0,0,1),Vector3(0,0,-1),Vector3(1,0,0),Vector3(-1,0,0)][face]
  var side=Vector3(absf(out.z),0,absf(out.x))
  var span=w if face<2 else d
  var front=Vector3(x,0,z)+out*((d if face<2 else w)*.5)
  var yaw=atan2(out.x,out.z)
  var put=func(t,y,push,sx,sy,sz,color):
   var p=front+side*t+out*push
   detail(p.x,y,p.z,sx,sy,sz,color,"box",yaw)
  put.call(0.0,4.35,.16,span+.3,.34,.5,"e8dcc4")
  put.call(0.0,.2,.1,span+.2,.4,.34,"3a4154")
  var bays=maxi(1,int((span-1.0)/3.7))
  var wide=(span-1.0)/bays
  var signed=rng.randi()%bays
  var spill=front+out*2.6 # window light on the pavement
  kit.pool(spill,span*.46 if face<2 else 3.4,"ffd9a0",3.4 if face<2 else span*.46)
  for k in bays:
   var t=-span*.5+.5+wide*(k+.5)
   put.call(t+wide*.5,2.2,.14,.34,4.2,.34,"cfc3ad")
   if lobby and face<2 and absf(t)<4.4:
    var edge=absf(t)+wide*.5-.3 # glass between the lobby doors and the first shop
    if edge>3.6 and absf(t)>.1:
     var q=front+side*signf(t)*(2.8+edge)*.5+out*.125
     kit.room(Vector3(q.x,2.0,q.z),yaw,edge-2.8,3.3,"dfe8f4")
    continue
   var warm=["ffe0a0","ffd08a","bfe6f2","ffe9c4"][rng.randi()%4]
   put.call(t,1.95,.06,wide-.5,3.1,.1,"1b2338")
   var glow=front+side*t+out*.125
   kit.room(Vector3(glow.x,2.0,glow.z),yaw,wide-.8,2.7,warm)
   if k%2==0: # door
    put.call(t+wide*.22,1.35,.17,1.1,2.4,.08,"243049")
    put.call(t+wide*.22,1.6,.22,.8,1.6,.04,"8fc3e6")
   put.call(t,.5,.16,wide-.6,.5,.1,"3a4154")
   var tint=AWNING[rng.randi()%6]
   for n in 4:put.call(t-wide*.36+n*wide*.24,3.55,.7,wide*.24,.12,1.25,tint if n%2==0 else "f7f0e0")
   put.call(t,3.4,1.32,wide*.96,.26,.06,tint)
   if k==signed:words(front+side*t+out*.36+Vector3.UP*3.98,yaw,SHOPS[rng.randi()%SHOPS.size()],"fff4d0",.0115,70.0)

# Brick arcade around the stadium: piers, dark arches, team banners, a cornice and a ticket gate.
func fan(p):
 if rng.randf()<(.72 if preload("res://patrol.gd").lite() else .3):return
 var shirt=["c94f4f","c94f4f","2f63b8","2f63b8","ffd24a","f4f1ea","3a4154"][rng.randi()%7]
 var up=.22 if rng.randf()<.35 else 0.0 # on their feet
 detail(p.x,p.y+.36+up,p.z,.46,.62+up,.34,shirt)
 detail(p.x,p.y+.86+up*1.6,p.z,.27,.3,.27,["e8b48c","c68a5e","8d5a3b","5a3a28"][rng.randi()%4])
 detail(p.x,p.y+1.03+up*1.6,p.z,.31,.12,.31,shirt if rng.randf()<.5 else "2b1a12")
 if up>0 and rng.randf()<.6:
  for e in [-1,1]:detail(p.x+e*.3,p.y+1.1+up,p.z,.11,.6,.11,shirt)

func arcade(center,out,length,gate):
 var side=Vector3(absf(out.z),0,absf(out.x))
 var yaw=atan2(out.x,out.z)
 solid(center.x,3.6,center.z,length if out.z!=0 else .5,7.2,length if out.x!=0 else .5,"a9644c")
 var put=func(t,y,push,sx,sy,sz,color):
  var p=center+side*t+out*push
  detail(p.x,y,p.z,sx,sy,sz,color,"box",yaw)
 put.call(0.0,7.3,0.0,length+.5,.42,.95,"f0dfb8")
 put.call(0.0,5.35,.28,length,.22,.2,"f0dfb8")
 put.call(0.0,.35,.28,length,.7,.24,"5b4a52")
 var bays=int(length/5.0)
 for k in bays+1:
  var t=-length*.5+k*length/bays
  put.call(t,3.7,.36,.75,7.4,.5,"8b4c3c")
  if k==bays:break
  var mid=t+length/bays*.5
  if gate and absf(mid)<5.2:continue
  put.call(mid,2.35,.27,2.7,3.3,.08,"1d2233")
  put.call(mid,4.15,.27,2.1,.5,.08,"1d2233")
  put.call(mid,.95,.34,2.7,.1,.06,"f0dfb8")
  if k%2==0:
   var tint="c94f4f" if k%4==0 else "2f63b8"
   put.call(mid,4.1,.62,1.5,4.0,.06,tint)
   put.call(mid,5.4,.66,1.5,.28,.05,"ffd24a")
   put.call(mid,2.5,.66,1.5,.28,.05,"ffd24a")
   words(center+side*mid+out*.7+Vector3.UP*4.0,yaw,"W","ffffff",.034,90.0)
  else:
   var lamp=center+side*mid+out*.55
   g(lamp.x,4.75,lamp.z,.4,.4,.4,"ffe6a8","sphere")
 if not gate:return
 put.call(0.0,2.4,.34,9.0,4.8,.2,"23293d")
 put.call(0.0,5.2,.9,10.2,.5,1.9,"c94f4f")
 var sign_at=center+out*1.9+Vector3.UP*5.22
 words(sign_at,yaw,"GATE A   /   TICKETS","fff4d0",.017,110.0)
 for k in 4:
  put.call(-3.3+k*2.2,1.5,.5,1.5,2.9,.1,"8fc3e6")
  put.call(-2.2+k*2.2,.55,1.2,.18,1.1,.9,"ffd24a")

# Rooftops are half the game: slab floor, kerb, machinery, a hatch and lights along the edge.
func deck(x,y,z,w,d,color):
 pave(x,z,w-.5,d-.5,Color(color).lightened(.36).to_html(false),y+.012)
 for e in [-1,1]:
  detail(x+e*(w*.5+.02),y+.2,z,.36,.4,d+.4,INK)
  detail(x,y+.2,z+e*(d*.5+.02),w+.4,.4,.36,INK)
  g(x+e*(w*.5-.2),y+.1,z,.07,.07,d-1.4,"ffd08a")
 if y>90:return # Kestrel Tower gets its own crown
 kit.place("Chiller",Vector3(x+w*.24,y,z-d*.28),0.0,Vector3.ONE*1.15,120)
 kit.place("Vent",Vector3(x-w*.28,y,z-d*.3),.4,Vector3.ONE*1.2,95)
 kit.place("Vent",Vector3(x-w*.12,y,z-d*.34),1.9,Vector3.ONE,95)
 if int(y)%2==0:kit.place("Tank",Vector3(x-w*.26,y,z+d*.26),0.0,Vector3.ONE*.95,170)
 else:
  detail(x-w*.24,y+1.15,z+d*.24,2.4,2.3,2.2,Color(color).lightened(.18).to_html(false))
  detail(x-w*.24,y+2.36,z+d*.24,2.7,.16,2.5,INK)
  detail(x-w*.24+1.22,y+1.0,z+d*.24,.06,1.8,1.0,"b8513a")

func tower(x,z,w,d,h,color,style="glass"):
 if style=="glass":preload("res://block_art.gd").facade(self,x,z,w,d,h)
 solid(x,h*.5,z,w,h,d,color)
 var top=body.get_child(-1) # stand on the roof trim, not inside it
 top.shape.size.y=h+.6
 top.position.y=(h+.6)*.5
 var trim=Color(color).lightened(.3).to_html(false)
 var glass=["7fb4d6","9fc6e2","5e86b8","88a9cf"][rng.randi()%4]
 if style=="glass":
  for y in range(2,int(h)-1,3):
   for e in [-1,1]:
    detail(x+e*(w*.5+.03),y+.9,z,.06,1.7,d-.8,glass)
    detail(x,y+.9,z+e*(d*.5+.03),w-.8,1.7,.06,glass)
  for axis in 2:
   var span=w if axis==0 else d
   var cols=maxi(2,int(span/3))
   for k in range(1,cols):
    for e in [-1,1]:
     if axis==0:detail(x-w*.5+k*w/cols,h*.5,z+e*(d*.5+.07),.14,h-1,.06,trim)
     else:detail(x+e*(w*.5+.07),h*.5,z-d*.5+k*d/cols,.06,h-1,.14,trim)
 else:
  for y in range(3,int(h)-1,3):
   for k in int(w/2.4):
    for e in [-1,1]:
     var c=glass if rng.randf()<.75 else "ffd27a"
     detail(x-w*.5+1.2+k*2.4,y+.4,z+e*(d*.5+.03),1.1,1.5,.06,c)
   for k in int(d/2.4):
    for e in [-1,1]:
     var c=glass if rng.randf()<.75 else "ffd27a"
     detail(x+e*(w*.5+.03),y+.4,z-d*.5+1.2+k*2.4,.06,1.5,1.1,c)
   detail(x,y-.6,z,w+.12,.14,d+.12,trim)
 if style=="glass":podium(x,z,w,d,h<90)
 detail(x,h+.3,z,w+.4,.6,d+.4,trim)
 deck(x,h+.6,z,w,d,color)
 if h>40 and h<96:
  detail(x,h+4,z,.3,8,.3,INK)
  g(x,h+8.1,z,.45,.45,.45,"ff4040","sphere")

 if style=="brick":
  for side in [-1,1]:
   var span=d if d>w else w
   for k in range(1,int(span/4)):
    var t=4*k-span*.5
    if d>w:detail(x+side*(w*.5+.18),h*.49,z+t,.42,h*.98,.34,"d69763")
    else:detail(x+t,h*.49,z+side*(d*.5+.18),.34,h*.98,.42,"d69763")
   var face=x+side*(w*.5+.21)
   if d>w:
    detail(face,2.21,z,.6,4.42,5.5,"fbd99d")
    for j in [-1,1]:detail(face+side*.35,1.83,z+j*.92,.22,3.66,1.76,"354d66")
    detail(face+side*.96,4.55,z,2.83,.25,6.66,"805039")
  for e in [-1,1]:
   detail(x+e*(w*.5-.5),h*.5,z,1.,h,d+.45,"b47453")
   detail(x,h*.5,z+e*(d*.5-.6),w+.32,h,1.15,"aa5a48")
  detail(x,h-.6,z,w+.56,.39,d+.56,"ffdeaa")
  kit.place("Chiller",Vector3(x-w*.26,h+.6,z+d*.29))
 elif h<90:
  # A terraced brass crown, a split fin, or a rooftop radio studio.
  var motif=posmod(roundi(x/7.5)+roundi(z),3)
  var accent=["f1ba63","64ceca","eb8058"][motif]
  var stone=["2b3652","3f6080","723e51"][motif]
  for e in [-1,1]:
   for k in [-1,1]:
    detail(x+e*(w*.5-.4),h*.5,z+k*(d*.5-.28),.95,h+.76,1.,stone)
    detail(x+e*(w*.5-.4),h*.5,z+k*(d*.5+.27),.23,h+.76,.13,accent)
   detail(x,2.19,z+e*(d*.5+.1),5.28,4.38,.33,INK)
   for j in [-1,1]:
    detail(x+j*.96,1.88,z+e*(d*.5+.33),1.82,3.69,.12,"3a4668")
    kit.room(Vector3(x+j*.96,1.95,z+e*(d*.5+.4)),0.0 if e>0 else PI,1.6,3.4,"f0dcb8")
    detail(x+j*.24,1.7,z+e*(d*.5+.46),.06,.9,.08,"f1ba63")
   detail(x,4.42,z+e*(d*.5+.85),7.43,.39,2.6,stone)
   detail(x,4.45,z+e*(d*.5+2.16),7.3,.1,.08,"+ffde76")
  if motif==0:
   for j in 3:
    solid(x,h+1.56+j*2,z,9-j*2,2.,15-j*3,stone)
    detail(x,h+2.45+j*2,z,9.31-j*2,.19,15.31-j*3,accent)
  elif motif==1:
   for j in [-1,1]:
    solid(x+j*3.4,h+3.25,z,1.58,5.5,13,stone)
    detail(x+j*3.4,h+6.03,z,1.69,.19,13.2,"+83effd")
  else:
   kit.place("Tank",Vector3(x-2,h+.6,z-6),0.,Vector3.ONE*1.15,132)
   kit.place("Chiller",Vector3(x+2,h+.6,z+5),0,Vector3.ONE*2)
  for y in range(12,int(h),18):detail(x,y,z,w+.63,.35,d+.63,stone)

func ground():
 solid(-5,-.53,0,250,1,260,"6f7889")
 detail(0,-.95,0,1000,.2,1000,"5d6a80")
 solid(215,-1.15,0,190,1,420,"2f6fb0")
 road(0,40,240,10)
 road(0,-42,240,10)
 road(40,-1,10,248)
 road(-40,-1,10,248)
 road(0,37.5,17,5)
 for e in [-1,1]:
  for z in [-42,40]:pave(0,z+e*4.83,239,.085,"ffc25d",-.002)
 for e in [-1,1]:
  pave(0,40+e*6.5,240,3,"9da5b6")
  pave(0,-42+e*6.5,240,3,"9da5b6")
  pave(40+e*6.5,-1,3,248,"9da5b6")
  pave(-40+e*6.5,-1,3,248,"9da5b6")
 for k in range(-6,7):
  var t=k*20
  for e in [-1,1]:
   streetlamp(t,40+e*6,0,-e)
   streetlamp(t,-42+e*6,0,-e)
   streetlamp(40+e*6,t,-e,0)
   streetlamp(-40+e*6,t,-e,0)
   if absf(t)>45 and k%2==0:
    tree(t+10,40+e*7.2,.9)
    tree(40+e*7.2,t+10,.9)
 junctions()
 elevated()
 for p in [[16,46.7,PI],[-62,-35.3,PI],[60,-48.7,0.0],[46.7,-16,-PI/2],[-46.7,22,PI/2],[60,46.7,PI]]:shelter(p[0],p[1],p[2])
 for p in [[-34,-20,PI/2],[34,16,PI/2],[-20,46.6,0.0],[26,-48.6,0.0],[-46.4,-24,PI/2],[-70,46.6,0.0]]:kit.place("Bikes",Vector3(p[0],0,p[1]),p[2],Vector3.ONE,55)
 # Kerbside parking runs with the traffic, inside the outer edge of the ring roads.
 for p in [[14,44,PI/2],[24,44,PI/2],[-24,44,PI/2],[44,10,0.0],[44,-22,0.0],[-44,10,0.0],[-44,-60,0.0],[20,-46,PI/2],[-60,-46,PI/2],[44,-70,0.0],[-44,70,0.0],[36,80,0.0]]:
  kerbside.append(car(p[0],p[1],p[2]))

# The highest place in Westbrook: a lit crown on one side, a helipad terrace with the whole city under it on the other.
func kestrel(x,y,z):
 var cx=x-5.4
 for k in 3:
  var w=9.6-k*2.6
  var h=[5.2,4.2,3.4][k]
  var y0=y+[0.0,5.2,9.4][k]
  solid(cx,y0+h*.5,z,w,h,w+6-k*2,"42598c")
  detail(cx,y0+h-.12,z,w+.4,.3,w+6.4-k*2,"d9a545")
  for e in [-1,1]:
   for i in 5-k:
    g(cx+e*(w*.5+.03),y0+h*.5,z+(i-(4-k)*.5)*2.5,.06,h-1.5,.85,"ffcf86")
    if i<4-k:g(cx+(i-(3-k)*.5)*2.2,y0+h*.5,z+e*((w+6-k*2)*.5+.03),.85,h-1.5,.06,"ffcf86")
 detail(cx,y+17,z,.5,9,.5,INK)
 g(cx,y+21.8,z,.7,.7,.7,"ff4040","sphere")
 for i in 4:detail(cx,y+13.6+i*1.7,z,1.7-i*.35,.12,.12,INK)
 # Helipad
 var p=Vector3(x+5.6,y+.03,z-3.4)
 flatkit.detail(p.x,p.y,p.z,8.4,.01,8.4,"f4f1ea","cyl")
 flatkit.detail(p.x,p.y+.006,p.z,7.7,.01,7.7,"35466e","cyl")
 for e in [-1,1]:flatkit.detail(p.x+e*1.1,p.y+.012,p.z,.5,.01,3.4,"ffd23c")
 flatkit.detail(p.x,p.y+.012,p.z,1.8,.01,.5,"ffd23c")
 for k in 12:g(p.x+cos(k*TAU/12)*4.35,p.y+.06,p.z+sin(k*TAU/12)*4.35,.18,.14,.18,"7fe9ff")
 kit.place("Chiller",Vector3(x+1.6,y,z+8.9),PI/2,Vector3.ONE*1.2,140)
 kit.place("Vent",Vector3(x+4.2,y,z+9.4),.3,Vector3.ONE*1.2,140)
 kit.place("Vent",Vector3(x+5.6,y,z+9.2),1.4,Vector3.ONE,140)
 for s in [Vector3(x+10.2,y,z+9.8),Vector3(x+10.2,y,z-10.2)]: # floodlights that find you at night
  detail(s.x,s.y+1.5,s.z,.14,3.0,.14,INK)
  g(s.x-.1,s.y+3.0,s.z,.6,.42,.5,"fff1c8")
 detail(cx+4.9,y+2.6,z,.16,1.35,5.6,INK)
 g(cx+4.95,y+1.98,z,.1,.06,5.4,"d9a545")
 words(Vector3(cx+5.0,y+2.62,z),PI/2,"KESTREL","ffd98a",.022,120)

func central():
 road(-40,-82,160,10)
 road(0,-83.5,10,73)
 road(-80,-83.5,10,73)
 for bx in [[-115,-85],[-75,-45],[-35,-5],[5,35]]:
  for bz in [[-115,-87],[-77,-47]]:
   var cx=(bx[0]+bx[1])*.5
   var cz=(bz[0]+bz[1])*.5
   if bx[0]==-35 and bz[0]==-77:
    plaza(cx,cz)
    continue
   pave(cx,cz,31,29,"8e96a6",-.022)
   if bx[0]==5 and bz[0]==-115:
    tower(cx,cz,22,22,96,"35466e")
    kestrel(cx,96.6,cz)
    g(cx,96.4,cz+11.3,18,.5,.05,"7fe9ff")
    words(Vector3(cx,30,cz+11.25),0,"KESTREL TOWER","e8f4ff",.04,260)
    continue
   for e in [-1,1]:
    var h=rng.randf_range(26,72)
    var color=["42628e","35466e","5a6f94","2f4a66","6c7a96"][rng.randi()%5]
    tower(cx+e*7.5,cz,12,22,h,color)
    if bx[0]==5 and bz[0]==-77 and e<0:
     detail(cx-7.5,20,cz+11.15,10.4,6.4,.2,INK)
     g(cx-7.5,20,cz+11.27,10,6,.02,"0e2a4a")
     words(Vector3(cx-7.5,20.6,cz+11.3),0,"CITYWATCH NEWS","7fe9ff",.022,200)
     words(Vector3(cx-7.5,18.8,cz+11.3),0,"DRONE ATTACKS UP 40%  •  WHO IS THE NEW HERO?","ffffff",.009,200)
   for e in [-1,1]:
    tree(cx+e*12,bz[1]+1.2,.8)
    streetlamp(cx+e*5,bz[1]+.8,0,1)
 for e in [-1,1]:
  detail(-80+e*6.2,3,-47.2,.39,6,.39,"1e2d47")
 detail(-80,6,-47.2,13.14,1.48,.46,"1e2d47")
 detail(-80,5.29,-46.95,13.14,.12,.08,"+ffc864")
 words(Vector3(-80,6,-46.9),0,"CENTRAL DISTRICT","f4f1ea",.024,93)

func plaza(cx,cz):
 pave(cx,cz,30,28,"a89f8a",-.017)
 for k in range(-6,7):flatkit.detail(cx+k*2.3,-.008,cz,.06,.01,28,"8f8672")
 # City hall: columns, steps, pediment, dome.
 var hz=cz-8
 solid(cx,7,hz,26,14,10,"d6cdb6")
 for k in 8:detail(cx-10.5+k*3,5,hz+5.6,.9,10,.9,"f4f1ea","cyl")
 for k in 3:solid(cx,.8-k*.3,hz+6.6+k*.6,22-k*.8,.4,1.2,"d8d0bd")
 for k in 3:detail(cx,10.6+k*.5,hz+5.6,24-k*7,.5,1.4,"f4f1ea")
 detail(cx,10.2,hz+5.6,24,.4,1.6,"d8d0bd")
 for i in [-1,0,1]:
  var x=cx+i*3
  detail(x,3.74,hz+5.06,2.4,6.6,.1,"364563")
  for e in [-1,1]:
   detail(x+e*.53,2.6,hz+5.14,.91,3.1,.08,"946242")
   detail(x+e*.18,2.6,hz+5.24,.064,.94,.07,"ffc661")
  for k in 3:detail(x,4.75+k*.77,hz+5.16,2.19,.68,.09,"ffc473")
 # Sides and back: tall windows between pilasters, a plinth and a cornice all the way round.
 for y in [[.6,1.2],[13.6,.7],[11.4,.3]]:detail(cx,y[0],hz,26.5,y[1],10.5,"c3b899" if y[0]<1 else "f4f1ea")
 for e in [-1,1]:
  for k in 3:
   var z=hz-3.2+k*3.2
   detail(cx+e*13.03,4.2,z,.1,4.6,1.5,"486288")
   detail(cx+e*13.03,9.2,z,.1,2.4,1.5,"ffc473" if k==1 else "486288")
   detail(cx+e*13.12,6.75,z,.16,.3,2.0,"f4f1ea")
  for k in 4:detail(cx+e*13.1,6,hz-4.8+k*3.2,.36,10.6,.5,"e6dec8")
 for k in 8:
  var x=cx-10.5+k*3
  detail(x,4.2,hz-5.03,1.5,4.6,.1,"486288")
  detail(x,9.2,hz-5.03,1.5,2.4,.1,"ffc473" if k%3==0 else "486288")
  detail(x+1.5,6,hz-5.1,.5,10.6,.36,"e6dec8")
 detail(cx,15,hz,9,2,9,"d8d0bd","cyl")
 detail(cx,17.4,hz,8.4,6,8.4,"8fb3a0","sphere")
 detail(cx,21,hz,1,1.6,1,"f4f1ea","cyl")
 detail(cx,23,hz,.08,3,.08,INK)
 detail(cx+.5,23.9,hz,1,.6,.04,"3a7bd5")
 words(Vector3(cx,12.1,hz+6.35),0,"CITY HALL","3a3226",.03)
 for k in 8:
  for e in [-1,1]:detail(cx+e*(4.5+k*1.2),3+(k%3)*3.4,hz+5.04,.8,1.6,.04,"7fb4d6")
 for e in [-1,1]:
  for j in 4:
   var x=cx+e*(1.5+3*j)
   for y in [1.45,9.59]:detail(x,y,hz+5.6,1.31,.57,1.31,"d7a966","cyl")
  detail(cx+e*9,6.24,hz+5.95,1.58,6.8,.14,"155471")
  for k in 3:detail(cx+e*9,3.2+k*.25,hz+6.04,1.58,.1,.05,"ffcb68")
 for j in 16:
  var angle=j*PI/8
  detail(cx+cos(angle)*4.28,15,hz+sin(angle)*4.28,.47,2.32,.47,"9e6c4e","cyl")
 detail(cx,16,hz,9.61,.41,9.61,"ffd68e","cyl")
 detail(cx,11.99,hz+6.21,9.4,1.53,.22,"fff1ca")
 # Fountain, benches, flags, trees.
 var fz=cz+6
 detail(cx,.35,fz,8,.7,8,"c9c3b5","cyl")
 g(cx,.733,fz,7.2,.084,7.2,"6fc7ff","cyl")
 for i in 12:
  var angle=i*TAU/12.
  var radius=Vector3(cos(angle),0,sin(angle))
  for j in range(1,5):
   var drop=Vector3(cx,2.62-.106*j*j,fz)+radius*(1.26+.41*j)
   g(drop.x,drop.y,drop.z,.093,.31,.093,"92e6ff","sphere")
 detail(cx,1.3,fz,.8,2.2,.8,"c9c3b5","cyl")
 detail(cx,2.5,fz,2.6,.3,2.6,"c9c3b5","cyl")
 g(cx,3.1,fz,.5,1.2,.5,"bfe9ff","cyl")
 for k in 6:
  var a=k*TAU/6
  bench(cx+cos(a)*6.5,fz+sin(a)*6.5,-a+PI/2)
 for e in [-1,1]:
  tree(cx+e*12,fz,1.0)
  tree(cx+e*12,fz-7,1.0)
  detail(cx+e*6,4,hz+9,.1,8,.1,"c9ced6")
  detail(cx+e*6+.6,7.4,hz+9,1.2,.8,.04,["3a7bd5","c94f4f"][int(e>0)])

const STRIP_NAMES=["LUCKY 7 LOUNGE","THE VELVET ROOM","STARLIGHT THEATER","GALAXY ARCADE","NEON NOODLE BAR","CLUB VOLTAGE","DICE & SLICE","MOONLIGHT KARAOKE","THE GOLDEN MIC","HOTEL PARADISO","RETRO RINK","COMET CLUB"]
func strip():
 road(80,-83.5,14,73)
 for e in [-1,1]:pave(80+e*8,-83.5,2.4,73,"5a5470")
 for e in [-1,1]:solid(80+e*8.6,6,-48,1.6,12,1.6,"2a2f45")
 detail(80,12.6,-48,18.8,1.6,1.4,"2a2f45")
 g(80,12.6,-47.28,17.6,1.1,.05,"ff3fa4")
 words(Vector3(80,12.6,-47.22),0,"THE   STRIP","fff1c4",.05,260)
 for k in 20:g(71.6+k*.88,11.6,-47.28,.24,.24,.1,"ffd23f","sphere")
 var n=0
 for side in [-1,1]:
  var face=71.0 if side<0 else 89.0
  var normal=-side
  var yaw=PI/2 if normal>0 else -PI/2
  for k in 6:
   var cz=-54-k*12
   var h=rng.randf_range(9,22)
   var cx=61.0 if side<0 else 99.0
   var neon=NEON[(n*7+3)%NEON.size()]
   solid(cx,h*.5,cz,20,h,11,["2a2240","3a2050","1f2a4a","40243a","2a3040"][n%5])
   for e in [-1,1]:
    detail(face+normal*.18,h*.48,cz+e*5.14,.29,h*.96,.48,"402d5e")
    detail(face+normal*.36,h*.48,cz+e*5.14,.09,h*.96,.092,"+"+neon)
   for y in range(5,int(h)-2,3):
    for j in 4:detail(face+normal*.03,y,cz-3.6+j*2.4,.06,1.4,1.5,"ffc473" if rng.randf()<.45 else "486288")
   detail(face+normal*.25,h-2.4,cz,.2,2.6,9.6,"15171d")
   for y in [h-1.05,h-3.75]:g(face+normal*.37,y,cz,.06,.12,9.6,neon)
   for e in [-1,1]:g(face+normal*.37,h-2.4,cz+e*4.8,.06,2.7,.12,neon)
   var title=words(Vector3(face+normal*.4,h-2.4,cz),yaw,STRIP_NAMES[n%STRIP_NAMES.size()],neon,.026,120)
   lettering(title,8.95,.026)
   detail(face+normal*1.3,3.3,cz,2.6,.32,9.4,"15171d")
   for j in 16:g(face+normal*2.55,3.18,cz-4.5+j*.6,.16,.16,.16,"fff1c4" if j%2 else neon)
   # Ticket booth, double doors and two themed display cases under each marquee.
   detail(face+normal*.04,1.45,cz,.12,2.9,9.68,"161632")
   for e in [-1,1]:
    kit.place(["Diner","Vinyl","Arcade"][n%3],Vector3(face+normal*.11,0,cz+e*2.91),yaw,Vector3(.96,1.16,1),48)
    detail(face+normal*.22,1.35,cz+e*.52,.13,2.7,.95,"486288")
    detail(face+normal*.37,1.26,cz+e*.13,.15,.69,.046,"+ffcc83")
    for off in [1.16,4.75]:
     detail(face+normal*.5,1.53,cz+e*off,.14,3.06,.12,"+"+neon)
   detail(face+normal*2.56,3.5,cz,.16,.09,9.45,"+"+neon)
   for j in 6:
    var t=cz-4.38+j*1.75
    detail(face+normal*.86,.001,t,1.09,.02,1.09,"39274b","box",PI/4)
    detail(face+normal*.86,.023,t,.54,.016,.54,"+"+neon,"box",PI/4)
   deck(cx,h,cz,20,11,["5a4a86","6a4a8c","4a5a8c","7a4a72","4f5a86"][n%5])
   for e in [-1,1]:g(cx,h+.43,cz+e*5.5,20,.09,.09,neon)
   kit.place("Vent",Vector3(cx+2,h,cz))
   if k%2==0:kit.lamp(Vector3(face+normal*2.4,2.85,cz),neon)
   kit.pool(Vector3(face+normal*3.6,0,cz),5.2,neon,6.4) # neon spills over the pavement and into the road
   if n%3==0:
    for j in 3:
     detail(face+normal*1.27,4.06+j*.29,cz,2.46-j*.52,.25,8.16-j*1.02,"+"+neon)
    for j in range(-3,4):detail(face+normal*2.52,3.78,cz+j*.93,.06,.22,.42,"+ffe2a1")
   if n%3==2:
    detail(face+normal*1.4,h*.5+2,cz-4.2,1.6,h-2,.3,"15171d")
    g(face+normal*1.4,h*.5+2,cz-4.03,1.4,h-2.4,.02,neon)
    var word=STRIP_NAMES[n%STRIP_NAMES.size()].split(" ")[0]
    var tall=""
    for ch in word.length():tall+=word[ch]+("\n" if ch<word.length()-1 else "")
    var l=words(Vector3(face+normal*1.4,h*.5+2,cz-4.0),0.0,tall,"15171d",.03,200)
    l.outline_size=0
    l.pixel_size=minf(.022,(h-3.2)/(word.length()*92.))
   if n%2==0:
    for e in [-1,1]:detail(cx+e*3,h+2.5,cz,.25,5,.25,INK)
    detail(cx,h+4.2,cz,9,3.2,.3,"f4f1ea")
    words(Vector3(cx,h+4.2,cz+.17),0,["NOVA COLA  •  TASTE THE SPARK","VOLT RUNNERS  •  NEW SEASON","WIN BIG AT LUCKY 7"][n%3],"c94f4f",.018,220)
   n+=1
  for k in 7:
   var z=-50-k*11
   detail(80+side*7,2.8,z,.16,5.6,.16,INK)
   g(80+side*7,5.7,z,.5,.5,.5,NEON[(k+int(side>0))%NEON.size()],"sphere")
 for e in [-1,1]:
  for i in range(12):
   var z=-51-i*5.91
   detail(80+e*6.88,.009,z,.158,.024,5.51,"+"+NEON[(i+2)%6])
   if i%3==0:kit.place("Bin",Vector3(80+e*6.28,0,z),0,Vector3.ONE,48)
 for p in [[76,-60,0.0],[84,-75,PI],[76,-96,0.0],[84,-108,PI]]:kerbside.append(car(p[0],p[1],p[2]))

var yours # the mural of you, see life.gd
func harbor():
 mural("daybreak",Vector3(49.86,7.5,-22),-PI/2)
 yours=mural("you0",Vector3(49.86,7.5,22),-PI/2)
 mural("block",Vector3(62,7.3,31.16),0,19.0,9.5)
 pave(82.5,0,75,74,"a2a9b6",-.022)
 road(82,0,8,74)
 for k in 3:
  var z=-22+k*22
  var color=["8b5e3c","6c7486","4a6a8a"][k]
  solid(62,6,z,24,12,18,color)
  for j in 16:detail(74.04,6,z-8.4+j*1.12,.08,12,.12,Color(color).darkened(.25).to_html(false))
  for j in 20:
   for e in [-1,1]:detail(50+j*1.2,6,z+e*9.04,.12,12,.08,Color(color).darkened(.25).to_html(false))
  for e in [-1,1]:
   detail(74.08,2.6,z+e*4.2,.06,5.2,4.4,"c9ced6")
   for y in 10:detail(74.12,.4+y*.5,z+e*4.2,.04,.04,4.4,"8d939e")
  detail(62,12.3,z,24.4,.6,18.4,Color(color).lightened(.2).to_html(false))
  # Side walls: a painted band, hazard foot, big stencil number, caged lamps, drainpipes and pallets.
  for e in [-1,1]:
   var face=z+e*9.0
   if absf(face)>31:continue
   detail(62,3.4,face+e*.1,24,1.5,.06,"e8dcc4")
   detail(62,2.5,face+e*.11,24,.18,.06,"ff7a35")
   for j in 24:detail(50.5+j,.3,face+e*.11,.5,.6,.06,"ffd23f" if j%2 else INK)
   words(Vector3(55.5,7.4,face+e*.16),0 if e>0 else PI,"%02d"%(k+1),"f4f1ea",.06,70.0)
   for j in 3:
    var lx=53.5+j*8.5
    detail(lx,5.4,face+e*.35,.5,.16,.6,INK)
    detail(lx,5.24,face+e*.42,.34,.2,.34,"+ffe2a0")
    kit.pool(Vector3(lx,0,face+e*1.1),2.6)
    detail(lx+4,6,face+e*.16,.22,12,.2,"3a4154")
   for j in 4:
    var px=56.2+j*4.7
    detail(px,.12,face+e*.75,1.2,.24,1.0,"a9753f")
    detail(px,.62,face+e*.75,1.0,.76,.8,["c9843f","4a7ab0","b04a4a","e0c060"][(j+k)%4])
    detail(px,.62,face+e*.75+e*.41,.6,.3,.02,"f4f1ea")
  detail(74.145,10.2,z,.12,1.72,15.25,"193250")
  words(Vector3(74.26,10.2,z),PI/2,"IRON HARBOR CO.  •  WAREHOUSE %d"%(k+1),"f4f1ea",.022)
  # Clerestory ridges, roof exhausts, high windows and loading lane chevrons.
  for j in 3:
   var x=55+j*6
   solid(x,13.1,z,2.84,1.1,12.55,"354360")
   detail(x,13.7,z,3.09,.15,12.88,"aab3bf")
   for e in [-1,1]:
    for m in 6:detail(x+e*1.428,13.08,z-5+m*2,.06,.73,1.88,"9fc6e2")
   kit.place("Vent",Vector3(x,12.6,z-7.6))
  for j in range(-5,6):
   detail(74.13,7.83,z+j*1.51,.17,2.1,1.38,"486288" if j%4 else "ffc473")
   detail(74.24,7.83,z+j*1.51,.065,.1,1.46,INK)
   detail(75.31,-.002,z+j*1.47,2.18,.024,.22,"fbb641","box",.56)
  for e in [-1,1]:
   detail(74.73,5.32,z+e*4.2,1.65,.32,5.2,INK)
   detail(74.91,5.14,z+e*4.2,.27,.12,3.4,"+ffe593")
   kit.place("Barrier",Vector3(75.1,0,z+e*7.72),PI/2,Vector3.ONE*.81,51)
 # Each pair of lines delineates a reach-stacker lane; stop short of the quayside.
 for i in range(-5,6):
  for j in [87,109]:
   detail(j,.003,i*6,.17,.022,4.67,"f6bd55")
   detail(j+.34,.003,i*6,.064,.022,4.67,"f6bd55")
 for row in [-31,-23.15,-15.68,-8.27,6.1,13.71,21.32,28.75]:
  for x in [91,98,105]:
   detail(x,.004,row,6.74,.02,.092,"fff0cb")
   for e in [-1,1]:detail(x+e*3.33,.004,row,.087,.022,1.46,"fff0cb")
 # Container yard.
 for cz in [-27,-19.5,-12,10,17.5,25]:
  for cx in [91,98,105]:
   var levels=1+rng.randi()%3
   for l in levels:
    var color=["c94f4f","3a7bd5","f2b33d","3f8f6f","e8742f","8357be"][rng.randi()%6]
    solid(cx,1.3+l*2.6,cz,6,2.6,2.44,color)
    for j in 9:
     for e in [-1,1]:detail(cx-2.6+j*.65,1.3+l*2.6,cz+e*1.24,.06,2.4,.04,Color(color).darkened(.2).to_html(false))
    for e in [-1,1]:
     for j in [-1,1]:
      detail(cx+e*3.03,1.3+l*2.6,cz+j*.573,.08,2.37,1.04,Color(color).darkened(.18))
      detail(cx+e*3.11,1.3+l*2.6,cz+j*.29,.072,2.26,.074,"d4d4cd")
     detail(cx,2.49+l*2.6,cz+1.23*e,6.14,.14,.097,"3b4059")
 # Quay edge, bollards, cranes.
 for cz in [-18,20]:
  for lx in [89.4,100.2]:kit.place("Barrier",Vector3(lx,0,cz+3.78),0.,Vector3.ONE,59)
 detail(120,-.2,0,1,.7,74,"6c7486")
 for k in 12:detail(118.8,.35,-33+k*6,.5,.7,.5,INK,"cyl")
 for cz in [-12.0,14.0]:
  for lx in [113,119]:
   for e in [-1,1]:solid(lx,14,cz+e*5,1,28,1,"f2b33d")
  for e in [-1,1]:
   for j in range(7):
    strut(Vector3(116+3*e*pow(-1,j),j*4,cz+5*e),Vector3(116-3*e*pow(-1,j),j*4+4,cz+5*e),.39,"dc752c")
    detail(116,j*4,cz+5*e,6,.34,.46,"fba238")
   for j in 12:
    strut(Vector3(96+j*4,30.6+(j%2)*2.3,cz+e*.7),Vector3(100+j*4,32.9-(j%2)*2.3,cz+e*.7),.23,"de7525")
   detail(120,32.94,cz+e*.7,48,.27,.28,"ffd46e")
  solid(116,28.6,cz,8,1.4,11,"f2b33d")
  solid(124,30.2,cz,42,1.2,1.8,"f2b33d")
  solid(100,30.2,cz,10,1.2,1.8,"f2b33d")
  detail(97,28.5,cz,4,3,3,"6c7486")
  detail(119,26,cz,3,2.6,3,"c94f4f")
  g(120.55,26.3,cz,.04,1.2,2.4,"9fd8ff")
  detail(138,22,cz,.06,16,.06,INK)
  detail(138,13.8,cz,3,.5,2.4,"f2b33d")
 # Docked cargo ship.
 solid(152,2,0,64,8,14,"2f2a36")
 # Fenders, paired anchor fairleads, a red gunwale and high bridge windows.
 for e in [-1,1]:
  detail(152,.45,7.04*e,64,.38,.31,"ce4b35")
  for j in 9:
   detail(122+j*7.4,2.79,e*7.06,.72,2.84,.41,INK)
   detail(122+j*7.4,3.84,e*7.29,.82,.28,.11,"ffbf62")
  detail(119.94,3.3,e*4.48,.13,1.17,2.13,"18263e")
  detail(119.85,3.3,e*4.48,.17,.51,1.24,"c86c42")
  detail(119.97,6.66,e*5.16,.12,1.13,.19,"fbdb98")
  for j in 6:detail(119.92,5.45,e*(.55+j*1.15),.19,.26,.74,"dba866")
 detail(119.74,6.02,0,.49,.61,14.4,"cf4933")
 detail(119.69,7.25,0,.11,.11,13.64,"fff6da")
 detail(152,-.25,0,64.2,.8,14.2,"c94f4f")
 detail(152,6.1,0,64,.2,14,"6c7486")
 for side in [-1,1]:
  for j in 30:detail(121+j*2.13,6.7,side*6.72,.073,1.18,.073,"e1bd83")
  detail(152,7.26,side*6.72,63.6,.082,.082,"fff6da")
  detail(152,5.59,side*7.04,63.8,.4,.12,"e4ae56")
  for j in 5:detail(175-1.5+j,12,side*6.02,.74,1.69,.1,"486288")
 solid(176,10,0,8,8,12,"f4f1ea")
 g(171.95,12,0,.04,1,10,"9fd8ff")
 detail(176,14.2,0,9.6,.48,13.17,"333e5a")
 for j in range(-3,4):detail(171.89,12,j*1.41,.138,1.08,.13,INK)
 detail(173.3,16.2,0,.23,4.02,.23,"ffd29c")
 detail(173.3,17.77,0,.24,.17,4.26,"ffd29c")
 detail(178,15.5,0,2,3,2,"c94f4f","cyl")
 for cx in [130,137,144,151,158]:
  for l in 2:solid(cx,7.5+l*2.6,(l*3-1.5),6,2.6,2.44,["3a7bd5","f2b33d","c94f4f","3f8f6f"][(cx+l)%4])
 words(Vector3(140,3.5,7.06),0,"ORION STAR  •  WESTBROOK","f4f1ea",.03)
 # Pier and the yard fence.
 solid(130,-.15,-30,20,.4,4,"8a6a45")
 for k in 20:detail(121+k,.06,-30,.04,.02,4,"6b4a32")
 for k in 30:
  var z=-34+k*2.4
  if absf(z)<7.4:continue
  detail(46.6,1.1,z,.08,2.2,.08,"8d939e")
 for s in [-1,1]:
  detail(46.6,2.2,s*20.7,.05,.05,26.6,"8d939e")
  detail(46.6,1.1,s*20.7,.02,2,26.6,"b9c0cc")
  pasteup(Vector3(46.545,1.2,s*20.7-12.5),Vector3(46.545,1.2,s*20.7+12.5),Vector3.LEFT,16)
 precinct(Vector3(50,0,0))
 words(Vector3(46.5,2.5,-29),-PI/2,"PIER 7  •  AUTHORIZED PERSONNEL ONLY","f2b33d",.012)
 for p in [[88,-35,0.0],[76,12,0.0]]:
  for k in 4:detail(p[0],.12+k*.2,p[1]+k*.02,1.2,.14,1.2,"a07a50")

# The 4th Precinct: a stone front with steps, blue lamps and a big gold star, facing the avenue.
func precinct(p):
 var x=p.x
 for k in 3:solid(x-1.5-k*.45,.36-k*.13,0,.9,.14+.0*k,7.4+k*.9,"b9bec9")
 solid(x-.55,.2,0,1.1,.42,7.4,"c9cdd6")
 detail(x-.28,5.0,0,.56,10.0,12.6,"8f9bb4")
 detail(x-.6,.55,0,.3,1.1,12.8,"5f6b88")
 for y in [4.55,7.4,10.05]:detail(x-.66,y,0,.5,.34,12.9,"dfe3ea")
 detail(x-.7,10.7,0,.4,1.0,5.6,"c9cdd6")
 detail(x-.7,11.3,0,.5,.24,6.0,"dfe3ea")
 for z in [-2.9,-1.55,1.55,2.9]:
  detail(x-1.35,2.65,z,.44,4.0,.44,"e6e9ef","cyl")
  detail(x-1.35,.7,z,.62,.24,.62,"c9cdd6")
  detail(x-1.35,4.62,z,.62,.2,.62,"c9cdd6")
 solid(x-1.0,4.95,0,1.5,.55,7.0,"dfe3ea")
 detail(x-1.77,4.95,0,.06,.4,6.6,"26365a")
 words(Vector3(x-1.82,4.95,0),-PI/2,"4TH PRECINCT","ffe9b0",.0085)
 detail(x-.6,1.75,0,.1,2.7,2.5,"26365a")
 for s in [-1,1]:
  detail(x-.68,1.7,s*.56,.06,2.3,.9,"9fc6e2")
  detail(x-.74,1.6,s*.14,.06,.7,.05,"f2b33d")
  # Blue lamps on brackets.
  detail(x-1.62,3.45,s*3.5,.1,.1,.5,"26365a")
  g(x-1.62,3.1,s*3.5,.46,.56,.46,"4f8dff","sphere")
  detail(x-1.62,3.45,s*3.5,.3,.12,.3,"26365a","cyl")
  for z in [4.4,5.55]:
   for y in [2.6,5.95,8.7]:
    detail(x-.6,y,s*z,.12,1.7,.86,"dfe3ea")
    detail(x-.67,y,s*z,.08,1.5,.7,"5e86b8" if y>3 else "ffc473")
  for z in [.75,2.3]:
   for y in [5.95+.35,8.7]:
    detail(x-.6,y,s*z,.12,1.6,.96,"dfe3ea")
    detail(x-.67,y,s*z,.08,1.4,.8,"ffc473" if (y>8)==(s>0) else "5e86b8")
 # Gold shield above the door line.
 g(x-.95,10.8,0,.12,1.1,1.5,"f2b33d")
 g(x-.95,10.2,0,.12,.4,1.0,"f2b33d")
 words(Vector3(x-1.03,10.72,0),-PI/2,"4","26365a",.018)

func house(cx,cz,fx,fz):
 var along_x=fz!=0
 var w=7.0
 var d=8.0
 var color=PASTEL[rng.randi()%PASTEL.size()]
 var roof=["8a3a34","4a5266","6b4a32","3a5a6a"][rng.randi()%4]
 solid(cx,2.25,cz,w if along_x else d,4.5,d if along_x else w,color)
 # Long pitched roof with fascia boards, gable siding, ridge and dormer vents.
 var frame=Basis(Vector3.UP,atan2(fx,fz))
 var base=Vector3(cx,4.5,cz)
 for e in [-1,1]:
  var slope=frame*Basis(Vector3.BACK,-.484*e)
  var at=base+frame.x*e*2.06+Vector3.UP*.947
  pieces.append([Transform3D(slope*Basis.from_scale(Vector3(4.83,.25,8.79)),at),Color(roof).srgb_to_linear(),"box",0.])
  for j in [-1,1]:
   pieces.append([Transform3D(slope*Basis.from_scale(Vector3(4.83,.28,.143)),at+frame.z*4.38*j),Color("ffedd5").srgb_to_linear(),"box",0.])
  for j in 9:
   var p=base+frame.z*e*3.95+Vector3.UP*(.1+j*.2)
   detail(p.x,p.y,p.z,7.-j*.73,.206,.107,color,"box",atan2(fx,fz))
  var window=base+frame.z*e*4.04+Vector3.UP*.69
  detail(window.x,window.y,window.z,.8,.8,.16,roof,"box",atan2(fx,fz))
  for j in range(-1,2):detail(window.x+e*fx*.09,window.y+j*.19,window.z+e*fz*.09,.65,.09,.13,"fff1d9","box",atan2(fx,fz))
 detail(cx,6.58,cz,.36,.24,8.77,INK,"box",atan2(fx,fz))
 detail(cx+(1.8 if along_x else 0),6.4,cz+(0 if along_x else 1.8),.7,2,.7,"8b4a3c")
 var front=Vector3(cx+fx*(d*.5+.03),0,cz+fz*(d*.5+.03))
 var side=Vector3(fz,0,fx).abs()
 detail(front.x,1.05,front.z,.06+side.x*.9,2.1,.06+side.z*.9,"6b4430")
 for e in [-1,1]:
  var p=front+side*e*2.2
  detail(p.x,2.4,p.z,.06+side.x*1.2,1.1,.06+side.z*1.2,"9fc6e2")
  detail(p.x+fx*.04,2.4,p.z+fz*.04,.04+side.x*1.36,.08,.04+side.z*1.36,"f4f1ea")
 # The other three walls: clapboard, corner boards, a brick foot and two windows with shutters.
 for turn in [PI*.5,PI,-PI*.5]:
  var out=frame*Basis(Vector3.UP,turn)
  var deep=4.0 if turn==PI else 3.5
  var span=7.0 if turn==PI else 8.0
  var mid=Vector3(cx,0,cz)+out.z*(deep+.02)
  var at=atan2(out.z.x,out.z.z)
  for k in 14:detail(mid.x,.55+k*.28,mid.z,span-.1,.026,.03,Color(color).darkened(.21),"box",at)
  detail(mid.x,.22,mid.z,span+.06,.44,.1,"9a5a48","box",at)
  for e in [-1,1]:
   var corner=mid+out.x*e*(span*.5-.08)
   detail(corner.x,2.25,corner.z,.2,4.5,.12,"fff6db","box",at)
   var pane=mid+out.x*e*span*.24
   detail(pane.x,2.4,pane.z,1.3,1.6,.1,"fff6db","box",at)
   detail(pane.x,2.4,pane.z,1.1,1.4,.14,"ffc473" if e>0 else "9fc6e2","box",at)
   detail(pane.x,2.4,pane.z,1.1,.07,.18,"fff6db","box",at)
   for j in [-1,1]:
    var leaf=pane+out.x*j*.84
    detail(leaf.x,2.4,leaf.z,.34,1.5,.1,roof,"box",at)
 var porch=front+Vector3(fx,0,fz)*1.2
 detail(porch.x,.12,porch.z,(2.4 if along_x else 3.4),.24,(3.4 if along_x else 2.4),"b9a58a")
 detail(porch.x,2.6,porch.z,(2.4 if along_x else 3.6),.15,(3.6 if along_x else 2.4),roof)
 for e in [-1,1]:detail(porch.x+side.x*e*1.6+fx*.9,1.3,porch.z+side.z*e*1.6+fz*.9,.12,2.4,.12,"f4f1ea")
 # Painted clapboard, louvered shutters, porch rail and lantern.
 var dir=Vector3(fx,0,fz)
 var yaw=atan2(fx,fz)
 for k in 14:
  var wall=front-dir*.025
  detail(wall.x,.3+k*.29,wall.z,6.93,.026,.028,Color(color).darkened(.21),"box",yaw)
 for e in [-1,1]:
  for j in [-1,1]:
   var p=front+side*(e*2.24+j*.802)+dir*.063
   detail(p.x,2.4,p.z,.328,1.45,.081,roof,"box",yaw)
   for k in 4:detail(p.x+.05*fx,2.1+.23*k,p.z+.05*fz,.248,.045,.032,"e9cbac","box",yaw)
  var post=porch+side*e*1.49
  detail(post.x,1.12,post.z,.12,.13,1.97,"fff6db","box",yaw)
  for k in range(-3,4):detail(post.x+.268*k*fx,.66,post.z+.268*k*fz,.065,.82,.065,"fff6db")
  var lamp=front+side*e*.79+dir*.21
  detail(lamp.x,1.87,lamp.z,.23,.42,.23,"+ffe2a4")
  detail(lamp.x,2.14,lamp.z,.34,.14,.34,INK)
  var bed=front+side*e*2.52+dir*.52
  detail(bed.x,.24,bed.z,1.69,.48,.83,"aa6046","box",yaw)
  for k in range(-1,2):detail(bed.x+side.x*.48*k,.62,bed.z+side.z*.48*k,.68,.62,.71,"338469","sphere")
 # Picket fence along the lot front, mailbox, yard tree, sometimes a car in the drive.
 var lot=front+Vector3(fx,0,fz)*3.6
 for k in 24:
  var t=-6+k*.5
  if absf(t)<.8 or lot.x+side.x*t>113.65:continue
  detail(lot.x+side.x*t,.45,lot.z+side.z*t,.08,.9,.08,"f4f1ea")
 for e in [-1,1]:
  var width=minf(5.06,112.7-lot.x) if side.x*e>0 else 5.06
  var rail=lot+side*(.95+width*.5)*e
  detail(rail.x,.7,rail.z,width,.08,.08,"f4f1ea","box",yaw)
 var box=lot+side*1.4+Vector3(fx,0,fz)*.4
 detail(box.x,.6,box.z,.06,1.2,.06,INK)
 detail(box.x,1.2,box.z,.35,.3,.5,PAINTS[rng.randi()%4])
 tree(cx-side.x*5+fx*1,cz-side.z*5+fz*1,.8)
 if rng.randf()<.45:car(cx+side.x*5.2+fx*2.5,cz+side.z*5.2+fz*2.5,PI/2 if fz==0 else 0.0)

func bayview():
 pave(82.5,82.5,75,75,"6f9e5a",-.022)
 road(82.5,82,75,8)
 road(82,82.5,8,75)
 for e in [-1,1]:
  pave(82.5,82+e*5,75,2,"c9c3b5")
  pave(82+e*5,82.5,2,75,"c9c3b5")
 for side in [-1,1]:
  for k in range(-3,4):
   detail(82+k,-.001,82+side*5,.52,.02,1.71,"fff2ce")
   detail(82+side*5,-.001,82+k,1.71,.02,.52,"fff2ce")
  for k in range(45,120,2):
   detail(82+side*5,-.004,k,1.92,.019,.045,"978d88")
   detail(k,-.004,82+side*5,.045,.019,1.92,"978d88")
 for t in [53.0,65.0,99.0,111.0]:
  for e in [-1,1]:
   house(82+e*12,t,-e,0)
   house(t,82+e*12,0,-e)
 for k in 8:
  var t=50+k*9
  for e in [-1,1]:
   streetlamp(82+e*5.6,t,-e,0)
   streetlamp(t,82+e*5.6,0,-e)
 # Half court on the corner lot. The hoop and the players live in scenes.gd.
 pave(54.5,54.5,11.4,11.4,"d9c3a0",-.02)
 pave(54.5,54.5,10.6,10.6,"4a6fb0",-.014)
 pave(54.5,51.6,3.6,4.8,"d8574a",-.008)
 for e in [-1,1]:
  detail(54.5+e*5.2,.0,54.5,.08,.01,10.5,"fbf4e2")
  detail(54.5,.0,54.5+e*5.2,10.5,.01,.08,"fbf4e2")
  detail(54.5+e*1.8,.0,51.6,.08,.01,4.8,"fbf4e2")
 detail(54.5,.0,54.0,3.6,.01,.08,"fbf4e2")
 for k in 15:
  var a=PI*k/14.0
  detail(54.5+cos(a)*4.6,.0,50.6+sin(a)*4.6,.08,.01,1.06,"fbf4e2","box",-a)
 # Boardwalk, beach, umbrellas, lighthouse.
 solid(117,.1,82.5,6,.3,73,"a07a50")
 for k in 70:detail(117,.26,47+k,6,.01,.04,"6b4a32")
 for k in 18:detail(114.1,.8,47+k*4,.1,1.1,.1,"6b4a32")
 detail(114.1,1.3,82.5,.08,.08,73,"6b4a32")
 solid(124,-.35,82.5,8,.6,73,"e8d6a0")
 for k in 6:
  var z=54+k*10
  detail(124,1.2,z,.06,2.4,.06,"f4f1ea")
  detail(124,2.3,z,2.4,.6,2.4,NEON[k%NEON.size()],"cone")
  for i in 8:
   var axis=Vector3(cos(i*TAU/8),0,sin(i*TAU/8))
   strut(Vector3(124,2.62,z),Vector3(124,2.01,z)+axis*1.2,.045,"fffadb")
   detail(124+axis.x*1.12,2.,z+axis.z*1.12,.14,.23,.14,"ffeed7","sphere")
  detail(123.2,-.03,z+.8,1,.02,1.8,PAINTS[k%PAINTS.size()])
  kit.place("Palm",Vector3(113.28,0,z),float(k),Vector3.ONE*(.97+.11*(k%3)),112)
  for j in 6:detail(123.2,-.014,z+.08+j*.27,1.02,.012,.084,"ffeed1")
  kit.place("Bench",Vector3(115.35,.25,z+3),PI/2,Vector3.ONE,58)
  for e in [-1,1]:detail(124.8+e*.25,.08,z+.75,.48,.18,1.82,"fba55e" if e>0 else "fff1ca")
 for j in [49,76,88,116]:kit.place("Palm",Vector3(111.,0,j),.53*j,Vector3.ONE*1.36,115)
 for k in 14:
  var a=k*TAU/14
  detail(126+cos(a)*2.15,19.07,112+sin(a)*2.15,.075,1.04,.075,INK)
  detail(126+cos(a)*2.15,19.55,112+sin(a)*2.15,.095,.07,1.03,INK,"box",-a)
 # A low breakwater, surf bands and weathered steps to the beacon.
 for i in 18:
  detail(128.6+sin(i*.71)*.32,-.041,47+i*4,1.+cos(i*.82)*.42,.026,4.14,"acd9e2","box",sin(i*.86)*.085)
  detail(128.69,.011,47+i*4,1.,.14,1.84,"f5f0dc","sphere")
 for j in 5:detail(126,.104+j*.24,107.07+j*.39,2.35,.25,.42,"8d929c")
 for j in 9:
  detail(124.38,2.7+j*1.54,112,.24,.58,.36,"33516a")
 detail(126,.5,112,6,1.6,6,"8d939e","cyl")
 detail(126,9.8,112,3.4,17,3.4,"f4f1ea","cyl")
 for k in 3:detail(126,4+k*5,112,3.5,1.6,3.5,"c94f4f","cyl")
 detail(126,18.5,112,4.6,.4,4.6,INK,"cyl")
 g(126,19.6,112,2.2,1.8,2.2,"fff2a8","cyl")
 detail(126,21.3,112,3,1.8,3,"c94f4f","cone")
 var s=CollisionShape3D.new()
 s.shape=BoxShape3D.new()
 s.shape.size=Vector3(3.4,19,3.4)
 s.position=Vector3(126,9.5,112)
 body.add_child(s)
 detail(47.5,1.4,40+5.2,.2,2.8,.2,INK)
 detail(50,2.3,45.4,5,1.4,.15,"3a7bd5")
 words(Vector3(50,2.3,45.5),0,"BAYVIEW","f4f1ea",.02)

func park():
 pave(0,82.5,70,75,"5f9a4c",-.022)
 pave(0,82.5,4,75,"d9c9a0")
 pave(0,70,70,4,"d9c9a0")
 # Rose walk and a vine-covered pergola on the cross path.
 for j in [-1,1]:
  for k in range(5):
   var z=62+k*4
   detail(j*3.74,1.93,z,.31,3.86,.31,"a2623d")
   detail(j*3.74,.54,z,.62,1.08,.62,"d7ad7c")
   detail(j*3.74,3.93,z,.48,.24,.48,"ffce83")
   if j==1:
    detail(0,4.15,z,8.93,.25,.25,"804937")
    for n in range(-2,3):detail(n*1.51,4.34,z,.17,.17,4.02,"b97546")
   g(j*2.76,3.68,z,.32,.48,.32,"ffcd61","cyl")
   for n in 4:
    detail(j*(3.73-n*.48),4.35,z,.97,.75,.93,["327753","679a36","4b9339"][n%3],"sphere")
  detail(j*3.74,4.03,70,.28,.25,17.1,"bf865b")
  for z in [60,64,76,80]:
   detail(j*4.89,.29,z,1.91,.58,3.93,"955b44")
   for k in range(5):
    detail(j*4.89,.65,z-1.5+k*.75,1.91,.89,1.27,"428238","sphere")
    for n in range(-1,2):detail(j*4.89+n*.49,1.06,z-1.5+k*.75,.37,.37,.37,["ed5a59","ffc23d","ffe4b3"][posmod(k+n+z,3)],"sphere")
 var pond=Vector2(12,98)
 for k in 40:
  var a=k*TAU/40
  detail(pond.x+cos(a)*15,-.01,pond.y+sin(a)*15,2.6,.012,3,"d9c9a0","box",-a)
  detail(pond.x+cos(a)*11.4,.08,pond.y+sin(a)*11.4,.9,.3,.9,"8d939e","sphere")
  if k%3==0:
   for j in 5:
    var radius=10.8+.13*j
    detail(pond.x+cos(a)*radius,.26,pond.y+sin(a)*radius,.091,.52+.28*(j%3),.091,"629445")
 for k in 17:
  detail(12+sin(k)*5,.014,98+cos(k*7)*6,1.15+.32*(k%4),.012,.094,"9fdbdf","box",.18)
 detail(pond.x,-.005,pond.y,23,.02,23,"3f7fc0","cyl")
 for k in 7:detail(pond.x-5+k*1.6,.01,pond.y+((k*37)%9)-4,.7,.01,.7,"4f9a4c","cyl")
 for k in 4:detail(pond.x-3+k*1.8,.12,pond.y-3+k,.3,.22,.4,"f4f1ea","sphere")
 detail(pond.x+2,.15,pond.y+2,4,.3,4,"6f9e5a","cyl")
 tree(pond.x+2,pond.y+2,.9)
 var placed=0
 while placed<64:
  var x=rng.randf_range(-33,33)
  var z=rng.randf_range(47,118)
  if absf(x)<3.5 or absf(z-70)<3.5 or Vector2(x,z).distance_to(pond)<17.5:continue
  if Vector2(x,z).distance_to(Vector2(-18,62))<6 or Vector2(x,z).distance_to(Vector2(-18,100))<8 or Vector2(x,z).distance_to(Vector2(22,62))<8:continue
  tree(x,z,rng.randf_range(.8,1.4))
  placed+=1
 for k in 6:
  bench(-2.6,52+k*11,PI/2)
  bench(2.6,57+k*11,-PI/2)
 for k in 7:
  streetlamp(-2.4,50+k*11,1,0)
 # Gazebo.
 solid(-18,.2,62,6,.4,6,"e8e2d0")
 detail(-18,.2,62,7,.4,7,"e8e2d0","cyl")
 for k in 8:
  var a=k*TAU/8
  detail(-18+cos(a)*3.1,2,62+sin(a)*3.1,.2,3.6,.2,"f4f1ea","cyl")
 detail(-18,3.9,62,7,.3,7,"f4f1ea","cyl")
 detail(-18,5.3,62,8,2.6,8,"3f6f8c","cone")
 # Playground.
 pave(-18,100,14,12,"e8d6a0",-.017)
 for e in [-1,1]:
  detail(-22+e*2,1.5,96,.14,3,.14,"c94f4f","box",e*.2)
  detail(-22+e*2,1.5,97.6,.14,3,.14,"c94f4f","box",-e*.2)
 detail(-22,2.95,96.8,4.4,.14,.14,"c94f4f")
 for e in [-1,1]:
  for c in [-1,1]:detail(-22+e*1+c*.3,1.9,96.8,.03,2.1,.03,"8d939e")
  detail(-22+e*1,.8,96.8,.8,.08,.35,"2a2f45")
 for x in [-16,-14.4]:
  for z in [98,99.6]:detail(x,1,z,.14,2,.14,"3a7bd5")
 detail(-15.2,2,98.8,1.9,.12,1.9,"f2b33d")
 for k in 6:detail(-15.2,1.7-k*.3,100.4+k*.45,.9,.1,.5,"f2b33d")
 for k in 5:detail(-14.2,.35+k*.35,98.8,.06,.06,1.5,"8d939e")
 detail(-19,.4,104,3.4,.12,.3,"3f8f6f")
 detail(-19,.2,104,.3,.4,.3,INK)
 # Founder statue and the park gate.
 solid(0,1,51,2.4,2,2.4,"c9ced6")
 for e in [-1,1]:detail(e*.22,2.55,51,.3,1.1,.32,"6b8a6a")
 detail(0,3.5,51,.8,1.0,.45,"6b8a6a")
 detail(0,4.2,51,.42,.42,.42,"6b8a6a","sphere")
 detail(.55,4.2,51,.18,1.2,.18,"6b8a6a","box",0.0)
 detail(-.55,3.3,51,.18,.9,.18,"6b8a6a")
 words(Vector3(0,1.2,52.22),0,"MARGARET OKONJO\nFOUNDER OF WESTBROOK","3a3226",.009,40).outline_size=0
 for e in [-1,1]:solid(e*4,2.4,46.4,1.2,4.8,1.2,"8d939e")
 detail(0,4.9,46.4,9.2,.6,.6,"2a2f45")
 words(Vector3(0,4.9,46.72),0,"EVERGREEN PARK","f2d38a",.024)
 # Bandshell and the hot dog cart.
 solid(22,.5,62,10,1,6,"e8e2d0")
 detail(22,3.5,59.4,11,6,.4,"f4f1ea")
 for k in 4:detail(22,6.2+k*.15,59.9+k*.6,11-k*.6,.3,1.2,"f4f1ea")
 for k in 5:g(18+k*2,5.8,60.6,.3,.3,.3,NEON[k%NEON.size()],"sphere")
 detail(22,3.48,59.66,9.77,4.69,.12,"254269")
 for j in range(-10,11):
  detail(22+.43*j,1.99,59.8,.27,1.51+1.08*sin(j*2.),.16,"+4dd5c0")
 words(Vector3(22,4.64,59.84),0,"SUNDAYS IN THE PARK","fff2bc",.012,56)
 for e in [-1,1]:
  detail(22+e*4,2.26,63.12,1.1,2.52,.84,"19243d")
  for y in [1.72,2.81]:detail(22+e*4,y,63.52,.83,.83,.225,"445471","sphere")
 detail(5,.6,58,1.6,1.2,.9,"c94f4f")
 detail(5,1.9,58,.05,1.4,.05,INK)
 detail(5,2.7,58,2.2,.5,2.2,"f2b33d","cone")
 words(Vector3(5,.9,58.46),0,"HOT DOGS","f4f1ea",.008,40)

var hands=[]
func clock_face():
 for side in 4:
  var basis=Basis(Vector3.UP,side*PI/2)
  var center=Vector3(-82,20.25,55)+basis.z*2.52
  for band in [[1.87,0.0,INK],[1.76,.055,"f3ac46"],[1.63,.105,INK],[1.53,.153,"fff2cb"]]:
   var m=basis*Basis(Vector3.RIGHT,PI*.5)*Basis.from_scale(Vector3(band[0]*2,.09,band[0]*2))
   var batch=glowkit.pieces if band[0]<1.6 else pieces
   batch.append([Transform3D(m,center+basis.z*band[1]),Color(band[2]).srgb_to_linear(),"cyl"])
  for j in 12:
   var rot=basis*Basis(Vector3.BACK,j*TAU/12)
   var size=Vector3(.13,.32,.04) if j%3==0 else Vector3(.085,.19,.04)
   pieces.append([Transform3D(rot*Basis.from_scale(size),center+rot.y*1.28+basis.z*.225),Color(INK).srgb_to_linear(),"box"])
  for k in 2:
   var joint=Node3D.new()
   add_child(joint)
   joint.transform=Transform3D(basis,center+basis.z*(.28+.07*k))
   var length=1.33 if k==1 else .86
   block.box(joint,Vector3(0,length*.45,0),Vector3(.11 if k==1 else .18,length,.055),INK)
   hands.append([joint,basis,k])
  var hub=center+basis.z*.42
  detail(hub.x,hub.y,hub.z,.33,.33,.33,"e05739","sphere")
 for e in [-1,1]:
  for j in [-1,1]:
   detail(-82+e*2.38,12,55+2.38*j,.39,23.9,.39,"c58959")
  for y in [4.0,8.0,12.0,22.6]:
   detail(-82,y,55+e*2.52,5.23,.23,.19,"e8bf88")
   detail(-82+e*2.52,y,55,.19,.23,5.23,"e8bf88")
  detail(-82+e*1.38,9.72,57.55,.72,9.75,.09,"273567" if e>0 else "a72b49")
  for j in 3:
   detail(-82+e*1.38,5.2+j*.2,57.63,.73,.07,.02,"f6c462")

func set_time(minutes):
 for joint in hands:
  var t=fmod(minutes,720.0)
  joint[0].basis=joint[1]*Basis(Vector3.BACK,-TAU*t/(60.0 if joint[2]==1 else 720.0))

func university():
 preload("res://campus.gd").new().build(self)
 pave(-82.5,0,71,72,"c9c3b5",-.022)
 pave(-82.5,82.5,71,75,"c9c3b5",-.022)
 pave(-82,82,40,40,"5f9a4c",-.017)
 for yaw in [PI/4,-PI/4]:detail(-82,-.009,82,3,.01,56,"d9c9a0","box",yaw)
 pave(-82,82,40,3,"d9c9a0")
 pave(-82,82,3,40,"d9c9a0")
 # Halls around the quad.
 tower(-110,82,12,36,14,"8b4a3c","brick")
 words(Vector3(-103.9,12,82),PI/2,"ENGINEERING","efe6d6",.024)
 tower(-55,82,12,36,14,"8b4a3c","brick")
 words(Vector3(-61.1,12,82),-PI/2,"PHYSICS","efe6d6",.024)
 detail(-61.08,6,76,.04,3,3.4,"15171d")
 g(-61.1,6.1,76,.02,1.6,1.4,"7fe9ff")
 words(Vector3(-61.14,4.2,76),-PI/2,"WING CLOSED FOR REPAIRS","f2b33d",.008,40)
 for k in 6:detail(-61.1,1.1+k*.0,70+k*2.4,.6,2.2,.06,"efe6d6")
 tower(-82,113,30,10,12,"9c6a4a","brick")
 for k in 8:detail(-92.5+k*3,4.5,107.6,.9,9,.9,"efe6d6","cyl")
 for k in 3:solid(-82,.8-k*.3,106.6-k*.6,24-k,.4,1.2,"d8d0bd")
 detail(-82,10,107.6,28,.6,1.4,"efe6d6")
 detail(-82,14.6,113,8,6,8,"8fb3a0","sphere")
 words(Vector3(-82,10,106.85),PI,"BENNETT LIBRARY","3a3226",.024)
 # Clock tower at the quad's north edge, visible from the avenue.
 solid(-82,12,55,5,24,5,"8b4a3c")
 clock_face()
 for e in [-1,1]:
  for c in [-1,1]:detail(-82+e*2.2,23,55+c*2.2,.6,2.4,.6,"efe6d6")
 detail(-82,24.4,55,5.6,.5,5.6,"efe6d6")
 detail(-82,28,55,4.6,6.8,4.6,"3a5a6a","cone")
 # Bell gallery at sixteen metres. Keep the central approach clear.
 solid(-82,15.75,59.95,10,.5,5,"e9cba7")
 detail(-82,15.41,60,10.3,.22,5.2,"323e62")
 g(-82,15.28,62.55,10.2,.085,.09,"ffc946")
 for j in 19:
  detail(-86.5+j*.5,16.008,59.95,.017,.01,4.96,"965f49")
 for j in 3:
  detail(-82,16.014,57.76+2.18*j,9.75,.015,.07,"684649")
 for side in [-1,1]:
  var x=-82+side*4.74
  solid(x,16.43,60,.19,.86,4.7,"243049")
  detail(x,16.88,60,.32,.1,4.96,"f7c071")
  for k in 3:
   var z=58+2*k
   detail(x,16.49,z,.29,1.08,.29,"654341")
   g(x,17.14,z,.36,.39,.36,"ffe189","sphere")
  for k in 5:
   detail(-82+side*2,15.24-k*.39,59.57-k*.38,.53,.41,4.2-k*.76,"7c443b")
 # Warm bulbs, striped awnings and club tables along the edges of the quad.
 for side in [-1,1]:
  var x=-82+side*11
  for z in [75,91]:
   var cloth="de4e62" if side>0 else "f4ac37"
   for a in [-1,1]:
    for b in [-1,1]:
     detail(x+a*2.18,1.5,z+b*1.39,.085,3,.085,"253357")
   for j in 9:
    var c=cloth if j%2==0 else "f4dca9"
    detail(x-2+j*.5,2.94,z,.502,.22,3.36,c)
    for a in [-1,1]:
     detail(x-2+j*.5,2.73,z+a*1.62,.5,.32,.12,c)
     if j%2==1:g(x-2+j*.5,2.48,z+a*1.62,.12,.16,.12,"ffe694","sphere")
   for side_z in [-1,1]:
    detail(x,2.39,z+side_z*1.51,3.66,.48,.12,"1d2c46")
    words(Vector3(x,2.39,z+side_z*1.592),0 if side_z==1 else PI,("JOIN ROBOTICS" if side==1 else "CAMPUS PRESS") if z==75 else ("TUTOR SIGNUPS" if side==1 else "ADOPT A CAT"),"ffe2af",.006,35)
   solid(x,.49,z,4.4,.98,2.82,"253357")
   detail(x,1,z,4.56,.1,2.96,"e4c8a1")
   for j in 4:
    detail(x-1.5+j,1.21,z,.65,.33,.52,PAINTS[j])
    detail(x-1.5+j,1.22,z,.098,.35,.53,"f2e8c0")
 for j in 23:
  var x=-93+j
  var y=5.7-1.6*sin(j*PI/22)
  detail(x,y,69,1.07,.048,.048,INK)
  g(x,y-.18,69,.19,.25,.19,["ffb964","fa4669","62e6f6"][j%3],"sphere")
 for x in [-93,-71]:
  detail(x,2.87,69,.13,5.74,.13,INK)
 # University gate on the avenue.
 for e in [-1,1]:solid(-48,3,82+e*6,1.4,6,1.4,"8b4a3c")
 detail(-48,6.4,82,1,1,13.4,"2a2f45")
 words(Vector3(-47.45,6.4,82),PI/2,"WESTBROOK UNIVERSITY","f2d38a",.022)
 for k in 8:
  tree(-104+k*3+((k%2)*2),60,.8)
  tree(-104+k*3,104,.8)
 # Stadium, dorms and the campus bookstore.
 var sz=-2.0
 pave(-82,sz,44,26,"4f9a4c",-.017)
 for e in [-1,1]:
  pave(-82,sz+e*12.9,44,.2,"f4f1ea")
  pave(-82+e*21.9,sz,.2,26,"f4f1ea")
 pave(-82,sz,.2,26,"f4f1ea")
 for k in 24:
  var a=k*TAU/24
  detail(-82+cos(a)*4,-.004,sz+sin(a)*4,1.1,.01,.18,"f4f1ea","box",-a+PI/2)
 for k in 5:
  for e in [-1,1]:
   solid(-82,.6+k*1.2,sz+e*(14+k*1.5),48+k*3,1.2,1.5,"8d939e")
   detail(-82,1.22+k*1.2,sz+e*(14+k*1.5),48+k*3,.04,1.2,["c94f4f","3a7bd5"][k%2])
   solid(-82+e*(23.5+k*1.5),.6+k*1.2,sz,1.5,1.2,26,"8d939e")
   # Seats in blocks with stairs between, and a home crowd in team colors.
   for j in 40+k*2:
    var sx=-82+(j-19.5-k)*1.17
    if (j-k)%10==0:
     detail(sx,1.26+k*1.2,sz+e*(14+k*1.5),.8,.05,1.45,"f4f1ea")
     continue
    fan(Vector3(sx,1.24+k*1.2,sz+e*(14.1+k*1.5)))
   for j in 21:
    if j%7!=3:fan(Vector3(-82+e*(23.6+k*1.5),1.24+k*1.2,sz-12+j*1.2))
 for p in [Vector2(-110,-24),Vector2(-54,-24),Vector2(-110,20),Vector2(-54,20)]:
  detail(p.x,11,p.y,.5,22,.5,INK)
  detail(p.x,22.4,p.y,3.4,2,.4,INK)
  g(p.x,22.4,p.y+(.22 if p.y<0 else -.22),3.1,1.7,.02,"fff8e0")
 solid(-112,6,sz,1,8,12,"15171d")
 g(-111.45,6,sz,.02,6,10.6,"0e2a4a")
 words(Vector3(-111.4,7,sz),PI/2,"WOLVES  0","ffd23f",.03)
 words(Vector3(-111.4,5,sz),PI/2,"VISITORS  0","f4f1ea",.022)
 words(Vector3(-82,8.6,sz+22),0,"WOLVES STADIUM","f2d38a",.03)
 arcade(Vector3(-51.2,0,sz),Vector3(1,0,0),42.5,true)
 for e in [-1,1]:arcade(Vector3(-82,0,sz+e*21.4),Vector3(0,0,e),61,false)
 for k in 4: # match-day street furniture on the avenue side
  bench(-48.9,sz-17+k*11.4,PI/2)
  kit.place("Bin",Vector3(-48.9,0,sz-14.6+k*11.4),0,Vector3.ONE,48)
 tower(-100,30,24,8,12,"c9a46a","brick")
 tower(-66,30,24,8,12,"c9a46a","brick")
 words(Vector3(-100,10,34.1),0,"HALL A  •  DORMS","3a3226",.018)
 tower(-60,-29,16,10,8,"3f6f8c","brick")
 words(Vector3(-51.9,6.6,-29),PI/2,"CAMPUS BOOKS  •  CAFE","f4f1ea",.016)

# Distant skyline, hills and water beyond the playable city.
func horizon():
 # Staggered silhouette cards in depth. One mass per building, sparse light ribbons.
 var skyline=RandomNumberGenerator.new()
 skyline.seed=3992
 for axis in 2:
  for layer in 2:
   for k in range(-12,13):
    var span=skyline.randf_range(9.,17.)
    var h=skyline.randf_range(17.,73.)+layer*12
    var along=k*15.7+layer*6.
    var away=-145-layer*33+skyline.randf_range(-7,6)
    var x=along if axis==0 else away
    var z=away if axis==0 else along
    var color=["45557e","657ca6","3b5274","457076","846780"][skyline.randi()%5]
    detail(x,h*.5,z,span,h,span,color)
    var tiers=skyline.randi()%4
    for j in tiers:
     var size=span*(.81-.22*j)
     detail(x,h+2+j*4,z,size,4.,size,color)
     detail(x,h+4+j*4,z,size+.3,.24,size+.3,"+ffc473" if k%4==0 else "7997bc")
    if tiers==3:detail(x,h+17,z,.43,11,.43,"223256")
    if layer==1:continue
    for j in range(4,int(h-2),4):
     var tone="ffc473" if (k+j)%7==0 else "7fb4d6"
     if k%3==0:detail(x,j,z,span+.12,1.05,span+.12,tone)
     elif axis==0:detail(x,j,z+span*.5,span*.7,1.98,.19,tone)
     else:detail(x+span*.5,j,z,.19,1.98,span*.7,tone)
    if k%3==1:
     for e in [-1,1]:
      detail(x+e*span*.28,h*.5,z,1.47,h+2,span+.47,color)
 for k in 7:detail(-120+k*40,0,175,70,28+k%3*8,40,"6a8f6a","sphere")
 for k in 3:detail(300+k*30,4,-80+k*90,60,14,50,"6a8f6a","sphere")
