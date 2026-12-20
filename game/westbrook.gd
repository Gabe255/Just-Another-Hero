extends Node3D
## Visual shell for First Patrol. Keep traversal collisions in Block.
const INK="16223b"
const CREAM="ffebbd"
const GLASS="284770"
## West side then east side, south to north. Interiors key off these names (see interiors.gd).
const SIGNS=["ALL CITY RECORDS","RELAY  •  BIKE SHOP","NIGHT OWL BOOKS","SUNRISE CORNER STORE","HARBOR COFFEE","WESTBROOK APARTMENTS","GOOD LUCK LAUNDRY",
 "UNION PRINT","PIXEL PALACE ARCADE","LOOP ST PHARMACY","PARKSIDE MARKET","KIM'S HARDWARE","MIDNIGHT NOODLE","FLEX GYM"]
const PAINT=["f36443","16aaac","8357be","ed9b31","cb4951","3075c2","45916e"]
var pieces=[]
var train=Node3D.new()
var lights=[]
var clock=0.0
var watcher
var pigeons=[]
var papers=[]

func detail(x,y,z,w,h,d,color,kind="box",yaw=0.0):
 pieces.append([Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3(w,h,d)),Vector3(x,y,z)),Color(color),kind])

func shape(kind):
 match kind:
  "sphere":
   var crown=SphereMesh.new()
   crown.radial_segments=10
   crown.rings=6
   return crown
  "cyl","cone":
   var c=CylinderMesh.new()
   c.radial_segments=14
   c.rings=1
   c.top_radius=0.0 if kind=="cone" else .5
   c.bottom_radius=.5
   c.height=1
   return c
 return BoxMesh.new()

## One MultiMesh per primitive kind. foliage kept for older callers; kind now travels with each piece.
func batch(parent,foliage=false):
 var kinds={}
 for p in pieces:kinds.get_or_add("sphere" if foliage else p[2],[]).append(p)
 for kind in kinds:
  var list=kinds[kind]
  var node=MultiMeshInstance3D.new()
  parent.add_child(node)
  var mesh=MultiMesh.new()
  mesh.transform_format=MultiMesh.TRANSFORM_3D
  mesh.use_colors=true
  mesh.mesh=shape(kind)
  var mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.roughness=1
  mesh.mesh.material=mat
  mesh.instance_count=list.size()
  for i in list.size():
   mesh.set_instance_transform(i,list[i][0])
   mesh.set_instance_color(i,list[i][1])
  node.multimesh=mesh
 pieces.clear()

func signboard(at,yaw,caption,scale_px):
 var label=Label3D.new()
 add_child(label)
 label.position=at
 label.rotation.y=yaw
 label.pixel_size=scale_px
 label.text=caption
 label.font_size=64
 label.outline_size=8
 label.modulate=Color("ffefd0")
 label.visibility_range_end=48
 label.double_sided=false

func frontage(s,i,z,height):
 var name_id=i+(7 if s>0 else 0)
 var paint=PAINT[(i+3*int(s>0))%7]
 detail(s*12.42,1.6,z,.24,3.2,9.6,INK)
 for j in [-1,1]:
  detail(s*12.26,1.42,z+2.62*j,.15,2.14,3.33,GLASS)
  detail(s*12.16,1.98,z+2.62*j,.06,.07,3.35,CREAM)
  detail(s*12.16,1.4,z+2.62*j,.08,2.2,.08,INK)
  detail(s*12.19,1.6,z+4.62*j,.72,3.2,.45,CREAM)
  detail(s*12.22,1.25,z+.42*j,.18,2.48,.76,"466487")
  detail(s*12.09,1.1,z+.19*j,.09,.56,.055,CREAM)
 detail(s*12.07,3.22,z,1.16,.78,9.45,INK)
 signboard(Vector3(s*11.46,3.24,z),-s*PI/2,SIGNS[name_id],.011)
 for j in range(-7,8):
  detail(s*11.79,2.76,z+j*.6,1.75,.22,.599,paint if i%2 or j%2 else CREAM)
 for floor_id in range(1,int((height-.4)/3)):
  var y=3*floor_id+1.75
  for j in range(-2,3):
   var center=z+j*1.83
   detail(s*12.45,y,center,.17,2.12,1.37,INK)
   var glass=[GLASS,"486288","ffc473","203456"][(j*7+floor_id*3+i+20)%4]
   detail(s*12.34,y,center,.08,1.84,1.11,glass)
   detail(s*12.22,y-.98,center,.46,.16,1.49,CREAM)
   detail(s*12.26,y+.25,center,.1,.1,1.28,INK)
   if i%2:
    detail(s*12.26,y,center,.1,1.9,.09,INK)
  if i%3==1:
   detail(s*11.65,y-.84,z,1.8,.12,4.6,INK)
   detail(s*10.79,y+.05,z,.09,.09,4.6,INK)
   for j in range(-5,6):detail(s*10.79,y-.39,z+j*.45,.07,.97,.07,INK)
   for j in 10:detail(s*11.56,y-.84+j*.3,z+(j-5)*.36,.82,.1,.35,INK)
 detail(s*19,height-.38,z,14,.47,9.95,INK)
 detail(s*19,height-.08,z,14.34,.16,9.95,CREAM)
 detail(s*18,height+.61,z,3.4,1.22,2.6,"66738a")
 for j in 5:detail(s*16.28,height+.22+j*.18,z,.1,.09,2.3,INK)
 if i%3==0:
  for j in [-1,1]:
   detail(s*19,height+1.5,z+2*j,.22,3,.22,INK)
  detail(s*19,height+3.3,z,.4,2,5.8,paint)
  signboard(Vector3(s*18.76,height+3.3,z),-s*PI/2,"W B K",.022)

func finish(block):
 for s in [-1,1]:
  for i in range(-8,9):
   detail(s*8.58,.049,i*4,.22,.14,3.94,"b1b6c4")
  for z in [-23,-7,6,21]:
   detail(s*9,2.46,z,.13,4.92,.13,INK)
   detail(s*8.1,4.94,z,1.94,.14,.17,INK)
   detail(s*7.26,4.83,z,.84,.12,.41,CREAM)
   detail(s*9,3.44,z+.45,.07,1.79,.82,"e64a52" if s<0 else "078996")
   detail(s*9,2.91,z+.45,.09,.18,.84,CREAM)
  # A car stops with its front bumper short of the stripes.
  var stop=-3-s*4.35
  detail(s*5,.025,stop+s*2,5,.022,.18,CREAM)
  detail(s*8.76,2.1,stop,.16,4.2,.16,INK)
  detail(s*7.84,4.22,stop,2,.14,.14,INK)
  detail(s*6.98,3.68,stop,.54,1.18,.39,INK)
  for i in 3:
   var lamp=block.box(self,Vector3(s*6.98,4.04-i*.36,stop-s*.21),Vector3(.29,.26,.04),INK)
   lamp.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   lights.append(lamp)
  for z in [-25,-15,5,15,25]:
   detail(s*9.17,.27,z,1.22,.54,2.2,INK)
   detail(s*9.17,1.66,z,.26,2.81,.26,"663833")
 # Station concourse and elevated rail line.
 for s in [-1,1]:
  for i in 4:
   detail(s*(1.22+i*2.65),2.6,-30,2.2,5.2,.3,GLASS)
   detail(s*(1.22+i*2.65),3,-29.8,2.25,.12,.12,INK)
 detail(0,5.98,-29.7,21,1.9,.7,INK)
 detail(0,4.97,-29.35,21,.16,1.44,"ec7846")
 signboard(Vector3(0,6,-29.3),0,"W   /   WESTBROOK  STATION",.019)
 for i in range(-8,9):
  detail(i*1.23,8.28,-30,1.03,2.29,.28,GLASS)
 detail(0,9.52,-32,61,.8,5,INK)
 detail(0,9.55,-29.43,61,.19,.18,"ef9c32")
 for i in range(-4,5):
  for j in [-1,1]:
   var top=18+(i*13+j*7+100)%29
   detail(i*9,top*.5,-51+j*5,8.7,top,8,["506da0","708cba","495d86"][(i+j+6)%3])
   for k in range(12,top,3):
    detail(i*9,k,-46.9+j*5,7,.87,.3,"91b8d4")
 furnish(block)
 clutter()
 architecture()
 batch(self)
 for s in [-1,1]:
  for z in [-25,-15,5,15,25]:
   for j in 8:
    var a=j*2.4+z
    var width=2.24-.08*j
    detail(s*(9.17+.67*sin(a)),3.1+j*.25,z+cos(a),width,1.76,width,["0e564c","19714e","298454","58aa54"][j/2])
 batch(self,true)
 add_child(train)
 for i in range(-1,2):
  var x=i*10
  detail(x,11.52,0,9.74,2.97,2.6,"dce8ec")
  detail(x,10.42,1.32,9.74,.49,.08,"ed5644")
  detail(x,13.09,0,9.5,.22,2.3,INK)
  for j in range(-3,4):
   detail(x+j*1.3,11.98,1.33,1.05,1.15,.09,GLASS)
 batch(train)
 train.position=Vector3(-12,0,-32)
 advance(0)

func advance(dt):
 clock=fmod(clock+dt,16.0)
 animate_life(dt)
 train.position.x=wrapf(-12+clock*8,-64,64)
 var phase=2 if clock<9 else (1 if clock<11 else 0)
 for i in lights.size():
  lights[i].material_override.albedo_color=Color(["ff3425","ffce22","16ff92"][phase] if i%3==phase else "323957")
 return phase==0

const POSTERS=["NOVA COLA\nTASTE THE SPARK","LIVE @ THE DOCKS\nSAT 9PM","WESTBROOK\nNIGHT MARKET","LOST CAT\nANSWERS TO BEANS","VOLT RUNNERS\nNEW SEASON","CITYWATCH\nSEE IT. REPORT IT."]
const TAGS=["WB CREW","ZAP!","NO CAPES","HERO?","KEEP WESTBROOK WEIRD","J+K"]

func poster(at,yaw,text,color,px=.0055):
 detail(at.x,at.y,at.z,.03 if absf(sin(yaw))>.5 else .9,1.25,.9 if absf(sin(yaw))>.5 else .03,color)
 var l=Label3D.new()
 add_child(l)
 l.position=at+Vector3(cos(yaw),0,-sin(yaw)).rotated(Vector3.UP,PI/2)*0.0+Vector3(sin(yaw),0,cos(yaw))*.03
 l.rotation.y=yaw
 l.text=text
 l.pixel_size=px
 l.font_size=40
 l.outline_size=6
 l.modulate=Color(CREAM)
 l.visibility_range_end=40
 l.double_sided=false

func graffiti(at,yaw,text,color,px=.012):
 var l=Label3D.new()
 add_child(l)
 l.position=at
 l.rotation=Vector3(0,yaw,randf_range(-.12,.12))
 l.text=text
 l.pixel_size=px
 l.font_size=72
 l.outline_size=18
 l.outline_modulate=Color(INK)
 l.modulate=Color(color)
 l.visibility_range_end=55
 l.double_sided=false

## Street furniture, rooftop equipment and markings. Solid pieces go through block.box so traversal can use them.
func furnish(block):
 seed(4)
 var heights=[]
 for s in [-1,1]:
  for i in range(7):heights.append(9+(i*7+3*s+12)%17)
 for s in [-1,1]:
  var face=-s*PI/2
  # Benches against the curb, facing the shops.
  for z in [-19,10,29]:
   detail(s*9.55,.46,z,.5,.06,1.9,"8a5a3c")
   detail(s*9.3,.72,z,.08,.42,1.9,"8a5a3c")
   for e in [-1,1]:detail(s*9.5,.23,z+e*.85,.45,.46,.08,INK)
  # Bins beside lamps, hydrants, newspaper boxes at the crossing.
  for z in [-21.8,7.2,22.2]:
   detail(s*9.2,.5,z,.62,1,.62,"2e5a4a","cyl")
   detail(s*9.2,1.02,z,.66,.06,.66,INK,"cyl")
  for z in [-17.5,12.5]:
   detail(s*9.0,.32,z,.3,.64,.3,"d8323a","cyl")
   detail(s*9.0,.68,z,.22,.12,.22,"d8323a","cone")
   detail(s*9.0,.42,z,.46,.1,.12,"d8323a","cyl")
  for k in 2:
   detail(s*9.35,.55,-6.6+k*.62+(5.3 if s<0 else 0),.5,1.1,.5,["2a64c8","f0b429"][k])
   detail(s*9.35,.8,-6.6+k*.62+(5.3 if s<0 else 0),.52,.22,.04 if s<0 else .52,CREAM)
  # Parking bay lines and a manhole per lane.
  for z in [8,12,16,20]:detail(s*6.75,.024,z,1.6,.02,.1,CREAM)
  detail(s*3.6,.022,-21+s*4,.9,.02,.9,"2b3244","cyl")
  detail(s*8.4,.03,-11,.5,.02,.9,"262c3a")
  detail(s*8.4,.03,17.5,.5,.02,.9,"262c3a")
  # Sidewalk slabs.
  for z in range(-34,35,2):detail(s*10.5,.012,z,3.8,.01,.05,"9da5b6")
  for i in range(7):
   var z=i*10-30
   var h=heights[i+(7 if s>0 else 0)]
   # Rooftop: parapet on the street edge, AC units and crates you can stand on, water tower every third roof.
   for e in [-1,1]:detail(s*19,h+.35,z+e*4.82,13.6,.7,.22,"5a6278")
   detail(s*12.55,h+.35,z,.22,.7,9.6,"5a6278")
   block.box(self,Vector3(s*21.5,h+.45,z+2.6),Vector3(1.6,.9,1.2),"9aa3b5",true)
   detail(s*21.5,h+.92,z+2.6,.9,.05,.9,"2b3244","cyl")
   block.box(self,Vector3(s*15.4,h+.35,z-2.8),Vector3(1.1,.7,1.1),"8a6a45",true)
   block.box(self,Vector3(s*15.4,h+.95,z-2.8),Vector3(.8,.5,.8),"8a6a45",true)
   detail(s*23.6,h+1.6,z-3.5,.06,3.2,.06,INK)
   detail(s*23.6,h+3.1,z-3.5,.7,.04,.04,INK)
   if i%3==1:
    for lx in [-1,1]:
     for lz in [-1,1]:detail(s*20+lx*.9,h+1.1,z-1.2+lz*.9,.14,2.2,.14,INK)
    block.box(self,Vector3(s*20,h+2.25,z-1.2),Vector3(2.4,.1,2.4),"5b4632",true)
    detail(s*20,h+3.6,z-1.2,2.7,2.6,2.7,"8b5e3c","cyl")
    for r in 4:detail(s*20,h+2.6+r*.7,z-1.2,2.76,.06,2.76,"4a3426","cyl")
    detail(s*20,h+5.3,z-1.2,3,.8,3,"6b4a32","cone")
   # Skylight and roof door.
   detail(s*17.6,h+.18,z+2.8,1.6,.36,1.2,"7fb4d6")
   if i%2==0:
    graffiti(Vector3(s*12.4,4.6,z+3.9),face,TAGS[(i+int(s>0)*3)%TAGS.size()],["ff5fa2","5ff0c8","ffd24d","b07bff"][(i+int(s>0))%4],.009)
   poster(Vector3(s*12.31,1.35,z+3.92),face,POSTERS[(i*2+int(s>0))%POSTERS.size()],["f36443","3075c2","45916e","ed9b31","8357be","16aaac"][(i+int(s>0))%6])
  # Fire escape landings on every third building are solid now, with a drop ladder at street level.
  for i in range(7):
   if i%3!=1:continue
   var z=i*10-30
   var h=heights[i+(7 if s>0 else 0)]
   for floor_id in range(1,int((h-.4)/3)):
    var y=3*floor_id+1.75
    var plate=block.box(self,Vector3(s*11.65,y-.86,z),Vector3(1.8,.08,4.6),INK,true)
    plate.visible=false
   detail(s*10.9,2.2,z+2.1,.05,2.4,.5,INK)
   for r in 6:detail(s*10.9,1.2+r*.4,z+2.1,.05,.04,.5,INK)
 # Bus stop shelter on the east sidewalk with an advert panel.
 detail(10.95,1.2,18,1.2,.06,3.2,"b9e6ff")
 for e in [-1,1]:detail(11.5,1.2,18+e*1.6,.06,2.4,.06,INK)
 detail(11.5,2.45,18,1.5,.1,3.4,INK)
 detail(11.48,1.25,18,.05,2.2,3.1,"9fd7ff")
 detail(11.2,.5,18,.4,.08,2.2,"8a5a3c")
 poster(Vector3(11.44,1.3,18),PI/2,"NOVA COLA\nTASTE THE SPARK","1b9bd1",.008)
 detail(9.4,1.5,20.2,.07,3,.07,INK)
 tagline(Vector3(9.4,2.9,20.2),"BUS 14  •  HARBOR LINE")
 # Bike rack and planters on the west side.
 for k in 4:detail(-11.7,.42,27.5+k*.55,.05,.7,.5,"aeb6c7","box",PI/2)
 for z in [-12,24]:
  detail(-12,.35,z,1.1,.7,.7,"6c5a4c")
  for k in 3:detail(-12+(k-1)*.32,.85,z,.38,.38,.38,["3f8f4f","58aa54","2f7a43"][k],"sphere")
 # Lane arrows before the crossing and station graffiti.
 for s in [-1,1]:
  var zc=-3-s*9
  detail(s*4.5,.025,zc,.22,.02,2.2,CREAM)
  detail(s*4.5,.025,zc-s*1.2,.7,.02,.22,CREAM,"box",PI/4)
  detail(s*4.5,.025,zc-s*1.2,.7,.02,.22,CREAM,"box",-PI/4)
 graffiti(Vector3(-6,1.8,-29.98),0,"WESTBROOK FOREVER","ffd24d",.016)
 graffiti(Vector3(7,1.4,-29.98),0,"wb","5ff0c8",.02)

func tagline(at,text):
 var l=Label3D.new()
 add_child(l)
 l.position=at
 l.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 l.text=text
 l.pixel_size=.006
 l.font_size=40
 l.outline_size=8
 l.modulate=Color(CREAM)
 l.visibility_range_end=35

## Lived-in layer: window life, wear on the street, small-business frontage, wires, construction, pigeons and steam.
func clutter():
 var r=RandomNumberGenerator.new()
 r.seed=11
 for s in [-1,1]:
  for i in 7:
   var z=i*10-30
   var h=9+(i*7+3*s+12)%17
   for e in [-1,1]:detail(s*12.36,h*.5,z+e*4.86,.13,h,.13,"6c7486","cyl")
   for floor_id in range(1,int((h-.4)/3)):
    var y=3*floor_id+1.75
    for j in range(-2,3):
     var c=z+j*1.83
     var roll=r.randi()%10
     if roll<4:
      var cloth=["e8d6b0","c95a5a","6f9fd8","f2c230","9ad08a","f4f1ea"][r.randi()%6]
      for e in [-1,1]:detail(s*12.285,y+.05,c+e*.38,.02,1.66,.34,cloth)
     if roll==4 or roll==5:
      detail(s*12.0,y-.5,c,.5,.44,.72,"c9ced6")
      detail(s*11.74,y-.5,c,.02,.32,.56,"8d939e")
      detail(s*11.74,y-.82,c+.25,.02,.4,.03,"4a5160")
     if roll==6 and not (i%3==2 and j==0):
      detail(s*12.12,y-.8,c,.26,.2,1.1,"7a4a2e")
      for k in 4:detail(s*12.12,y-.63,c-.42+k*.28,.22,.2,.22,["e84a6f","ffd24a","58aa54","f08a3c"][(k+i)%4],"sphere")
    if i%3==2:
     detail(s*11.75,y-1.02,z,1.3,.1,2.6,"8d94a3")
     detail(s*11.12,y-.08,z,.05,.05,2.6,INK)
     for e in [-1,1]:detail(s*11.75,y-.08,z+e*1.3,1.3,.05,.05,INK)
     for k in range(-6,7):detail(s*11.12,y-.55,z+k*.21,.03,.92,.03,INK)
     detail(s*11.6,y-.7,z+.8,.36,.5,.36,"8a5a3c","cyl")
     detail(s*11.6,y-.25,z+.8,.6,.6,.6,"3f8f4f","sphere")
   if i%3==1:
    # Laundry strung under the top fire-escape landing.
    var top=3*(int((h-.4)/3)-1)+1.75
    detail(s*10.95,top-1.2,z,.02,.02,4.4,"d0d4dc")
    for k in 7:detail(s*10.95,top-1.48,z-1.8+k*.6,.03,.5+.15*(k%2),.42,["f4f1ea","d84b4b","3a7bd5","f2c230","58aa54"][(k+i)%5])
  # Parking meters along the bays, utility cabinets, mailbox.
  for zm in [9.5,13.5,17.5]:
   detail(s*9.0,.6,zm,.07,1.2,.07,"6c7486")
   detail(s*9.0,1.3,zm,.2,.32,.16,"8d939e")
   detail(s*(9.0-.09),1.34,zm,.02,.12,.1,"bde3ff")
  for zu in [-14.2,25.6]:
   detail(s*9.45,.6,zu,.5,1.2,.85,"9aa3b5")
   detail(s*9.19,.75,zu,.02,.45,.4,["f36443","3075c2"][int(s>0)])
  # Wear: cracks, puddles, oil stains.
  for k in 26:
   var x=r.randf_range(-12.2,12.2)
   detail(x,.016,r.randf_range(-34,34),.035,.004,r.randf_range(.5,1.6),"535b6d","box",r.randf_range(0,PI))
  for k in 5:
   detail(s*r.randf_range(7.6,8.3),.016,r.randf_range(-30,30),r.randf_range(.9,1.6),.004,r.randf_range(.6,1.1),"7f9cc0","cyl")
  for zo in [8.8,12.3,16,19.6]:detail(s*7.4,.017,zo+r.randf(),.9,.004,.7,"3a4050","cyl")
  # Litter near curbs and bins.
  for k in 22:
   var x=s*r.randf_range(8.9,12.2)
   var zl=r.randf_range(-33,33)
   if r.randf()<.6:detail(x,.02,zl,.16,.01,.22,["f4f1ea","f2c230","d0d4dc","ffebbd"][r.randi()%4],"box",r.randf_range(0,PI))
   else:detail(x,.065,zl,.07,.13,.07,["d84b4b","c9ced6","3a7bd5"][r.randi()%3],"cyl")
 # Mailbox and street-name signs at the crossing.
 detail(-9.3,.55,-1.6,.5,.9,.46,"2b5fb8")
 detail(-9.3,1.02,-1.6,.5,.12,.46,"1f4a94","cyl")
 detail(-9.06,.8,-1.6,.02,.08,.3,INK)
 for sx in [-1,1]:
  detail(sx*9.0,1.7,-.4,.08,3.4,.08,"6c7486")
  detail(sx*9.0,3.25,-.4,.04,.26,1.5,"1f7a4a")
  detail(sx*9.0,3.6,-.4,1.5,.26,.04,"1f7a4a")
  signboard(Vector3(sx*9.0-sx*.04,3.25,-.4),-sx*PI/2,"LOOP ST",.006)
  signboard(Vector3(sx*9.0,3.6,-.4+.04),0,"WESTBROOK AVE",.006)
 # Harbor Coffee: A-frame board and a table out front. Parkside Market: produce crates.
 for e in [-1,1]:detail(-10.9,.45,7.6+e*.16,.6,.9,.04,"2b2f3a","box")
 signboard(Vector3(-10.9,.55,7.82),0,"COLD BREW\n$3",.004)
 detail(-11.2,.72,13.2,.7,.05,.7,"e8e2d0","cyl")
 detail(-11.2,.36,13.2,.08,.72,.08,INK,"cyl")
 for e in [-1,1]:
  detail(-11.2+e*.55,.42,13.2,.36,.06,.36,"8a5a3c")
  detail(-11.2+e*.72,.68,13.2,.05,.5,.36,"8a5a3c")
 for k in 4:
  var zc=-3.2+k*.72
  detail(11.55,.32,zc,.7,.36,.62,"a8743f")
  for f in 6:detail(11.4+(f%3)*.15,.55,zc-.15+(f/3)*.3,.15,.15,.15,["f08a3c","d84b4b","9ad08a","f2c230"][k],"sphere")
 # Overhead cables, and a street-fair banner between the lamps.
 for zw in [-26,-12.5,3.5,27]:
  for k in 2:detail(0,7.6+k*.45+zw*.01,zw,24.6,.025,.025,INK)
 detail(0,6.4,-17.4,7.4,1.1,.06,"f36443")
 for e in [-1,1]:detail(e*3.7,6.9,-17.4,.03,1.1,.03,INK)
 signboard(Vector3(0,6.4,-17.36),0,"WESTBROOK STREET FAIR  •  SAT",.009)
 var back=Label3D.new()
 add_child(back)
 back.position=Vector3(0,6.4,-17.44)
 back.rotation.y=PI
 back.text="WESTBROOK STREET FAIR  •  SAT"
 back.pixel_size=.009
 back.font_size=64
 back.outline_size=8
 back.modulate=Color("ffefd0")
 back.double_sided=false
 # Scaffolding and a cone line on the east facade at z 10.
 for zp in [6.2,10,13.8]:
  for xp in [10.9,11.9]:detail(xp,4.6,zp,.07,9.2,.07,"c9ced6","cyl")
 for y in [3,6,9]:
  detail(11.4,y,10,1.2,.07,7.8,"b08a52")
  detail(10.9,y+1,10,.05,.05,7.8,"c9ced6")
 detail(10.86,5.5,10,.02,6,7.4,"3f8f6f")
 for k in 6:detail(10.35,.3,6.4+k*1.4,.34,.6,.34,"f36a2c","cone")
 for e in [-1,1]:
  detail(10.2,.55,10+e*4.3,.12,.55,1.6,"f2f2f2")
  detail(10.2,.55,10+e*4.3,.13,.16,1.62,"f36a2c")
 signboard(Vector3(10.1,.62,10+4.3),-PI/2,"SIDEWALK CLOSED",.004)
 life()

const PIGEON_HOMES=[Vector3(-9.8,0,10.5),Vector3(9.9,0,-19.4),Vector3(-10.2,0,-6)]
func life():
 var body=SphereMesh.new()
 body.radial_segments=8
 body.rings=4
 var paint=StandardMaterial3D.new()
 paint.albedo_color=Color("8a93a6")
 var dark=StandardMaterial3D.new()
 dark.albedo_color=Color("4a5266")
 var r=RandomNumberGenerator.new()
 r.seed=3
 for home in PIGEON_HOMES:
  for k in 5:
   var bird=MeshInstance3D.new()
   add_child(bird)
   bird.mesh=body
   bird.material_override=paint
   bird.scale=Vector3(.2,.17,.3)
   var head=MeshInstance3D.new()
   bird.add_child(head)
   head.mesh=body
   head.material_override=dark
   head.scale=Vector3(.55,.6,.45)
   head.position=Vector3(0,.55,.5)
   var spot=home+Vector3(r.randf_range(-1.1,1.1),.1,r.randf_range(-1.3,1.3))
   bird.position=spot
   bird.rotation.y=r.randf_range(0,TAU)
   pigeons.append({"node":bird,"head":head,"home":spot,"fly":0.0,"seed":r.randf()*10,"v":Vector3.ZERO})
 for p in [Vector3(-10.5,0.03,-10),Vector3(10.4,0.03,4)]:
  var sheet=MeshInstance3D.new()
  add_child(sheet)
  sheet.mesh=BoxMesh.new()
  sheet.mesh.size=Vector3(.28,.01,.36)
  sheet.material_override=StandardMaterial3D.new()
  sheet.material_override.albedo_color=Color("f4f1ea")
  sheet.position=p
  papers.append([sheet,p,r.randf()*5])
 for p in [Vector3(-3.6,0,-25),Vector3(3.6,0,-17)]:
  var steam=CPUParticles3D.new()
  add_child(steam)
  steam.position=p+Vector3(0,.05,0)
  steam.amount=14
  steam.lifetime=2.6
  steam.direction=Vector3.UP
  steam.spread=12
  steam.gravity=Vector3(.15,.5,0)
  steam.initial_velocity_min=.5
  steam.initial_velocity_max=.9
  steam.scale_amount_min=.6
  steam.scale_amount_max=1.4
  steam.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
  steam.emission_sphere_radius=.35
  var puff=QuadMesh.new()
  puff.size=Vector2(.7,.7)
  var mat=StandardMaterial3D.new()
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
  mat.albedo_color=Color(1,1,1,.22)
  puff.material=mat
  steam.mesh=puff
  steam.visibility_range_end=45

# Pigeons peck and shuffle, scatter when someone gets close, and drift back. Loose paper tumbles along the curb.
func animate_life(dt):
 var near=watcher.global_position if watcher and watcher.is_inside_tree() else Vector3(0,-99,0)
 for b in pigeons:
  var n=b.node
  b.seed+=dt
  if b.fly<=0 and Vector2(near.x-n.position.x,near.z-n.position.z).length()<3.2 and absf(near.y-n.position.y)<3:
   var away=(n.position-near)
   away.y=0
   b.v=away.normalized()*3.2+Vector3(0,4.5,0)
   b.fly=5.0
  if b.fly>0:
   b.fly-=dt
   n.position+=b.v*dt
   b.v.y=maxf(b.v.y-dt*.6,1.2)
   n.rotation.y=atan2(b.v.x,b.v.z)
   n.scale=Vector3(.2+.12*absf(sin(b.seed*30)),.17,.3)
   if b.fly<=0:
    n.position=b.home+Vector3(0,6,0)
    b.fly=-2.0
  elif b.fly<0:
   # Landing glide back home.
   b.fly=minf(b.fly+dt,0)
   n.position=n.position.lerp(b.home,minf(1,dt*2.2))
   n.scale=Vector3(.2,.17,.3)
  else:
   var peck=maxf(0,sin(b.seed*3.1))
   b.head.position=Vector3(0,.55-peck*.5,.5+peck*.2)
   if fmod(b.seed,4.0)<dt:
    n.rotation.y+=randf_range(-1,1)
    n.position=b.home+Vector3(sin(b.seed),0,cos(b.seed*.7))*.25
 for p in papers:
  p[2]+=dt
  var t=p[2]
  p[0].position=p[1]+Vector3(.3*sin(t*.7),.04+.12*maxf(0,sin(t*2.3)),fmod(t*.6,6.0)-3)
  p[0].rotation=Vector3(sin(t*3)*.5,t*1.4,cos(t*2.2)*.4)

const BODY=["42628e","ba6372","635b92","277989"]
const BLADES={"-1:2":["BOOKS","2f5d9a"],"-1:6":["WASH","1aa39a"],"1:2":["Rx","2f9a5a"],"1:5":["NOODLE","cb3a4a"]}
const GHOSTS=["NOVA COLA • 5¢","BENNETT & SONS\nFURNITURE","WESTBROOK\nSAVINGS BANK","HARBOR LINE\nFERRIES","LUCKY STAR\nCIGARS"]
## Facade architecture: cornices, belt courses, pilasters, lintels, shutters, brick courses, storefront bases,
## open signs, blade signs, and painted ghost signs on side walls left bare by a shorter neighbour.
func architecture():
 for s in [-1,1]:
  var hs=[]
  for i in 7:hs.append(9+(i*7+3*s+12)%17)
  for i in 7:
   var z=i*10-30
   var h=hs[i]
   var body=Color(BODY[i%4])
   var trim=body.lightened(.35).to_html(false)
   var shade=body.darkened(.3).to_html(false)
   var style=(i+int(s>0)*2)%3
   # Cornice with brackets, belt courses, corner pilasters.
   detail(s*12.32,h-.22,z,.36,.3,9.9,trim)
   detail(s*12.4,h-.48,z,.2,.16,9.9,shade)
   for k in 12:detail(s*12.34,h-.68,z-4.4+k*.8,.24,.26,.16,trim)
   for e in [-1,1]:detail(s*12.38,h*.5,z+e*4.62,.2,h,.42,trim if style!=1 else shade)
   detail(s*12.3,3.05,z,.3,.24,9.9,trim)
   for floor_id in range(1,int((h-.4)/3)):
    var y=3*floor_id+1.75
    if floor_id>1:detail(s*12.4,y-1.45,z,.14,.12,9.3,shade)
    for j in range(-2,3):
     var c=z+j*1.83
     detail(s*12.3,y+1.1,c,.22,.16,1.5,trim)
     if style==0:detail(s*12.26,y+1.1,c,.24,.24,.22,trim)
     if style==2 and (j+floor_id)%2==0:
      for e in [-1,1]:detail(s*12.38,y,c+e*.78,.08,1.9,.34,["2f5d4a","7a3a2e","2f3f6a"][i%3])
   if i%4==1:
    for y in range(4,int(h*2.5)):detail(s*12.49,y*.4,z,.02,.035,9.4,shade)
   # Storefront base, door hardware, transom and an OPEN sign in some windows.
   for j in [-1,1]:detail(s*12.24,.18,z+2.62*j,.22,.36,3.4,"2a2f45")
   detail(s*12.08,1.2,z+.2,.06,.06,.18,"d8b050")
   detail(s*12.2,2.66,z,.12,.3,.86,"ffe6a8")
   if (i+int(s>0))%2==0:
    var open=Label3D.new()
    add_child(open)
    open.position=Vector3(s*12.16,2.0,z+2.6)
    open.rotation.y=-s*PI/2
    open.text="OPEN"
    open.pixel_size=.006
    open.font_size=48
    open.modulate=Color("ff5fa2")
    open.outline_size=10
    open.outline_modulate=Color("3a0a22")
    open.shaded=false
    open.visibility_range_end=40
   # Blade sign projecting over the sidewalk.
   var key="%d:%d"%[s,i]
   if BLADES.has(key):
    var bz=z-3.9
    detail(s*11.7,6.4,bz,1.5,.08,.08,INK)
    detail(s*11.2,5.2,bz,.95,3.1,.14,BLADES[key][1])
    detail(s*11.2,5.2,bz,1.05,3.2,.1,CREAM)
    for e in [-1,1]:
     var l=Label3D.new()
     add_child(l)
     l.position=Vector3(s*11.2,5.2,bz+e*.08)
     l.rotation.y=0.0 if e>0 else PI
     var word=BLADES[key][0]
     l.text=""
     for ch in word.length():l.text+=word[ch]+("\n" if ch<word.length()-1 else "")
     l.pixel_size=.011 if BLADES[key][0].length()>3 else .016
     l.font_size=48
     l.line_spacing=-8
     l.modulate=Color("fff1c4")
     l.outline_size=10
     l.outline_modulate=Color(BLADES[key][1]).darkened(.5)
     l.shaded=false
     l.visibility_range_end=55
   # Exposed side walls above a shorter neighbour: a fading painted ad, or a few small windows.
   for e in [-1,1]:
    var n=i+e
    var low=hs[n] if n>=0 and n<7 else 0.0
    if n<0 or n>6 or h-low<4:continue
    var wz=z+e*4.92
    var mid=(h+low)*.5
    if (i+n+int(s>0))%2==0:
     detail(s*19,mid,wz,10,h-low-1.6,.02,["d8c9a0","b84a3c","2f4a6a"][i%3])
     var ad=Label3D.new()
     add_child(ad)
     ad.position=Vector3(s*19,mid,wz+e*.02)
     ad.rotation.y=0.0 if e>0 else PI
     ad.text=GHOSTS[(i*3+int(s>0))%GHOSTS.size()]
     ad.pixel_size=.02
     ad.font_size=64
     ad.modulate=Color("fff4dc",.85)
     ad.outline_size=0
     ad.double_sided=false
     ad.visibility_range_end=90
    else:
     for y in range(int(low)+2,int(h)-1,3):
      for k in 3:detail(s*(15.5+k*3.2),y,wz,1,1.4,.06,GLASS)
