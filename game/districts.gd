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
const LANE_OFFSET=[2.4,-2.4]
# Sidewalk loops for district pedestrians (city.gd walks them).
const ROUTES=[
 [Vector3(-100,0,-48.4),Vector3(30,0,-48.4)],
 [Vector3(-33,0,-49.5),Vector3(-7,0,-49.5),Vector3(-7,0,-61),Vector3(-33,0,-61)],
 [Vector3(-110,0,-78.4),Vector3(30,0,-78.4)],
 [Vector3(-79,0,-50),Vector3(-79,0,-116)],
 [Vector3(72,0,-50),Vector3(72,0,-117)],
 [Vector3(88,0,-117),Vector3(88,0,-50)],
 [Vector3(72.3,0,-60),Vector3(72.3,0,-104)],
 [Vector3(87.7,0,-66),Vector3(87.7,0,-110)],
 [Vector3(76.5,0,-30),Vector3(76.5,0,32)],
 [Vector3(87.5,0,30),Vector3(87.5,0,-30)],
 [Vector3(77,0,48),Vector3(77,0,118)],
 [Vector3(87,0,118),Vector3(87,0,48)],
 [Vector3(48,0,77),Vector3(112,0,77)],
 [Vector3(117,0,50),Vector3(117,0,116)],
 [Vector3(0,0,48),Vector3(0,0,117)],
 [Vector3(-33,0,70),Vector3(33,0,70)],
 [Vector3(-3,0,98),Vector3(12,0,83),Vector3(27,0,98),Vector3(12,0,113)],
 [Vector3(1,0,60),Vector3(1,0,110)],
 [Vector3(-82,0,63),Vector3(-82,0,101)],
 [Vector3(-100,0,82),Vector3(-63,0,82)],
 [Vector3(-96,0,68),Vector3(-68,0,96)],
 [Vector3(-110,0,26),Vector3(-56,0,26)],
 [Vector3(-100,0,46.5),Vector3(100,0,46.5)],
 [Vector3(46.5,0,-100),Vector3(46.5,0,100)],
 [Vector3(-46.5,0,100),Vector3(-46.5,0,-100)],
 [Vector3(100,0,-35.5),Vector3(-100,0,-35.5)],
]

func ring_point(lane,t):
 var corners=RING if lane==0 else [RING[0],RING[3],RING[2],RING[1]]
 var off=LANE_OFFSET[lane]
 var total=0.0
 for i in 4:total+=corners[i].distance_to(corners[(i+1)%4])
 t=fposmod(t,total)
 for i in 4:
  var a=corners[i]
  var b=corners[(i+1)%4]
  var len=a.distance_to(b)
  if t<=len:
   var dir=(b-a)/len
   var p=a+dir*t+Vector2(-dir.y,dir.x)*off*(1 if lane==0 else -1)
   return [Vector3(p.x,0,p.y),atan2(dir.x,dir.y),total]
  t-=len
 return [Vector3(corners[0].x,0,corners[0].y),0.0,total]

func spawn_traffic():
 for lane in 2:
  for k in 7:
   var car=block.vehicle(0,0,PAINTS[(k*3+lane)%PAINTS.size()])
   ring.append([car,lane,k*46.0+lane*20])
 advance(0)

func advance(dt):
 for c in ring:
  var travel=8.5*dt
  for o in ring:
   if o==c or o[1]!=c[1]:continue
   var gap=fposmod(o[2]-c[2],324.0)
   if gap>0:travel=minf(travel,maxf(0,gap-6.5))
  c[2]+=travel
  var at=ring_point(c[1],c[2])
  var target=at[0]+Vector3(0,.53,0)
  c[0].position=target
  c[0].rotation.y=lerp_angle(c[0].rotation.y,at[1],1-exp(-dt*6)) if dt>0 else at[1]

func build(b):
 block=b
 srgb=true
 rng.seed=2026
 add_child(body)
 spawn_traffic()
 for part in ["ground","central","strip","harbor","bayview","park","university","horizon"]:
  glowkit=preload("res://westbrook.gd").new()
  glowkit.srgb=true
  flatkit=preload("res://westbrook.gd").new()
  flatkit.srgb=true
  call(part)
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
  flatkit.free()

static func zone(p):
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
 l.pixel_size=px
 l.font_size=64
 l.modulate=Color(color)
 l.outline_size=10
 l.outline_modulate=Color(color).darkened(.75)
 l.double_sided=false
 l.visibility_range_end=reach
 return l

func road(x,z,w,d):
 flatkit.detail(x,-.008,z,w,.01,d,"384561")
 var along=d>w
 var n=int((d if along else w)/6)
 for k in n:
  var t=-(d if along else w)*.5+3+k*6
  if along:flatkit.detail(x,-.002,z+t,.14,.01,2.4,"fff4cb")
  else:flatkit.detail(x+t,-.002,z,2.4,.01,.14,"fff4cb")

func pave(x,z,w,d,color,y=-.012):flatkit.detail(x,y,z,w,.01,d,color)

func streetlamp(x,z,dx,dz):
 detail(x,2.6,z,.14,5.2,.14,INK)
 detail(x+dx*.55,5.15,z+dz*.55,.14+absf(dx)*1.1,.12,.14+absf(dz)*1.1,INK)
 g(x+dx*1.1,5.04,z+dz*1.1,.45,.08,.45,"fff2c8")

func tree(x,z,s=1.0):
 detail(x,1.1*s,z,.32*s,2.2*s,.32*s,"663833")
 var greens=["2f7a43","3f8f4f","58aa54","19714e"]
 for k in 3:detail(x+(k-1)*.5*s,(2.6+k*.45)*s,z+((k%2)-.5)*.6*s,(2.2-k*.35)*s,(1.9-k*.3)*s,(2.2-k*.35)*s,greens[(k+int(x))%4],"sphere")

func car(x,z,yaw):
 var c=block.vehicle(x,z,PAINTS[rng.randi()%PAINTS.size()])
 c.rotation.y=yaw

func bench(x,z,yaw):
 var ax=Vector3(cos(yaw),0,-sin(yaw))
 detail(x,.46,z,1.9,.06,.5,"8a5a3c","box",yaw)
 detail(x-sin(yaw)*.25,.72,z-cos(yaw)*.25,1.9,.42,.08,"8a5a3c","box",yaw)
 for e in [-1,1]:detail(x+ax.x*e*.85,.23,z+ax.z*e*.85,.08,.46,.45,INK,"box",yaw)

# Facade windows: glass bands for towers, punched windows (some lit) for low buildings.
func tower(x,z,w,d,h,color,style="glass"):
 solid(x,h*.5,z,w,h,d,color)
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
 detail(x,h+.3,z,w+.4,.6,d+.4,trim)
 detail(x+w*.2,h+1,z-d*.2,w*.3,1.4,d*.25,"9aa3b5")
 if h>40:
  detail(x,h+4,z,.3,8,.3,INK)
  g(x,h+8.1,z,.45,.45,.45,"ff4040","sphere")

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
 # Traffic signals and crosswalks at the four big intersections.
 for p in [Vector2(40,40),Vector2(-40,40),Vector2(40,-42),Vector2(-40,-42)]:
  for e in [-1,1]:
   detail(p.x+e*5.6,2.1,p.y+e*5.6,.16,4.2,.16,INK)
   detail(p.x+e*5.6,3.9,p.y+e*5.6,.4,1.1,.4,INK)
   g(p.x+e*5.6,4.2,p.y+e*5.6-e*.21,.22,.22,.02,"16ff92")
   for k in range(-4,5):
    detail(p.x+k,-.001,p.y+e*7,.5,.01,2,"cbdbeb")
    detail(p.x+e*7,-.001,p.y+k,2,.01,.5,"cbdbeb")
 for p in [[0,46.2,0.0],[24,46.2,0.0],[-24,46.2,0.0],[46.2,10,PI/2],[46.2,-22,PI/2],[-46.2,10,PI/2],[-46.2,-60,PI/2],[20,-47.8,0.0],[-60,-47.8,0.0],[46.2,-70,PI/2],[-46.2,70,PI/2],[33.8,80,PI/2]]:
  car(p[0],p[1],p[2])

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
    for k in 4:detail(cx,96+1+k*1.4,cz,18-k*4,1.4,18-k*4,"4a5f8c")
    detail(cx,108,cz,.6,10,.6,INK)
    g(cx,113,cz,.6,.6,.6,"ff4040","sphere")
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
 words(Vector3(-80,6,-46.9),0,"CENTRAL DISTRICT","f4f1ea",.035,200)

func plaza(cx,cz):
 pave(cx,cz,30,28,"a89f8a",-.017)
 for k in range(-6,7):flatkit.detail(cx+k*2.3,-.008,cz,.06,.01,28,"8f8672")
 # City hall: columns, steps, pediment, dome.
 var hz=cz-8
 solid(cx,7,hz,26,14,10,"d6cdb6")
 for k in 8:detail(cx-10.5+k*3,5,hz+5.6,.9,10,.9,"f4f1ea","cyl")
 for k in 3:solid(cx,.2+k*.3,hz+6.6+k*.6,22-k*.8,.4,1.2,"d8d0bd")
 for k in 3:detail(cx,10.6+k*.5,hz+5.6,24-k*7,.5,1.4,"f4f1ea")
 detail(cx,10.2,hz+5.6,24,.4,1.6,"d8d0bd")
 detail(cx,15,hz,9,2,9,"d8d0bd","cyl")
 detail(cx,17.4,hz,8.4,6,8.4,"8fb3a0","sphere")
 detail(cx,21,hz,1,1.6,1,"f4f1ea","cyl")
 detail(cx,23,hz,.08,3,.08,INK)
 detail(cx+.5,23.9,hz,1,.6,.04,"3a7bd5")
 words(Vector3(cx,12.1,hz+6.35),0,"CITY HALL","3a3226",.03)
 for k in 8:
  for e in [-1,1]:detail(cx+e*(4.5+k*1.2),3+(k%3)*3.4,hz+5.04,.8,1.6,.04,"7fb4d6")
 # Fountain, benches, flags, trees.
 var fz=cz+6
 detail(cx,.35,fz,8,.7,8,"c9c3b5","cyl")
 g(cx,.62,fz,7.2,.1,7.2,"6fc7ff","cyl")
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
   for y in range(5,int(h)-2,3):
    for j in 4:detail(face+normal*.03,y,cz-3.6+j*2.4,.06,1.4,1.5,"ffd27a" if rng.randf()<.45 else "2a3550")
   detail(face+normal*.25,h-2.4,cz,.2,2.6,9.6,"15171d")
   for y in [h-1.05,h-3.75]:g(face+normal*.37,y,cz,.06,.12,9.6,neon)
   for e in [-1,1]:g(face+normal*.37,h-2.4,cz+e*4.8,.06,2.7,.12,neon)
   words(Vector3(face+normal*.4,h-2.4,cz),yaw,STRIP_NAMES[n%STRIP_NAMES.size()],neon,.026,200)
   detail(face+normal*1.3,3.3,cz,2.6,.32,9.4,"15171d")
   for j in 16:g(face+normal*2.55,3.18,cz-4.5+j*.6,.16,.16,.16,"fff1c4" if j%2 else neon,"sphere")
   g(face+normal*.04,1.5,cz,.04,2.6,6.4,["ffc7f0","c7f4ff","fff0b8"][n%3])
   detail(face+normal*.06,1.5,cz,.04,2.8,.12,INK)
   if n%3==2:
    detail(face+normal*1.4,h*.5+2,cz-4.2,1.6,h-2,.3,"15171d")
    g(face+normal*1.4,h*.5+2,cz-4.03,1.4,h-2.4,.02,neon)
    var word=STRIP_NAMES[n%STRIP_NAMES.size()].split(" ")[0]
    var tall=""
    for ch in word.length():tall+=word[ch]+("\n" if ch<word.length()-1 else "")
    var l=words(Vector3(face+normal*1.4,h*.5+2,cz-4.0),0.0,tall,"15171d",.03,200)
    l.outline_size=0
   if n%2==0:
    for e in [-1,1]:detail(cx+e*3,h+2.5,cz,.25,5,.25,INK)
    detail(cx,h+4.2,cz,9,3.2,.3,"f4f1ea")
    words(Vector3(cx,h+4.2,cz+.17),0,["NOVA COLA  •  TASTE THE SPARK","VOLT RUNNERS  •  NEW SEASON","WIN BIG AT LUCKY 7"][n%3],"c94f4f",.018,220)
   n+=1
  for k in 7:
   var z=-50-k*11
   detail(80+side*7,2.8,z,.16,5.6,.16,INK)
   g(80+side*7,5.7,z,.5,.5,.5,NEON[(k+int(side>0))%NEON.size()],"sphere")
 for p in [[76,-60,0.0],[84,-75,PI],[76,-96,0.0],[84,-108,PI]]:car(p[0],p[1],p[2])

func harbor():
 pave(82.5,0,75,74,"777c86",-.022)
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
  words(Vector3(74.2,10.2,z),PI/2,"IRON HARBOR CO.  •  WAREHOUSE %d"%(k+1),"f4f1ea",.022)
  for j in 3:detail(56+j*6,12.7,z,2.4,.3,8,"9fc6e2")
 # Container yard.
 for cz in [-27,-19.5,-12,10,17.5,25]:
  for cx in [91,98,105]:
   var levels=1+rng.randi()%3
   for l in levels:
    var color=["c94f4f","3a7bd5","f2b33d","3f8f6f","e8742f","8357be"][rng.randi()%6]
    solid(cx,1.3+l*2.6,cz,6,2.6,2.44,color)
    for j in 9:
     for e in [-1,1]:detail(cx-2.6+j*.65,1.3+l*2.6,cz+e*1.24,.06,2.4,.04,Color(color).darkened(.2).to_html(false))
 # Quay edge, bollards, cranes.
 detail(120,-.2,0,1,.7,74,"6c7486")
 for k in 12:detail(118.8,.35,-33+k*6,.5,.7,.5,INK,"cyl")
 for cz in [-12.0,14.0]:
  for lx in [113,119]:
   for e in [-1,1]:solid(lx,14,cz+e*5,1,28,1,"f2b33d")
  detail(116,28.6,cz,8,1.4,11,"f2b33d")
  detail(124,30.2,cz,42,1.2,1.8,"f2b33d")
  detail(100,30.2,cz,10,1.2,1.8,"f2b33d")
  detail(97,28.5,cz,4,3,3,"6c7486")
  detail(119,26,cz,3,2.6,3,"c94f4f")
  g(120.55,26.3,cz,.04,1.2,2.4,"9fd8ff")
  detail(138,22,cz,.06,16,.06,INK)
  detail(138,13.8,cz,3,.5,2.4,"f2b33d")
 # Docked cargo ship.
 solid(152,2,0,64,8,14,"2f2a36")
 detail(152,-.25,0,64.2,.8,14.2,"c94f4f")
 detail(152,6.1,0,64,.2,14,"6c7486")
 solid(176,10,0,8,8,12,"f4f1ea")
 g(171.95,12,0,.04,1,10,"9fd8ff")
 detail(178,15.5,0,2,3,2,"c94f4f","cyl")
 for cx in [130,137,144,151,158]:
  for l in 2:solid(cx,7.5+l*2.6,(l*3-1.5),6,2.6,2.44,["3a7bd5","f2b33d","c94f4f","3f8f6f"][(cx+l)%4])
 words(Vector3(140,3.5,7.06),0,"ORION STAR  •  WESTBROOK","f4f1ea",.03)
 # Pier and the yard fence.
 solid(130,-.15,-30,20,.4,4,"8a6a45")
 for k in 20:detail(121+k,.06,-30,.04,.02,4,"6b4a32")
 for k in 30:
  var z=-34+k*2.4
  if absf(z)<4:continue
  detail(46.6,1.1,z,.08,2.2,.08,"8d939e")
 detail(46.6,2.2,-19,.05,.05,30,"8d939e")
 detail(46.6,2.2,19,.05,.05,30,"8d939e")
 detail(46.6,1.1,-19,.02,2,30,"b9c0cc")
 detail(46.6,1.1,19,.02,2,30,"b9c0cc")
 words(Vector3(46.5,2.9,-5),-PI/2,"PIER 7  •  AUTHORIZED PERSONNEL ONLY","f2b33d",.012)
 for p in [[88,-35,0.0],[76,12,0.0]]:
  for k in 4:detail(p[0],.12+k*.2,p[1]+k*.02,1.2,.14,1.2,"a07a50")

func house(cx,cz,fx,fz):
 var along_x=fz!=0
 var w=7.0
 var d=8.0
 var color=PASTEL[rng.randi()%PASTEL.size()]
 var roof=["8a3a34","4a5266","6b4a32","3a5a6a"][rng.randi()%4]
 solid(cx,2.25,cz,w if along_x else d,4.5,d if along_x else w,color)
 for k in 4:
  var depth=d+.6-k*2.3
  detail(cx,4.75+k*.55,cz,(w+.6) if along_x else depth,.55,depth if along_x else (w+.6),roof)
 detail(cx+(1.8 if along_x else 0),6.4,cz+(0 if along_x else 1.8),.7,2,.7,"8b4a3c")
 var front=Vector3(cx+fx*(d*.5+.03),0,cz+fz*(d*.5+.03))
 var side=Vector3(fz,0,fx).abs()
 detail(front.x,1.05,front.z,.06+side.x*.9,2.1,.06+side.z*.9,"6b4430")
 for e in [-1,1]:
  var p=front+side*e*2.2
  detail(p.x,2.4,p.z,.06+side.x*1.2,1.1,.06+side.z*1.2,"9fc6e2")
  detail(p.x+fx*.04,2.4,p.z+fz*.04,.04+side.x*1.36,.08,.04+side.z*1.36,"f4f1ea")
 var porch=front+Vector3(fx,0,fz)*1.2
 detail(porch.x,.12,porch.z,(2.4 if along_x else 3.4),.24,(3.4 if along_x else 2.4),"b9a58a")
 detail(porch.x,2.6,porch.z,(2.4 if along_x else 3.6),.15,(3.6 if along_x else 2.4),roof)
 for e in [-1,1]:detail(porch.x+side.x*e*1.6+fx*.9,1.3,porch.z+side.z*e*1.6+fz*.9,.12,2.4,.12,"f4f1ea")
 # Picket fence along the lot front, mailbox, yard tree, sometimes a car in the drive.
 var lot=front+Vector3(fx,0,fz)*3.6
 for k in 24:
  var t=-6+k*.5
  if absf(t)<.8:continue
  detail(lot.x+side.x*t,.45,lot.z+side.z*t,.08,.9,.08,"f4f1ea")
 detail(lot.x,.7,lot.z,.04+side.x*12,.06,.04+side.z*12,"f4f1ea")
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
 for t in [53.0,65.0,99.0,111.0]:
  for e in [-1,1]:
   house(82+e*12,t,-e,0)
   house(t,82+e*12,0,-e)
 for k in 8:
  var t=50+k*9
  for e in [-1,1]:
   streetlamp(82+e*5.6,t,-e,0)
   streetlamp(t,82+e*5.6,0,-e)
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
  detail(123.2,-.03,z+.8,1,.02,1.8,PAINTS[k%PAINTS.size()])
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
 var pond=Vector2(12,98)
 for k in 40:
  var a=k*TAU/40
  detail(pond.x+cos(a)*15,-.01,pond.y+sin(a)*15,2.6,.012,3,"d9c9a0","box",-a)
  detail(pond.x+cos(a)*11.4,.08,pond.y+sin(a)*11.4,.9,.3,.9,"8d939e","sphere")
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
 detail(5,.6,58,1.6,1.2,.9,"c94f4f")
 detail(5,1.9,58,.05,1.4,.05,INK)
 detail(5,2.7,58,2.2,.5,2.2,"f2b33d","cone")
 words(Vector3(5,.9,58.46),0,"HOT DOGS","f4f1ea",.008,40)

func university():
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
 for k in 3:solid(-82,.2+k*.3,106.6-k*.6,24-k,.4,1.2,"d8d0bd")
 detail(-82,10,107.6,28,.6,1.4,"efe6d6")
 detail(-82,14.6,113,8,6,8,"8fb3a0","sphere")
 words(Vector3(-82,10,106.85),PI,"BENNETT LIBRARY","3a3226",.024)
 # Clock tower at the quad's north edge, visible from the avenue.
 solid(-82,12,55,5,24,5,"8b4a3c")
 for e in [-1,1]:
  g(-82,19.5,55+e*2.53,2.6,2.6,.03,"f4efe4")
  detail(-82,19.9,55+e*2.56,.12,1.0,.03,INK)
  detail(-81.7,19.5,55+e*2.56,.7,.1,.03,INK)
  g(-82+e*2.53,19.5,55,.03,2.6,2.6,"f4efe4")
 for e in [-1,1]:
  for c in [-1,1]:detail(-82+e*2.2,23,55+c*2.2,.6,2.4,.6,"efe6d6")
 detail(-82,24.4,55,5.6,.5,5.6,"efe6d6")
 detail(-82,28,55,4.6,6.8,4.6,"3a5a6a","cone")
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
 for p in [Vector2(-110,-24),Vector2(-54,-24),Vector2(-110,20),Vector2(-54,20)]:
  detail(p.x,11,p.y,.5,22,.5,INK)
  detail(p.x,22.4,p.y,3.4,2,.4,INK)
  g(p.x,22.4,p.y+(.22 if p.y<0 else -.22),3.1,1.7,.02,"fff8e0")
 solid(-112,6,sz,1,8,12,"15171d")
 g(-111.45,6,sz,.02,6,10.6,"0e2a4a")
 words(Vector3(-111.4,7,sz),PI/2,"WOLVES  0","ffd23f",.03)
 words(Vector3(-111.4,5,sz),PI/2,"VISITORS  0","f4f1ea",.022)
 words(Vector3(-82,8.6,sz+22),0,"WOLVES STADIUM","f2d38a",.03)
 tower(-100,30,24,8,12,"c9a46a","brick")
 tower(-66,30,24,8,12,"c9a46a","brick")
 words(Vector3(-100,10,34.1),0,"HALL A  •  DORMS","3a3226",.018)
 tower(-60,-29,16,10,8,"3f6f8c","brick")
 words(Vector3(-51.9,6.6,-29),PI/2,"CAMPUS BOOKS  •  CAFE","f4f1ea",.016)

# Distant skyline, hills and water beyond the playable city.
func horizon():
 for k in range(-14,15):
  var h=30+(k*37+200)%60
  detail(k*12,h*.5,-152,11,h,10,["506da0","708cba","495d86"][(k+20)%3])
  for y in range(6,h,4):detail(k*12,y,-146.9,9,1.2,.2,"91b8d4")
  var h2=24+(k*29+300)%45
  detail(-152,h2*.5,k*12,10,h2,11,["506da0","708cba","495d86"][(k+21)%3])
  for y in range(6,h2,4):detail(-146.9,y,k*12,.2,1.2,9,"91b8d4")
 for k in 7:detail(-120+k*40,0,175,70,28+k%3*8,40,"6a8f6a","sphere")
 for k in 3:detail(300+k*30,4,-80+k*90,60,14,50,"6a8f6a","sphere")
