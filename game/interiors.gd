extends Node3D
## Enterable interiors, built on demand far from the street and freed on exit.
## Each place: street door, room size, furniture, staff/customers, interaction spots.
const NPC=preload("res://npc.gd")
const ORIGIN=Vector3(0,0,400)
# id: [title, street door, outward x sign, room half size (x,z)]
const PLACES={
 "market":["PARKSIDE MARKET",Vector3(12.5,0,0),1,Vector2(9,6.5)],
 "coffee":["HARBOR COFFEE",Vector3(-12.5,0,10),-1,Vector2(7.5,5.5)],
 "apartment":["WESTBROOK APARTMENTS  •  4B",Vector3(-12.5,0,20),-1,Vector2(9,7)],
 "corner":["SUNRISE CORNER STORE",Vector3(-12.5,0,0),-1,Vector2(6,4.5)],
}
var block
var place=""
var spots=[]
var people=[]
var cashier

func door_point(id):
 var p=PLACES[id]
 return p[1]-Vector3(p[2]*.95,0,0)

func entry():
 return ORIGIN+Vector3(0,0.05,PLACES[place][3].y-1.4)

func open(id,hero):
 close()
 place=id
 position=ORIGIN
 var half=PLACES[id][3]
 room(half,id)
 call(id)
 dress(id,half)
 hero.position=entry()
 hero.velocity=Vector3.ZERO
 hero.pivot.rotation=Vector3(-.3,0,0)
 hero.visual.rotation.y=PI
 hero.collision_mask=3
 hero.bounds=ORIGIN
 hero.arm.spring_length=3.7
 hero.reset_physics_interpolation()

func close():
 for c in get_children():c.queue_free()
 spots.clear()
 people.clear()
 cashier=null
 place=""

func leave(hero):
 var door=door_point(place)
 close()
 hero.position=door+Vector3(-PLACES_side(door)*.9,0.05,0)
 hero.velocity=Vector3.ZERO
 hero.collision_mask=1
 hero.bounds=Vector3.ZERO
 hero.arm.spring_length=4.35
 hero.pivot.rotation=Vector3(-.19,PI/2*PLACES_side(door),0)
 hero.reset_physics_interpolation()

func PLACES_side(door):
 return sign(door.x)

func b(p,size,color,solid=false):
 return block.box(self,p,size,color,solid)

func cyl(p,r,h,color,top=-1.0):
 var n=MeshInstance3D.new()
 n.mesh=CylinderMesh.new()
 n.mesh.top_radius=r if top<0 else top
 n.mesh.bottom_radius=r
 n.mesh.height=h
 n.mesh.radial_segments=14
 n.material_override=StandardMaterial3D.new()
 n.material_override.albedo_color=Color(color)
 add_child(n)
 n.position=p
 return n

func glow(p,size,color,energy=1.4):
 var n=b(p,size,color)
 n.material_override.emission_enabled=true
 n.material_override.emission=Color(color)
 n.material_override.emission_energy_multiplier=energy
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return n

func lamp(p,color="ffe2b8",energy=1.6,reach=8.0):
 var l=OmniLight3D.new()
 add_child(l)
 l.position=p
 l.light_color=Color(color)
 l.light_energy=energy*.8
 l.shadow_enabled=false
 l.omni_range=reach
 cyl(p+Vector3(0,.22,0),.22,.18,"2a2f45",.05)
 glow(p+Vector3(0,.1,0),Vector3(.3,.05,.3),color,2.0)

func text(p,yaw,words,color="ffffff",px=.006,size=48):
 var l=Label3D.new()
 add_child(l)
 l.position=p
 l.rotation.y=yaw
 l.text=words
 l.modulate=Color(color)
 l.pixel_size=px
 l.font_size=size
 l.outline_size=10
 l.outline_modulate=Color("101632")
 return l

func poster(p,yaw,words,paper,ink="101632"):
 var w=Vector3(.04,1.1,.8) if absf(sin(yaw))>.5 else Vector3(.8,1.1,.04)
 b(p,w,paper)
 var l=text(p+Vector3(sin(yaw),0,cos(yaw))*.03,yaw,words,ink,.0042,40)
 l.outline_size=0
 l.width=150
 l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func spot(id,p,r,words):
 spots.append({"id":id,"p":ORIGIN+p,"r":r,"text":words})

func person(seed_id,name_id,p,state,focus,look=-1):
 var n=NPC.new()
 add_child(n)
 n.setup(seed_id,name_id,look)
 n.position=p
 n.state=state
 n.timer=1e9
 n.focus=ORIGIN+focus
 n.rotation.y=atan2(focus.x-p.x,focus.z-p.z)
 people.append(n)
 return n

func room(half,id):
 var floor_color={"market":"d9d4c4","coffee":"8a5a3c","apartment":"b8875a","corner":"cfc8b2"}[id]
 var wall={"market":"cfe0e6","coffee":"2f4a46","apartment":"d9c2a0","corner":"e8d29a"}[id]
 b(Vector3(0,-.25,0),Vector3(half.x*2+1,.5,half.y*2+1),floor_color,true)
 # Floor seams / planks.
 for i in range(int(-half.x),int(half.x)+1):
  b(Vector3(i,.003,0),Vector3(.02,.006,half.y*2),Color(floor_color).darkened(.12).to_html())
 for s in [-1,1]:
  b(Vector3(s*(half.x+.15),1.75,0),Vector3(.3,3.5,half.y*2+.6),wall,true)
  b(Vector3(s*(half.x-.02),.08,0),Vector3(.04,.16,half.y*2),"3a3226")
 b(Vector3(0,1.75,-half.y-.15),Vector3(half.x*2+.6,3.5,.3),wall,true)
 b(Vector3(0,.08,-half.y+.02),Vector3(half.x*2,.16,.04),"3a3226")
 # Front wall with the door and street windows.
 for s in [-1,1]:
  b(Vector3(s*(half.x+1.1)/2,1.75,half.y+.15),Vector3(half.x-1.1,3.5,.3),wall,true)
  glow(Vector3(s*(half.x+1.1)/2,1.7,half.y),Vector3(half.x-2.2,1.5,.05),"9fd8ff",.55)
 b(Vector3(0,3.1,half.y+.15),Vector3(2.2,.8,.3),wall,true)
 glow(Vector3(0,1.2,half.y+.05),Vector3(1.6,2.3,.05),"cfeaff",.35)
 text(Vector3(0,2.65,half.y-.02),PI,"EXIT","63ff9b",.006,40)
 spot("exit",Vector3(0,0,half.y-.6),1.3,"Leave")
 # Ceiling: faces down so the camera above it can see in; collides only with the hero (layer 2).
 var top=MeshInstance3D.new()
 top.mesh=QuadMesh.new()
 top.mesh.size=Vector2(half.x*2,half.y*2)
 top.rotation.x=PI/2
 top.position.y=3.5
 top.material_override=StandardMaterial3D.new()
 top.material_override.albedo_color=Color(wall).lightened(.2)
 add_child(top)
 # The quad is one-sided, so a shadow-only slab keeps the sun out of the room.
 var roof=b(Vector3(0,3.75,0),Vector3(half.x*2+1,.3,half.y*2+1),"000000")
 roof.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
 var lid=StaticBody3D.new()
 lid.collision_layer=2
 lid.collision_mask=0
 add_child(lid)
 var shape=CollisionShape3D.new()
 shape.shape=BoxShape3D.new()
 shape.shape.size=Vector3(half.x*2,.4,half.y*2)
 shape.position.y=3.7
 lid.add_child(shape)

func shelf(x,z,length,yaw=0.0):
 var r=RandomNumberGenerator.new()
 r.seed=int(x*31+z*7)
 var along=Vector3(cos(yaw),0,-sin(yaw))
 b(Vector3(x,.9,z),Vector3(length,1.8,.7) if yaw==0 else Vector3(.7,1.8,length),"5e6a80",true)
 for level in 3:
  var y=.35+level*.55
  b(Vector3(x,y-.12,z),Vector3(length+.04,.04,.78) if yaw==0 else Vector3(.78,.04,length+.04),"c7ced8")
  var t=-length/2+.15
  while t<length/2-.15:
   var w=r.randf_range(.14,.3)
   var h=r.randf_range(.18,.38)
   var c=["e0523f","f2b33d","3fa36b","3f6fd0","f2f0e6","a04fc0","ef7b45"][r.randi()%7]
   for side in [-1,1]:
    var off=Vector3(0,0,side*.22) if yaw==0 else Vector3(side*.22,0,0)
    b(Vector3(x,y-.1+h/2,z)+along*(t+w/2)+off,Vector3(w*.9,h,.22) if yaw==0 else Vector3(.22,h,w*.9),c)
   t+=w

func market():
 var h=PLACES.market[3]
 for z in [-2.5,1.0]:
  shelf(-3,z,6)
 shelf(3.5,-2.5,5)
 # Fridges along the back wall.
 for i in 6:
  var x=-7.5+i*2.6
  b(Vector3(x,1.15,-h.y+.45),Vector3(2.4,2.3,.8),"cfd6de",true)
  glow(Vector3(x,1.2,-h.y+.86),Vector3(2.1,1.9,.04),"bfe8ff",.5)
  for row in 4:
   for k in 6:
    b(Vector3(x-.85+k*.34,.5+row*.45,-h.y+.75),Vector3(.12,.3,.12),["e0523f","3fa36b","f2b33d","3f6fd0"][(k+row+i)%4])
 text(Vector3(0,2.85,-h.y+.06),0,"COLD DRINKS","3f6fd0",.008)
 # Produce stand with fruit.
 b(Vector3(5.5,.45,2.4),Vector3(3,.9,1.6),"8a5a3c",true)
 for i in 18:
  var ball=MeshInstance3D.new()
  ball.mesh=SphereMesh.new()
  ball.mesh.radius=.13
  ball.mesh.height=.26
  ball.material_override=StandardMaterial3D.new()
  ball.material_override.albedo_color=Color(["e0523f","f2b33d","8fc93a"][i/6])
  add_child(ball)
  ball.position=Vector3(4.3+(i%6)*.45,1.0,1.95+(i/6)*.42)
 text(Vector3(5.5,1.45,3.25),PI,"FRESH • LOCAL","2f7a3a",.005)
 # Checkout by the door.
 b(Vector3(-5.5,.55,4.2),Vector3(3.2,1.1,1.1),"3a5a8c",true)
 b(Vector3(-5.5,1.12,4.2),Vector3(3.3,.06,1.2),"d9dde2")
 b(Vector3(-6.3,1.35,4.2),Vector3(.5,.4,.4),"22273a")
 glow(Vector3(-6.3,1.45,4.41),Vector3(.36,.2,.02),"63ff9b",1.2)
 b(Vector3(-4.6,1.25,4.2),Vector3(.8,.2,.6),"f2b33d")
 cashier=person(301,"Rosa",Vector3(-5.5,0,3.2),"wait",Vector3(-5.5,0,6))
 person(302,"Shopper",Vector3(-.8,0,-.7),"wait",Vector3(-3,0,-.7))
 person(303,"Shopper",Vector3(3.5,0,-1.3),"phone",Vector3(3.5,0,-2.5))
 poster(Vector3(h.x-.01,1.9,-2),-PI/2,"NOVA COLA\n2 FOR $3","f2b33d")
 poster(Vector3(-h.x+.01,1.9,-2),PI/2,"PARKSIDE\nFRESH DEALS","8fc93a")
 text(Vector3(0,3.1,h.y-.2),PI,"PARKSIDE MARKET","ffffff",.009)
 for p in [Vector3(-4,3.3,-2),Vector3(3,3.3,-2),Vector3(-4,3.3,3),Vector3(3,3.3,3)]:lamp(p,"fff1dc",1.1,9)
 spot("shop",Vector3(-5.5,0,5.6),1.6,"Shop   /   Check out with Rosa")

func coffee():
 var h=PLACES.coffee[3]
 b(Vector3(0,.55,-3.4),Vector3(7,1.1,1.1),"b06a3c",true)
 b(Vector3(0,1.12,-3.4),Vector3(7.1,.06,1.2),"efe6d6")
 b(Vector3(-2.2,1.5,-3.6),Vector3(1.2,.7,.6),"aeb8c2")
 cyl(Vector3(-2.5,1.95,-3.6),.08,.25,"2a2f45")
 glow(Vector3(1.4,1.42,-3.1),Vector3(1.8,.5,.5),"ffe9c4",.5)
 for i in 5:cyl(Vector3(.7+i*.33,1.3,-3.1),.1,.1,["d98c4a","f2d38a","a0522d"][i%3])
 b(Vector3(0,2.3,-h.y+.08),Vector3(4.6,1.5,.06),"1a1f22")
 text(Vector3(0,2.6,-h.y+.13),0,"HARBOR COFFEE","f2d38a",.007)
 text(Vector3(0,2.05,-h.y+.13),0,"DRIP 2   LATTE 4   HARBOR FOG 5   CROISSANT 3","efe6d6",.004)
 for t in [Vector3(-4.5,0,1),Vector3(-1.5,0,1.6),Vector3(2,0,1),Vector3(4.8,0,2.6)]:
  cyl(t+Vector3(0,.74,0),.55,.06,"efe6d6")
  cyl(t+Vector3(0,.37,0),.06,.74,"2a2f45")
  for s in [-1,1]:
   b(t+Vector3(s*.9,.45,0),Vector3(.45,.06,.45),"6b4430",true)
   b(t+Vector3(s*1.12,.8,0),Vector3(.06,.7,.45),"6b4430")
 person(311,"Theo",Vector3(0,0,-4.2),"wait",Vector3(0,0,0))
 person(312,"Regular",Vector3(-5.4,0,1),"sit",Vector3(-4.5,0,1))
 person(313,"Regular",Vector3(2.9,0,1),"sit",Vector3(2,0,1))
 person(314,"Regular",Vector3(3.9,0,2.6),"phone",Vector3(4.8,0,2.6))
 for p in [Vector3(-h.x+.5,0,-h.y+.5),Vector3(h.x-.5,0,-h.y+.5)]:
  cyl(p+Vector3(0,.3,0),.3,.6,"c46a3c",.36)
  var leaf=MeshInstance3D.new()
  leaf.mesh=SphereMesh.new()
  leaf.mesh.radius=.5
  leaf.mesh.height=1.1
  leaf.material_override=StandardMaterial3D.new()
  leaf.material_override.albedo_color=Color("3f8f4f")
  add_child(leaf)
  leaf.position=p+Vector3(0,1.1,0)
 poster(Vector3(-h.x+.01,1.8,0),PI/2,"OPEN MIC\nTHURSDAYS","efe6d6")
 poster(Vector3(h.x-.01,1.8,-1),-PI/2,"LOST CAT\nBEANS","f2d38a")
 for p in [Vector3(-3,3.1,1),Vector3(0,3.1,-2),Vector3(3,3.1,1.5)]:lamp(p,"ffcf8a",1.3,7.5)
 spot("order",Vector3(0,0,-2.2),1.6,"Order   /   Talk to Theo")
 spot("sit",Vector3(-1.5,0,2.5),1.2,"Sit and listen")

func apartment():
 var h=PLACES.apartment[3]
 # Interior walls: bedrooms at the back, doorway gaps.
 for seg in [[-6.5,5],[-1.2,1.6],[1.2,1.6],[6.5,5]]:
  b(Vector3(seg[0],1.75,-1.5),Vector3(seg[1],3.5,.2),"e7dcc8",true)
 b(Vector3(0,1.75,-4.4),Vector3(.2,3.5,5.8),"e7dcc8",true)
 text(Vector3(-3,2.9,-1.38),PI,"MY ROOM","3a3226",.004)
 text(Vector3(3,2.9,-1.38),PI,"JORDAN • KNOCK","3a3226",.004)
 # Living room.
 b(Vector3(1.5,.04,2.4),Vector3(4,.02,2.6),"c94f4f")
 b(Vector3(1.5,.4,4.6),Vector3(3.6,.5,1),"3f6f8c",true)
 b(Vector3(1.5,.85,5.05),Vector3(3.6,.7,.3),"3f6f8c")
 for s in [-1,1]:b(Vector3(1.5+s*1.75,.6,4.6),Vector3(.3,.6,1),"345c74")
 b(Vector3(1.5,.3,2.6),Vector3(1.6,.4,.8),"8a5a3c",true)
 b(Vector3(1.5,.53,2.6),Vector3(.5,.06,.3),"22273a")
 b(Vector3(1.5,.4,-.6),Vector3(3,.8,.6),"2a2f45",true)
 b(Vector3(1.5,1.55,-.75),Vector3(2.8,1.5,.08),"111318")
 var screen=glow(Vector3(1.5,1.55,-.7),Vector3(2.6,1.35,.02),"4fa3ff",.8)
 screen.set_meta("tv",true)
 b(Vector3(.6,.85,-.6),Vector3(.5,.1,.35),"e9eef2")
 glow(Vector3(.6,.91,-.43),Vector3(.3,.02,.01),"63ff9b",1.5)
 poster(Vector3(h.x-.01,1.9,3),-PI/2,"ROCKET DERBY 3\nNOW ON DISC","ef7b45")
 poster(Vector3(h.x-.01,1.9,.8),-PI/2,"THE STATIC KINGS\nLIVE AT THE DOCKS","5b6cc9","ffffff")
 for i in 4:b(Vector3(h.x-.3,.45+i*.5,5.5),Vector3(.5,.06,1.5),"8a5a3c")
 for i in 9:b(Vector3(h.x-.3,.62+(i%3)*.5,5.0+(i/3)*.4),Vector3(.3,.3,.08),["c94f4f","3f8f6f","f2b33d"][i%3])
 # Kitchen.
 b(Vector3(-7.3,.5,3),Vector3(1.2,1,6),"e9eef2",true)
 b(Vector3(-7.3,1.02,3),Vector3(1.25,.06,6),"5a5048")
 b(Vector3(-7.4,1.05,5.5),Vector3(1.2,1.9,.9),"d9dde2",true)
 cyl(Vector3(-7.2,1.08,1.2),.16,.04,"22273a")
 cyl(Vector3(-7.2,1.08,1.7),.16,.04,"22273a")
 b(Vector3(-7.25,1.05,3.2),Vector3(.7,.04,.5),"9aa4b0")
 b(Vector3(-4.2,.38,3),Vector3(1.4,.06,1),"8a5a3c",true)
 for s in [-1,1]:b(Vector3(-4.2+s*1.0,.25,3),Vector3(.4,.5,.4),"6b4430")
 text(Vector3(-7.95,2.4,5.5),PI/2,"JORDAN'S\nLEFTOVERS\nDO NOT TOUCH","c94f4f",.004)
 # My room: bed, desk, closet.
 b(Vector3(-7,.3,-5),Vector3(2.4,.5,3.4),"2c2f3a",true)
 b(Vector3(-7,.58,-5.3),Vector3(2.3,.08,2.6),"5b6cc9")
 b(Vector3(-7,.65,-6.4),Vector3(1.2,.15,.5),"e9eef2")
 b(Vector3(-3,.75,-6.6),Vector3(2,.06,.8),"8a5a3c",true)
 glow(Vector3(-3,1.0,-6.6),Vector3(.6,.38,.03),"bfe8ff",.8)
 b(Vector3(-1.2,1.2,-4),Vector3(.6,2.4,2),"6b4430",true)
 glow(Vector3(-1.52,1.2,-4),Vector3(.02,.6,.14),"55edff",.6)
 poster(Vector3(-h.x+.01,1.9,-3.2),PI/2,"COMET CLUB\nWORLD TOUR","1c1c22","f2d38a")
 poster(Vector3(-4.5,1.9,-h.y+.01),0,"WESTBROOK\nHAWKS","c94f4f","ffffff")
 # Jordan's room.
 b(Vector3(7,.3,-5),Vector3(2.4,.5,3.4),"2c2f3a",true)
 b(Vector3(7,.58,-5.3),Vector3(2.3,.08,2.6),"e8742f")
 b(Vector3(3,.75,-6.6),Vector3(2,.06,.8),"2a2f45",true)
 glow(Vector3(3,1.0,-6.6),Vector3(.6,.38,.03),"ffcf8a",.8)
 b(Vector3(4.6,.5,-3),Vector3(.6,1,.5),"22273a",true)
 var body=cyl(Vector3(5.2,.55,-2.3),.32,.12,"c46a3c")
 body.rotation.x=PI/2
 b(Vector3(5.2,1.15,-2.3),Vector3(.08,.9,.06),"3a3226")
 for i in 6:b(Vector3(8.5,.3+i*.32,-2.4),Vector3(.5,.08,1.2),"e9eef2")
 poster(Vector3(h.x-.01,1.9,-5),-PI/2,"J-ROD BEAT TAPE\nVOL. 2","1c1c22","ef7b45")
 poster(Vector3(5,1.9,-h.y+.01),0,"VOLT RUNNERS\nNEW SEASON","3f8f6f","ffffff")
 for p in [Vector3(1.5,3.1,2.5),Vector3(-5.5,3.1,3),Vector3(-4.5,3.1,-4.5),Vector3(4.5,3.1,-4.5)]:lamp(p,"ffd9a8",1.2,7)
 spot("closet",Vector3(-2.2,0,-4),1.3,"Change   /   Private closet")
 spot("bed",Vector3(-5.5,0,-4.6),1.4,"Sleep   /   Save the day")
 spot("tv",Vector3(1.5,0,1.4),1.3,"Watch   /   Westbrook News")
 spot("fridge",Vector3(-6.4,0,5.3),1.2,"Grab a snack")

func corner():
 var h=PLACES.corner[3]
 shelf(-1.5,-1,4)
 shelf(2.5,-1,3)
 b(Vector3(-3.5,.55,2.6),Vector3(2.4,1.1,1),"c94f4f",true)
 b(Vector3(-3.5,1.12,2.6),Vector3(2.5,.06,1.1),"d9dde2")
 for i in 3:
  b(Vector3(-5+i*2,1.1,-h.y+.45),Vector3(1.8,2.2,.8),"cfd6de",true)
  glow(Vector3(-5+i*2,1.15,-h.y+.86),Vector3(1.6,1.8,.04),"bfe8ff",.5)
 text(Vector3(0,3,h.y-.2),PI,"SUNRISE CORNER STORE","ffce22",.008)
 cashier=person(321,"Mr. Okafor",Vector3(-3.5,0,1.7),"wait",Vector3(-3.5,0,4))
 for p in [Vector3(-2,3.1,0),Vector3(2.5,3.1,0)]:lamp(p,"fff1dc",1.1,8)
 spot("shop",Vector3(-3.5,0,3.8),1.5,"Shop   /   Mr. Okafor's counter")

# Second pass of small things, batched into two MultiMeshes per primitive (lit and glowing).
var kit
var lit
func d(x,y,z,w,h,dd,color,kind="box",yaw=0.0):kit.detail(x,y,z,w,h,dd,color,kind,yaw)
func g(x,y,z,w,h,dd,color,kind="box",yaw=0.0):lit.detail(x,y,z,w,h,dd,color,kind,yaw)

func dress(id,half):
 kit=preload("res://westbrook.gd").new()
 lit=preload("res://westbrook.gd").new()
 var r=RandomNumberGenerator.new()
 r.seed=id.hash()
 var hx=half.x
 var hy=half.y
 var trim="f4efe4" if id!="coffee" else "1f302d"
 # Crown molding, window frames, door frame, switches, smoke detector, vents.
 for s in [-1,1]:
  d(s*(hx-.05),3.42,0,.1,.16,hy*2,trim)
  var wx=s*(hx+1.1)/2
  var ww=hx-2.2
  for y in [.93,2.47]:d(wx,y,hy-.06,ww+.12,.08,.1,trim)
  for k in [-1,0,1]:d(wx+k*ww*.5,1.7,hy-.06,.08,1.6,.1,trim)
  d(wx,.86,hy-.2,ww+.2,.06,.3,trim)
 d(0,3.42,-hy+.05,hx*2,.16,.1,trim)
 for k in [-1,1]:d(k*.85,1.2,hy-.06,.1,2.4,.12,trim)
 d(0,2.42,hy-.06,1.8,.1,.12,trim)
 d(1.2,1.25,hy-.17,.08,.12,.02,"e8e2d0")
 d(0,3.47,0,.25,.05,.25,"f4f6f8","cyl")
 for k in 2:d(-hx*.5+k*hx,3.48,-hy*.5,.6,.02,.3,"c9ced6")
 call("dress_"+id,hx,hy,r)
 kit.batch(self)
 var before=get_child_count()
 lit.batch(self)
 for i in range(before,get_child_count()):
  var m=get_child(i).multimesh.mesh.material
  m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 kit.free()
 lit.free()

func price_strips(x,z,length,yaw=0.0):
 for level in 3:
  var y=.27+level*.55
  for side in [-1,1]:
   if yaw==0:d(x,y,z+side*.4,length,.05,.012,"f2e04a")
   else:d(x+side*.4,y,z,.012,.05,length,"f2e04a")

func hanging_sign(p,words,color,yaw=0.0):
 for e in [-1,1]:d(p.x+cos(yaw)*e*.8,p.y+.45,p.z-sin(yaw)*e*.8,.02,.7,.02,"6c7486")
 d(p.x,p.y,p.z,1.9 if yaw==0 else .06,.42,.06 if yaw==0 else 1.9,color)
 for e in [-1,1]:
  var l=text(p+Vector3(sin(yaw),0,cos(yaw))*e*.04,yaw+(0.0 if e>0 else PI),words,"ffffff",.0042,40)
  l.outline_size=4

func dress_market(hx,hy,r):
 price_strips(-3,-2.5,6)
 price_strips(-3,1,6)
 price_strips(3.5,-2.5,5)
 hanging_sign(Vector3(-3,2.75,-.75),"AISLE 1  •  SNACKS & SODA","c94f4f")
 hanging_sign(Vector3(3.5,2.75,-.75),"AISLE 2  •  PANTRY","3f6fd0")
 hanging_sign(Vector3(-3,2.75,2.6),"AISLE 3  •  HOUSEHOLD","3fa36b")
 for lx in [-5,0,5]:
  for lz in [-4,-.75,2.6]:
   d(lx,3.46,lz,2.4,.06,.32,"c9ced6")
   g(lx,3.42,lz,2.2,.02,.2,"f4fbff")
 # Endcap pyramid of soda cases, basket stack, wet floor sign, door mat.
 for row in 3:
  for k in 3-row:d(.45,.16+row*.3,-2.5-.35+k*.36+row*.18,.4,.28,.34,["c94f4f","3f6fd0","f2b33d"][row])
 for k in 5:d(-1.9,.12+k*.07,5.5,.55,.14,.4,"d84b4b")
 d(-1.9,.6,5.5,.04,.25,.42,"c9ced6")
 for e in [-1,1]:d(1.4,.32,3.2+e*.12,.42,.64,.03,"f2d230","box",e*.25)
 text(Vector3(1.4,.36,3.34),0,"CAUTION\nWET FLOOR","1a1a1a",.0028,40).outline_size=0
 d(0,.01,5.7,1.6,.01,.9,"4a3a2e")
 # Chest freezer, checkout extras, mirror, camera, clock, staff TV.
 b(Vector3(3.2,.45,4.9),Vector3(2.2,.9,1),"e9eef2",true)
 g(3.2,.91,4.9,2,.02,.8,"bfe8ff")
 for k in 8:d(2.4+k*.23,.93,4.75+(k%2)*.3,.18,.04,.22,["e84a6f","f2b33d","8fd8ff"][k%3])
 text(Vector3(3.2,.6,4.38),PI,"ICE CREAM","3f6fd0",.004)
 for k in 12:d(-6.9+(k%4)*.14,.75+(k/4)*.2,4.76,.12,.16,.06,["e84a6f","63ff9b","f2b33d","8357be"][k%4])
 d(-6.9,.72,4.78,.62,.66,.04,"6c7486")
 d(-4.3,1.2,4.2,.25,.12,.25,"c9ced6","cyl")
 g(-6.3,1.2,4.42,.2,.12,.02,"63ff9b")
 d(-5.5,2.55,hy-1.6,.9,.55,.08,"15171d")
 g(-5.5,2.55,hy-1.65,.8,.45,.01,"4f7fd5")
 d(hx-.25,3.0,-hy+.25,.4,.4,.2,"c9ced6","sphere")
 d(-hx+.2,3.2,hy-.4,.18,.18,.18,"15171d","sphere")
 g(hx-.02,2.8,2.8,.02,.42,.42,"f4f6f8")
 text(Vector3(hx-.04,2.8,2.8),-PI/2,"3:00","15171d",.004).outline_size=0
 poster(Vector3(-hx+.01,1.9,2.4),PI/2,"WE ♥\nWESTBROOK","ffffff","c94f4f")

func dress_coffee(hx,hy,r):
 # Espresso machine, grinder, cups, tablet register, tip jar, pastries.
 for k in 2:
  d(-2.55+k*.7,1.32,-3.26,.14,.12,.14,"c9ced6","cyl")
  d(-2.55+k*.7,1.24,-3.12,.06,.04,.3,"15171d")
 d(-1.62,1.5,-3.3,.03,.4,.03,"c9ced6")
 for k in 5:d(-2.6+k*.24,1.9,-3.6,.12,.12,.12,"f4f1ea","cyl")
 d(-3.3,1.45,-3.6,.36,.6,.36,"2a2f45")
 d(-3.3,1.92,-3.6,.32,.34,.32,"6b4430","cone")
 for k in 3:
  for j in 4:d(2.7+k*.22,1.2+j*.1,-3.6,.16,.1,.16,"f4f1ea","cyl")
 g(-.6,1.26,-3.05,.32,.22,.02,"8fd8ff")
 d(.3,1.25,-2.95,.18,.24,.18,"cfeaff","cyl")
 text(Vector3(.3,1.25,-2.84),0,"TIPS","3a2a20",.0025).outline_size=0
 for k in 10:d(.75+(k%5)*.3,1.33+(k/5)*.16,-2.84,.18,.08,.1,"d9a05b","sphere")
 # Back bar shelves: beans, mugs, a plant. Brick on the back wall.
 for y in range(1,14):d(0,y*.25,-hy+.02,hx*2,.025,.01,"25403c")
 for sx in [-1,1]:
  for y in [1.6,2.2]:
   d(sx*4.6,y,-hy+.2,2.4,.05,.35,"6b4430")
   for k in 5:
    if (k+int(y*10))%3==0:d(sx*4.6-.9+k*.45,y+.12,-hy+.2,.14,.2,.14,["c94f4f","f2d38a","3f8f6f"][k%3],"cyl")
    else:d(sx*4.6-.9+k*.45,y+.16,-hy+.2,.24,.3,.14,"c9a46a")
 d(4.2,2.55,-hy+.2,.3,.3,.3,"3f8f4f","sphere")
 for p in [Vector3(-3,3.1,1),Vector3(0,3.1,-2),Vector3(3,3.1,1.5)]:d(p.x,3.36,p.z,.02,.3,.02,"15171d")
 # Window bar with stools, table clutter, a bookshelf, the wifi joke.
 for sx in [-1,1]:
  d(sx*4.3,1.05,hy-.45,5,.06,.45,"8a5a3c")
  for k in 5:
   var x=sx*4.3-2+k
   d(x,.72,hy-.85,.36,.06,.36,"2a2f45","cyl")
   d(x,.36,hy-.85,.05,.72,.05,"15171d","cyl")
 for t in [Vector3(-4.5,0,1),Vector3(-1.5,0,1.6),Vector3(2,0,1),Vector3(4.8,0,2.6)]:
  d(t.x+.15,.82,t.z,.1,.1,.1,"f4f1ea","cyl")
  d(t.x-.2,.78,t.z+.1,.22,.02,.22,"f4f1ea","cyl")
 d(-1.6,.8,1.55,.36,.02,.26,"c9ced6")
 g(-1.6,.92,1.45,.34,.22,.01,"8fd8ff")
 d(hx-.3,1.1,3.6,.5,2.2,1.4,"6b4430")
 for y in [.5,1.1,1.7]:
  for k in 8:d(hx-.3,y+.14,3.0+k*.16,.3,.26+r.randf()*.08,.1,["c94f4f","3f6fd0","f2d38a","3f8f6f","efe6d6"][r.randi()%5])
 poster(Vector3(-hx+.01,1.8,-2.6),PI/2,"WIFI: harborfog\npw: decaf_is_a_lie","efe6d6")
 d(0,.01,-1.6,5,.01,1.6,"6b3a34")

func dress_apartment(hx,hy,r):
 # Entry: mat, shoes, hooks with jackets.
 d(-1.6,.01,6.3,1.2,.01,.7,"4a3a2e")
 for k in 4:d(-2+k*.26,.06,6.2+(k%2)*.2,.12,.1,.28,["1c1c22","f4f1ea","c94f4f","3f6fd0"][k])
 for k in 3:
  d(-3.2+k*.45,1.85,hy-.08,.06,.06,.12,"6c7486")
  d(-3.2+k*.45,1.45,hy-.15,.36,.75,.12,["3f6f8c","c94f4f","2c2f3a"][k])
 # Blinds on the street windows.
 for sx in [-1,1]:
  for k in 12:d(sx*(hx+1.1)/2,2.42-k*.12,hy-.1,hx-2.2,.025,.03,"f4efe4")
 # Living room: lamp, plant, pillows, blanket, controllers, pizza, cans, frames, clock.
 d(-.4,.8,4.9,.06,1.6,.06,"2a2f45","cyl")
 d(-.4,1.65,4.9,.4,.3,.4,"f2d38a","cone")
 g(-.4,1.55,4.9,.22,.05,.22,"ffe2b8","cyl")
 d(3.9,.3,5.3,.4,.6,.4,"c46a3c","cyl")
 d(3.9,.95,5.3,.7,.8,.7,"3f8f4f","sphere")
 for k in 3:d(.4+k*1.1,.82,4.82,.45,.32,.14,["f2b33d","c94f4f","f4f1ea"][k],"box",.2*(k-1))
 d(2.6,.7,4.5,1,.06,.9,"8357be","box",.15)
 for k in 2:d(1.1+k*.25,.53,2.45,.16,.05,.1,"1c1c22")
 d(2.05,.52,2.7,.5,.04,.5,"c9a46a")
 for k in 3:d(.9+k*.12,.6,2.85,.07,.13,.07,["c94f4f","63ff9b","c9ced6"][k],"cyl")
 for k in 3:
  d(-5.8-k*.9,1.95,-1.38,.6,.45,.03,"3a3226")
  d(-5.8-k*.9,1.95,-1.36,.5,.35,.02,["8fd8ff","f2d38a","c94f4f"][k])
 g(2.8,2.7,-1.38,.36,.36,.02,"f4f6f8")
 # Kitchen: upper cabinets, hood, microwave, kettle, toaster, dish rack, faucet, fruit, fridge notes.
 for k in 4:d(-8.6,2.4,.9+k*.95,.6,.8,.9,"e9eef2")
 for k in 4:d(-8.29,2.4,.9+k*.95+.3,.02,.1,.03,"6c7486")
 d(-7.5,2.25,1.45,.8,.3,1,"c9ced6")
 d(-7.5,1.25,4.3,.55,.35,.45,"2a2f45")
 g(-7.22,1.25,4.25,.02,.22,.28,"0e2a4a")
 d(-7.3,1.15,2.3,.18,.2,.18,"c94f4f","cyl")
 d(-7.4,1.12,4.9,.3,.15,.2,"c9ced6")
 d(-7.6,1.25,3.2,.04,.4,.04,"c9ced6")
 d(-7.0,1.12,3.75,.45,.12,.35,"6c7486")
 for k in 4:d(-7.0,1.25,3.62+k*.09,.02,.18,.16,"f4f1ea")
 d(-4.2,.45,3,.5,.08,.5,"f4f1ea","cyl")
 for k in 4:d(-4.3+(k%2)*.18,.53,2.9+(k/2)*.18,.14,.14,.14,["e0523f","f2b33d","8fc93a","f08a3c"][k],"sphere")
 for k in 6:d(-6.79,1.0+(k/3)*.35,5.2+(k%3)*.22,.01,.16,.16,["f2d38a","8fd8ff","e84a6f","63ff9b"][k%4])
 d(-8.0,.3,5.0,.4,.6,.4,"2a2f45","cyl")
 # My room: nightstand + lamp, chair, laundry, backpack, rug.
 d(-5.4,.3,-6.4,.5,.6,.45,"6b4430")
 g(-5.4,.75,-6.4,.22,.3,.22,"ffe2b8","cone")
 d(-3,.45,-5.9,.5,.07,.5,"2a2f45")
 d(-3,.75,-5.65,.5,.55,.06,"2a2f45")
 d(-3,.22,-5.9,.06,.44,.06,"6c7486","cyl")
 for k in 5:d(-4.2+r.randf()*.4,.06+k*.05,-3.2+r.randf()*.3,.5,.06,.4,["3f6fd0","1c1c22","f4f1ea","c94f4f"][k%4],"box",r.randf()*PI)
 d(-2.3,.25,-6.5,.35,.5,.2,"3f6fd0")
 d(-5.5,.01,-4.2,2.4,.01,1.6,"5b6cc9")
 # Jordan's room: speakers, keyboard on a stand, album sleeves, sneakers on the shelves, beanbag.
 for sx in [-1,1]:d(3+sx*1.2,1.0,-6.7,.3,.45,.3,"1c1c22")
 for sx in [-1,1]:d(3+sx*1.2,1.0,-6.54,.16,.16,.02,"6c7486","sphere")
 for sx in [-1,1]:d(5.6+sx*.4,.4,-5.7,.05,.8,.05,"6c7486","box",sx*.4)
 d(5.6,.82,-5.7,1.3,.08,.35,"1c1c22")
 for k in 10:d(5.0+k*.13,.87,-5.62,.1,.02,.2,"f4f1ea")
 for k in 6:d(hx-.02,2.6-(k/3)*.55,-6.2+(k%3)*.55,.02,.45,.45,["ef7b45","1c1c22","5b6cc9","f2b33d","c94f4f","3f8f6f"][k])
 for i in 6:
  for k in 3:d(8.5,.36+i*.32,-2.8+k*.38,.3,.12,.32,["f4f1ea","c94f4f","1c1c22","f2b33d"][(i+k)%4])
 d(6.6,.3,-2.6,.9,.6,.9,"c46a3c","sphere")

func dress_corner(hx,hy,r):
 price_strips(-1.5,-1,4)
 price_strips(2.5,-1,3)
 # Chip clips on the side walls, a magazine rack, ice freezer, coffee station, hot dog roller.
 for sx in [-1,1]:
  d(sx*(hx-.06),1.4,-.5,.03,2.2,.06,"c9ced6")
  for k in 8:d(sx*(hx-.12),.6+k*.25,-.5,.08,.2,.3,["f2b33d","c94f4f","3f6fd0","3fa36b"][(k+int(sx>0))%4])
 d(4.6,.7,2.6,.8,1.4,.5,"6c7486")
 for y in [.5,.9,1.3]:
  for k in 4:d(4.3+k*.2,y,2.42,.16,.32,.02,["c94f4f","3f6fd0","f2d38a","8357be","3fa36b"][(k+int(y*10))%5])
 b(Vector3(4.6,.55,-.4),Vector3(1.4,1.1,.8),"e9eef2",true)
 text(Vector3(4.6,.7,.01),0,"ICE","3f6fd0",.008)
 d(hx-.3,.95,-2.6,.6,.06,1.2,"8a5a3c")
 for k in 2:
  d(hx-.3,1.12,-3.0+k*.3,.16,.22,.16,"2a2f45","cyl")
  g(hx-.3,1.0,-3.0+k*.3,.16,.04,.16,"ff6a3a","cyl")
 for k in 4:d(hx-.3,1.08,-2.3+k*.1,.08,.1,.08,"f4f1ea","cyl")
 d(-2.6,1.25,2.6,.6,.15,.4,"c9ced6")
 for k in 5:d(-2.6,1.34,2.45+k*.07,.5,.04,.04,"c96a3a","cyl")
 g(-2.6,1.2,2.6,.56,.02,.36,"ff9a3c")
 # Candy display, register, signs, and the store cat asleep on the counter.
 for k in 12:d(-4.4+(k%6)*.15,.5+(k/6)*.25,3.12,.13,.18,.04,["e84a6f","f2b33d","63ff9b","8357be"][k%4])
 d(-3.9,1.3,2.6,.45,.35,.4,"2a2f45")
 g(-3.9,1.42,2.81,.3,.12,.01,"63ff9b")
 d(-4.6,1.24,2.6,.42,.2,.28,"e8742f","sphere")
 d(-4.38,1.32,2.62,.18,.16,.17,"e8742f","sphere")
 for e in [-1,1]:d(-4.34,1.42,2.62+e*.05,.03,.06,.03,"e8742f","cone")
 d(-4.86,1.17,2.5,.2,.04,.06,"e8742f","box",.6)
 text(Vector3(-3.5,2.4,-hy+.02),0,"NO CREDIT UNDER $5  •  THE CAT IS NOT FOR SALE","c94f4f",.0035)
 d(-hx+.2,3.1,hy-.3,.4,.4,.2,"c9ced6","sphere")

func tick(dt):
 for n in people:
  n.set_tier(0)
  n.tick(dt)
