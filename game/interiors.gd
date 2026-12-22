extends Node3D
## Enterable interiors, built on demand far from the street and freed on exit.
## Furniture comes from Indoor.glb (blender/environment/indoor_kit.py); floors and walls are drawn by room.gdshader.
## Walls vanish while the camera is behind them, so a room is always looked into and never blocked.
const NPC=preload("res://npc.gd")
const KIT=preload("res://assets/city/Indoor.glb")
const ROOM=preload("res://assets/city/room.gdshader")
const ENAMEL=preload("res://assets/city/enamel.gdshader")
const BLOB=preload("res://assets/city/blob.gdshader")
const POSTERS=preload("res://assets/city/posters.jpg")
const ORIGIN=Vector3(0,0,400)
const HIGH=3.5
# id: [title, street door, outward x sign, room half size (x,z)]
const PLACES={
 "campus":preload("res://campus.gd").DOOR,
 "market":["PARKSIDE MARKET",Vector3(12.5,0,0),1,Vector2(9,6.5)],
 "coffee":["HARBOR COFFEE",Vector3(-12.5,0,10),-1,Vector2(7.5,5.5)],
 "apartment":["WESTBROOK APARTMENTS  •  4B",Vector3(-12.5,0,20),-1,Vector2(9,7)],
 "corner":["SUNRISE CORNER STORE",Vector3(-12.5,0,0),-1,Vector2(6,4.5)],
 "arcade":["PIXEL PALACE ARCADE",Vector3(12.5,0,-20),1,Vector2(8,6)],
 "pharmacy":["LOOP ST PHARMACY",Vector3(12.5,0,-10),1,Vector2(6.5,5)],
 "police":["4TH PRECINCT",Vector3(49.4,.42,0),1,Vector2(8,6.5)],
 "books":["NIGHT OWL BOOKS",Vector3(-12.5,0,-10),-1,Vector2(7,5.5)],
}
# [floor style, floor, seams | wall style, wall, lower wall | trim, ceiling | day light, night light, lamp color]
const LOOK={
 "campus":preload("res://campus.gd").LOOK,
 "market":[2,"d9d2bd","9a9682",7,"a9d6c8","f4f1e6","2f8f5f","e6efe6","ece9ff","8d93c8","fff0d6"],
 "coffee":[0,"a9693f","4a2a1c",5,"e7cfa4","24524c","24524c","d9c7a2","ffe6c8","8a78b0","ffc986"],
 "apartment":[0,"c08a55","6b4226",5,"efd9b4","5f86a6","f4ead6","f1e6d0","fff0dc","7f86c4","ffd49a"],
 "corner":[1,"efe6cc","d85a4c",8,"f4d98f","c9493f","f4ead6","f3ead2","fff0dc","8d86c0","fff0d0"],
 "arcade":[4,"1c1740","0d0b22",5,"43307c","241a52","ef4fa0","1a1436","b9a8ff","9a8af2","c79aff"],
 "pharmacy":[1,"f3f7f4","bfe0da",7,"d7efe9","ffffff","2ba7a5","f4f8f6","f2faff","8fa6cc","f2fbff"],
 "police":[2,"c9ccd0","8d93a0",5,"c3d3de","2c3f63","26365a","e4e8ec","eef2ff","7f8cc8","eaf2ff"],
 "books":[0,"8a5434","3d2418",5,"2f5a4c","5a3626","5a3626","d8c79f","ffe2bd","8a7ab8","ffc27a"],
}
static var lib={}
static var paints={}
var game
var block
var place=""
var spots=[]
var people=[]
var cashier
var walls=[] # [node, a point on the wall, inward normal]
var glass=[] # surfaces that follow the time of day
var lamps=[]
var shade=[]
var tall=[] # [node, where it stands inverted, its box]: anything big enough to hide the hero
var mood
var clock=0.0

func door_point(id):
 var p=PLACES[id]
 return p[1]-Vector3(p[2]*.95,0,0)

func entry():
 return ORIGIN+Vector3(0,0.05,PLACES[place][3].y-1.4)

func open(id,hero):
 close()
 place=id
 position=ORIGIN
 if lib.is_empty():
  var pack=KIT.instantiate()
  for n in pack.get_children():lib[str(n.name)]=n.mesh
  pack.free()
 mood=LOOK[id]
 room(PLACES[id][3])
 call(id)
 if id!="campus":preload("res://room_detail.gd").new().dress(self)
 shadows()
 block.sun.shadow_enabled=false
 light()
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
 for list in [spots,people,walls,glass,lamps,shade,tall]:list.clear()
 if place!="":
  block.sun.shadow_enabled=not preload("res://patrol.gd").lite()
 cashier=null
 place=""

func leave(hero):
 var door=door_point(place)
 close()
 hero.position=door+Vector3(-PLACES_side(door)*.9,0.05,0)
 hero.velocity=Vector3.ZERO
 hero.collision_mask=5
 hero.bounds=Vector3.ZERO
 hero.arm.spring_length=4.35
 hero.pivot.rotation=Vector3(-.19,PI/2*PLACES_side(door),0)
 hero.reset_physics_interpolation()

func PLACES_side(door):
 return sign(door.x)

# ---------- building blocks ----------
func paint(tint):
 if not paints.has(tint):
  var m=ShaderMaterial.new()
  m.shader=ENAMEL
  m.set_shader_parameter("paint",Color(tint))
  m.set_shader_parameter("night",.42) # screens and lamps glow indoors at any hour
  paints[tint]=m
 return paints[tint]

# Collision only the hero feels, so shelves and walls never shove the camera.
func solid(parent,p,size):
 var body=StaticBody3D.new()
 body.collision_layer=2
 body.collision_mask=0
 parent.add_child(body)
 body.position=p
 var shape=CollisionShape3D.new()
 shape.shape=BoxShape3D.new()
 shape.shape.size=size
 body.add_child(shape)

func put(id,x,z,yaw=0.0,tint="ffffff",y=0.0,parent=self,blocks=true,by=1.0):
 var n=MeshInstance3D.new()
 n.mesh=lib[id]
 n.material_override=paint(tint)
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 n.position=Vector3(x,y,z)
 n.rotation.y=yaw
 n.scale=Vector3.ONE*by
 var bb=n.mesh.get_aabb()
 if bb.size.y*by>1.15 and y<1.2 and parent==self:
  var back=null # standing against a wall: goes away together with it
  for w in walls:if (n.position-w[1]).dot(w[2])<.75:back=w
  tall.append([n,n.transform.affine_inverse(),bb.grow(.12),back])
 if y<.3:
  shade.append(Transform3D(Basis(Vector3.UP,yaw)*Basis.from_scale(Vector3(bb.size.x*1.22+.16,1,bb.size.z*1.22+.16)*by),n.position+Basis(Vector3.UP,yaw)*Vector3(bb.get_center().x,0,bb.get_center().z)*by))
  if blocks:solid(n,bb.get_center(),bb.size)
 return n

func box(p,size,color,glow=false,parent=self):
 var n=MeshInstance3D.new()
 n.mesh=BoxMesh.new()
 n.mesh.size=size
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(color)
 m.roughness=1
 if glow:m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 n.material_override=m
 parent.add_child(n)
 n.position=p
 return n

func surface(parent,p,turn,size,style,a,b_color="000000"):
 var n=MeshInstance3D.new()
 n.mesh=QuadMesh.new()
 n.mesh.size=size
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var m=ShaderMaterial.new()
 m.shader=ROOM
 m.set_shader_parameter("style",style)
 m.set_shader_parameter("size",size)
 m.set_shader_parameter("a",Color(a))
 m.set_shader_parameter("b",Color(b_color))
 n.material_override=m
 parent.add_child(n)
 n.position=p
 n.rotation=turn
 return n

func rug(x,z,w,d,a,b_color,style=12,yaw=0.0):
 var n=surface(self,Vector3(x,.014,z),Vector3(-PI/2,yaw,0),Vector2(w,d),style,a,b_color)
 n.material_override.render_priority=-1
 return n

func poster(wall,k,x,y=1.95,by=.0042,frame="0d0f1a"):
 var cells=2 if k==12 else 1
 var size=Vector2(220*cells,300)*by
 box(Vector3(x,y,.02),Vector3(size.x+.08,size.y+.08,.04),frame,false,wall)
 var n=MeshInstance3D.new()
 n.mesh=QuadMesh.new()
 n.mesh.size=size
 var m=StandardMaterial3D.new()
 m.albedo_texture=POSTERS
 m.roughness=1
 m.uv1_scale=Vector3(cells/7.0,.5,1)
 m.uv1_offset=Vector3((k%7)/7.0,floorf(k/7)*.5,0)
 n.material_override=m
 wall.add_child(n)
 n.position=Vector3(x,y,.045)

func picture(wall,texture,x,y,w):
 var size=Vector2(w,w*texture.get_height()/float(texture.get_width()))
 box(Vector3(x,y,.02),Vector3(size.x+.07,size.y+.07,.04),"fbf4e2",false,wall)
 var n=MeshInstance3D.new()
 n.mesh=QuadMesh.new()
 n.mesh.size=size
 n.material_override=StandardMaterial3D.new()
 n.material_override.albedo_texture=texture
 n.material_override.roughness=1
 wall.add_child(n)
 n.position=Vector3(x,y,.045)

func lamp(p,energy=1.0,reach=8.0,id="Pendant",tint="24524c"):
 if id!="":put(id,p.x,p.z,0.0,tint,p.y,self,false)
 var l=OmniLight3D.new()
 add_child(l)
 l.position=p-Vector3.UP*.95
 l.light_color=Color(mood[10])
 l.omni_range=reach
 l.omni_attenuation=.8
 l.shadow_enabled=false
 lamps.append([l,energy])
 return l

# A wall frame: +X runs along the wall, +Z points into the room, origin at the foot of its middle.
func wall_frame(p,yaw):
 var n=Node3D.new()
 add_child(n)
 n.position=p
 n.rotation.y=yaw
 walls.append([n,p,Basis(Vector3.UP,yaw).z])
 return n

func spot(id,p,r,words):
 spots.append({"id":id,"p":ORIGIN+p,"r":r,"text":words})

func person(seed_id,name_id,p,state,focus,look=-1,model=""):
 var n=NPC.new()
 add_child(n)
 n.setup(seed_id,name_id,look,model)
 n.position=p
 n.state=state
 n.timer=1e9
 n.focus=focus
 n.rotation.y=atan2(p.x-focus.x,p.z-focus.z)
 people.append(n)
 return n

var north;var south;var east;var west
func room(half):
 var trim=mood[6]
 # Ink all around the room, like the gutter of a page.
 var gutter=box(Vector3.ZERO,Vector3(90,60,90),"0d0f1a",true)
 gutter.material_override.cull_mode=BaseMaterial3D.CULL_FRONT
 gutter.material_override.disable_fog=true
 solid(self,Vector3(0,-.25,0),Vector3(half.x*2+4,.5,half.y*2+4))
 var floor_quad=surface(self,Vector3.ZERO,Vector3(-PI/2,0,0),half*2,mood[0],mood[1],mood[2])
 surface(self,Vector3(0,HIGH,0),Vector3(PI/2,0,0),half*2,10,mood[7])
 north=wall_frame(Vector3(0,0,-half.y),0)
 south=wall_frame(Vector3(0,0,half.y),PI)
 east=wall_frame(Vector3(half.x,0,0),-PI/2)
 west=wall_frame(Vector3(-half.x,0,0),PI/2)
 for w in [[north,half.x*2],[south,half.x*2],[east,half.y*2],[west,half.y*2]]:
  surface(w[0],Vector3(0,HIGH/2,0),Vector3.ZERO,Vector2(w[1],HIGH),mood[3],mood[4],mood[5])
  box(Vector3(0,.07,.03),Vector3(w[1],.14,.06),trim,false,w[0])
  box(Vector3(0,HIGH-.09,.05),Vector3(w[1],.18,.1),trim,false,w[0])
  solid(w[0],Vector3(0,HIGH/2,-.25),Vector3(w[1]+1,HIGH,.5))
 # Door in the middle, a window each side, and the street beyond them.
 put("Door",0,.03,PI,trim,0,south,false)
 glass.append(surface(south,Vector3(0,1.25,.02),Vector3.ZERO,Vector2(1.7,2.4),9,"ffffff"))
 box(Vector3(0,.012,1.0),Vector3(1.7,.02,1.0),"3a3440",false,south)
 var across=(half.x+1.1)/2
 var wide=minf(2.6,half.x-2.0)
 for s in [-1,1]:
  put("Window",s*across,.02,0,trim,1.62,south,false).scale=Vector3(wide/2.6,1,1)
  var g=surface(south,Vector3(s*across,1.62,.025),Vector3.ZERO,Vector2(wide,1.7),9,"ffffff")
  g.material_override.set_shader_parameter("seed",s*1.7+half.x)
  glass.append(g)
 floor_quad.material_override.set_shader_parameter("win",Vector2(across,wide))
 glass.append(floor_quad)
 spot("exit",Vector3(0,0,half.y-.6),1.3,"Leave")
 solid(self,Vector3(0,HIGH+.2,0),Vector3(half.x*2,.4,half.y*2))

# An inside wall: two drawn faces and trimmed ends. Drops out when it stands between you and the camera.
func partition(x1,z1,x2,z2):
 var a=Vector3(x1,0,z1)
 var b=Vector3(x2,0,z2)
 var way=(b-a).normalized()
 var length=a.distance_to(b)
 var n=Node3D.new()
 add_child(n)
 n.position=(a+b)/2
 n.rotation.y=atan2(-way.z,way.x)
 for s in [-1,1]:
  surface(n,Vector3(0,HIGH/2,s*.09),Vector3(0,0 if s>0 else PI,0),Vector2(length,HIGH),mood[3],mood[4],mood[5])
  box(Vector3(s*length/2,1.75,0),Vector3(.08,3.5,.26),mood[6],false,n)
 box(Vector3(0,.07,0),Vector3(length,.14,.24),mood[6],false,n)
 solid(n,Vector3(0,HIGH/2,0),Vector3(length,HIGH,.2))
 tall.append([n,n.transform.affine_inverse(),AABB(Vector3(-length/2,0,-.1),Vector3(length,HIGH,.2)).grow(.1),null])
 return n

func shadows():
 var m=MultiMeshInstance3D.new()
 m.multimesh=MultiMesh.new()
 m.multimesh.transform_format=MultiMesh.TRANSFORM_3D
 m.multimesh.mesh=PlaneMesh.new()
 m.multimesh.mesh.size=Vector2.ONE
 m.multimesh.instance_count=shade.size()
 for k in shade.size():m.multimesh.set_instance_transform(k,shade[k].translated(Vector3(0,.022+k*.00004,0)))
 m.material_override=ShaderMaterial.new()
 m.material_override.shader=BLOB
 m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(m)

func light():
 var h=block.hour
 var day=smoothstep(5.6,7.6,h)*(1.0-smoothstep(17.6,19.8,h))
 for g in glass:g.material_override.set_shader_parameter("day",day)
 var live=lerpf(.12,1.0,clampf(block.borough.power,0,1)) # the blackout reaches indoors too
 for l in lamps:l[0].light_energy=l[1]*lerpf(2.1,1.05,day)*live
 block.env.ambient_light_color=Color(mood[9]).lerp(Color(mood[8]),day)
 block.env.ambient_light_energy=lerpf(.5*lerpf(.6,1.0,live),.66,day)
 block.env.fog_density=0.0
 block.sun.rotation=Vector3(-.95,.5,0)
 block.sun.light_color=Color(mood[10]).lerp(Color("fff6e4"),day)
 block.sun.light_energy=lerpf(.42,.78,day)

# ---------- the places ----------
func campus():preload("res://campus.gd").new().classroom(self)

func police():
 put("SergeantDesk",0,-.6)
 put("CaseBoard",-4.6,.04,0,"ffffff",0,north,false)
 for k in 2:put("Files",-7.0+k*0+k*4.6,-6.05)
 put("CopDesk",-5.6,-3.6)
 put("CopDesk",-5.6,-1.2)
 for z in [-4.4,-2.0]:put("DeskChair",-5.6,z,0,"2c3f63")
 # Holding cell in the back corner.
 put("CellBars",5.4,-2.6,0,"ffffff",0,self,true,1.0)
 put("CellBars",3.85,-4.25,PI/2,"ffffff",0,self,true,1.0)
 put("CellBars",7.0,-2.6)
 put("Bench",6.0,-5.9)
 for s in [-1,1]:put("FlagStand",s*2.35,-1.1,0,"d8434a" if s<0 else "3c6fd0")
 for z in [1.6,4.0]:put("Bench",-7.5,z,PI/2)
 for z in [1.6]:put("WaitChairs",7.3,z,-PI/2,"3c6fd0")
 put("Vending",7.35,4.4,-PI/2,"3c6fd0")
 put("PlantBig",-7.2,5.8,0,"f4b63a")
 put("PlantBig",2.6,5.9,0,"f4b63a")
 put("Bin",-2.3,5.9)
 rug(0,2.6,3.0,4.2,"2c3f63","f4b63a")
 for x in [-4,0,4]:for z in [-3,2.4]:put("Tube",x,z,PI/2,"ffffff",HIGH,self,false)
 poster(west,10,-2.8)
 poster(west,7,-.4)
 poster(east,10,-1.6)
 poster(east,4,-4.2)
 box(Vector3(0,2.55,.05),Vector3(4.2,1.3,.08),"26365a",false,north)
 for k in 5: # five stars over the desk
  var star=box(Vector3(-1.5+k*.75,2.55,.11),Vector3(.3,.3,.05),"f4b63a",true,north)
  star.rotation.z=PI/4
 cashier=person(361,"Sgt. Park",Vector3(0,0,-1.6),"wait",Vector3(0,0,4),3)
 person(362,"Officer",Vector3(-5.6,0,-4.35),"sit",Vector3(-5.6,0,0),3)
 person(363,"Officer",Vector3(-3.2,0,-4.9),"wait",Vector3(-4.6,0,-7),3)
 person(364,"Suspect",Vector3(6.1,0,-5.5),"sit",Vector3(6.0,0,0),-1,"res://assets/street_npcs/RobberTrack.glb")
 person(365,"Neighbor",Vector3(7.25,0,1.6),"sit",Vector3(0,0,1.6))
 for p in [Vector3(-4,3.3,-2.4),Vector3(4,3.3,-2.4),Vector3(0,3.3,3)]:lamp(p,1.0,9,"")
 spot("sergeant",Vector3(0,0,.9),1.7,"Talk to Sgt. Park")
 spot("board",Vector3(-4.6,0,-5.2),1.5,"Read the case board")
 spot("cell",Vector3(6.0,0,-1.8),1.3,"Look in the cell")

func market():
 for k in 8:put("Cooler",-5.4+k*1.34,-6.05)
 for z in [-3.6,-.9]:
  for k in 4:
   put(["GondolaSnacks","GondolaHouse"][int(z>-2)],-6.5+k*1.25,z)
   put(["GondolaPantry","GondolaSnacks"][int(z>-2)],2.0+k*1.25,z)
 put("Produce",4.0,2.2)
 put("Produce",6.7,2.2)
 put("Checkout",-5.4,3.4,0,"2f8f5f")
 put("Freezer",8.4,-3.2,-PI/2)
 for k in 3:put("Cart",7.9-k*.42,5.6,PI/2)
 put("Baskets",2.0,5.7)
 put("ComicSpinner",-2.7,5.0)
 put("PlantBig",-8.3,5.7,0,"e8a13a")
 put("Vending",-8.45,-.9,PI/2,"3c6fd0")
 put("Bin",-7.6,5.9)
 for x in [-4.5,0,4.5]:for z in [-3.8,-.4,3.0]:put("Tube",x,z,PI/2,"ffffff",HIGH,self,false)
 put("AirCon",-6.5,.2,0,"ffffff",3.05,west,false)
 poster(east,5,-2.2)
 poster(west,7,3.4)
 poster(west,3,2.2,1.85,.0032)
 box(Vector3(0,2.86,.05),Vector3(11,.34,.06),mood[6],false,north) # green band with fruit-colored tiles
 for k in 22:box(Vector3(-5.25+k*.5,2.86,.09),Vector3(.2,.2,.03),["e8434a","ffd23c","ee7b3c","f4f1e6"][k%4],false,north)
 cashier=person(301,"Rosa",Vector3(-5.4,0,2.5),"wait",Vector3(-5.4,0,6))
 person(302,"Shopper",Vector3(-1.4,0,-2.3),"wait",Vector3(-3,0,-3.6))
 person(303,"Shopper",Vector3(3.4,0,.3),"phone",Vector3(3.5,0,-1))
 person(304,"Shopper",Vector3(6.6,0,3.7),"wait",Vector3(6.7,0,2.2))
 for p in [Vector3(-4,3.3,-1.5),Vector3(4,3.3,-1.5),Vector3(0,3.3,3.6)]:lamp(p,1.0,9,"")
 spot("shop",Vector3(-5.4,0,4.8),1.7,"Shop   /   Check out with Rosa")
 spot("sample",Vector3(4.0,0,3.6),1.2,"Try a free sample")

func coffee():
 rug(0,-1.6,5,1.5,"7a2f3a","e9c48a")
 put("CafeBar",0,-3.1)
 put("Espresso",-1.55,-3.2,0,"ffffff",1.165)
 for s in [-1,1]:put("BackBar",s*2.9,.16,0,"ffffff",1.55,north,false)
 poster(north,12,0,2.2,.0040,"5a3626")
 for t in [[-4.7,.2,0],[-2.0,1.5,1],[1.7,.6,2],[4.6,1.7,3]]:
  put("CafeTable",t[0],t[1])
  for s in [-1,1]:put("CafeChair",t[0]+s*.82,t[1],-s*PI/2,["d8434a","2ba7a5","f4b63a","8a5bc8"][t[2]])
 for s in [-1,1]: # window bar
  box(Vector3(s*4.3,1.05,4.98),Vector3(4.6,.07,.5),"b9794a")
  for k in 4:put("Stool",s*4.3-1.65+k*1.1,4.45,0,"d8434a" if s>0 else "24524c")
 put("Armchair",-6.4,-3.9,PI/4,"b8513a")
 put("Armchair",-6.5,-1.9,PI/2+.2,"2f6d64")
 put("PlantSmall",-6.9,-2.9,0,"f4b63a",.0)
 put("Bookcase",-7.25,2.6,PI/2)
 put("FloorLamp",-7.0,-4.9)
 rug(5.9,-3.9,2.6,2.2,"2b2348","d8434a") # the open mic corner
 put("Stool",5.7,-3.8,0,"2a2f45")
 put("Guitar",6.8,-4.6,-.5,"e0a23a")
 box(Vector3(5.35,.62,-3.2),Vector3(.03,1.24,.03),"0d0f1a")
 box(Vector3(5.35,1.28,-3.24),Vector3(.07,.07,.16),"aeb9c8")
 put("PlantBig",7.0,-.9,0,"d8434a")
 put("PlantBig",3.4,-4.9,0,"2ba7a5")
 put("Bin",2.75,-2.2)
 poster(west,2,.4)
 poster(west,3,-1.0,1.8,.0032)
 poster(east,1,-3.4)
 poster(east,6,-2.2,1.95,.0036)
 for k in 9:box(Vector3(4.6+k*.3-1.2,3.05-.16*sin(PI*fmod(k*.25,1.0)),-5.2),Vector3(.09,.12,.09),["ffd76a","ff8a6a","9fe0ff"][k%3],true)
 person(311,"Theo",Vector3(.2,0,-4.1),"wait",Vector3(0,0,0))
 person(312,"Regular",Vector3(-5.45,0,.2),"sit",Vector3(-4.5,0,.2))
 person(313,"Regular",Vector3(2.45,0,.6),"sit",Vector3(1.5,0,.6))
 person(314,"Regular",Vector3(3.2,0,2.9),"phone",Vector3(4.8,0,2.0))
 for p in [Vector3(-3.4,3.45,.9),Vector3(3.2,3.45,1.0),Vector3(-1.4,3.45,-2.6),Vector3(1.4,3.45,-2.6)]:lamp(p,1.0,7)
 spot("order",Vector3(0,0,-2.0),1.7,"Order   /   Talk to Theo")
 spot("sit",Vector3(-2.0,0,2.3),1.2,"Sit and listen")

func apartment():
 # Bedrooms across the back.
 partition(-9,-1.5,-4,-1.5)
 var tv_wall=partition(-2,-1.5,2.9,-1.5)
 partition(4.4,-1.5,9,-1.5)
 partition(.05,-7,.05,-1.6)
 # Living room.
 rug(1.4,2.5,4.4,3.4,"b8434a","f4d9a0")
 put("Sofa",1.9,4.75,PI,"3f7f9a")
 put("CoffeeTable",1.7,2.7)
 put("TVStand",1.45,-1.1)
 var tv=surface(self,Vector3(1.45,1.08,-1.045),Vector3.ZERO,Vector2(1.78,.96),11,"ffffff")
 tv.material_override.set_shader_parameter("seed",3.0)
 put("FloorLamp",3.75,5.0,PI)
 put("PlantBig",4.6,6.2,0,"ee7b3c")
 put("Beanbag",3.9,1.0,0,"8a5bc8")
 put("Records",3.75,-1.0,0)
 put("Turntable",3.75,-1.0,0,"ffffff",.5)
 put("Shoes",-1.9,6.4,PI)
 for k in 3:box(Vector3(2.3+k*.42,1.45,.14),Vector3(.32,.72,.12),["3f6f8c","c94f4f","2c2f3a"][k],false,south)
 box(Vector3(2.7,1.86,.05),Vector3(1.4,.1,.06),"8a5434",false,south)
 poster(tv_wall,0,-1.75,2.15,.0036)
 poster(tv_wall,6,-.75,2.15,.0036)
 poster(tv_wall,4,1.75,2.15,.0036)
 # Kitchen along the west wall.
 put("Kitchen",-8.62,2.35,PI/2,"5f9a8c")
 put("Fridge",-8.5,5.2,PI/2,"e9e2d0")
 put("Bin",-8.6,6.3)
 put("Island",-5.4,2.5,PI/2,"5f9a8c")
 put("CafeTable",-3.4,5.3)
 for s in [-1,1]:put("CafeChair",-3.4+s*.82,5.3,-s*PI/2,"f4b63a")
 put("Bike",-1.0,-1.15,PI/2,"ee7b3c")
 put("Bookcase",-4.75,-1.2)
 put("PlantBig",-5.9,-1.0,0,"f4b63a")
 put("PunchBag",7.9,-.1,-PI/2-.4,"d8434a")
 rug(7.4,-.1,2.0,2.2,"3a3f58","d8434a",3)
 put("Armchair",4.9,3.5,-PI/2-.5,"e0a23a")
 put("Records",8.6,4.6,-PI/2)
 put("PlantBig",8.3,6.2,0,"2ba7a5")
 for k in 19: # string lights over the couch
  var t=k/18.0
  box(Vector3(-1.9+t*6.3,3.1-.34*sin(PI*fmod(t*3,1.0)),1.2),Vector3(.09,.12,.09),["ffd76a","ffb0a0","a8e4ff"][k%3],true)
 rug(-7.0,2.4,1.2,3.0,"e8d9b8","5f9a8c")
 box(Vector3(-6,2.2,.03),Vector3(.7,.5,.04),"8a5434",false,south)
 # Your room.
 rug(-5.0,-4.0,2.6,2.2,"3c6fd0","ffd23c")
 put("Bed",-7,-5.35,0,"5b6cc9")
 put("Desk",-2.6,-6.5)
 put("DeskChair",-2.6,-5.7,PI,"3c6fd0")
 put("Wardrobe",-.42,-3.9,-PI/2)
 put("Laundry",-4.6,-2.2)
 put("Bookcase",-8.78,-3.0,PI/2)
 put("PlantSmall",-1.55,-6.6,0,"d8434a")
 poster(north,6,-4.7)
 poster(north,4,-6.1+8.2,2.0,.0036)
 # Jordan's room: the beat lab.
 rug(4.6,-4.2,2.6,2.4,"2b2348","ee7b3c")
 put("Bed",7.4,-5.35,0,"ee7b3c")
 put("Studio",2.9,-6.55)
 put("DeskChair",2.9,-5.6,PI,"ee7b3c")
 put("Guitar",5.2,-6.4,0,"d8434a")
 put("Records",.6,-3.4,PI/2)
 put("Records",.6,-2.6,PI/2)
 put("Laundry",8.4,-3.3)
 put("Beanbag",6.3,-2.4,0,"2ba7a5")
 poster(north,11,2.9,2.25,.0036)
 poster(north,1,4.6)
 poster(east,5,-4.4,2.0,.0036)
 trophies()
 for p in [Vector3(1.5,3.45,2.6),Vector3(-5.2,3.45,3.0),Vector3(-4.5,3.45,-4.3),Vector3(4.6,3.45,-4.2)]:lamp(p,.95,7.5,"Pendant","f4ead6")
 spot("closet",Vector3(-1.75,0,-3.9),1.3,"Change   /   Private closet")
 spot("bed",Vector3(-5.4,0,-5.0),1.4,"Sleep   /   Save the day")
 spot("tv",Vector3(1.5,0,1.2),1.3,"Watch   /   Westbrook News")
 spot("fridge",Vector3(-7.2,0,5.2),1.3,"Grab a snack")
 spot("trophies",Vector3(7.5,0,2.3),1.5,"Look at the shelf")

# What you have done, kept on a shelf at home: villains, medals, crew flags, plush and framed issues.
func trophies():
 put("TrophyShelf",-2.3,.2,0,"ffffff",0,east,false)
 var data=game.city.data
 var issue=int(data.story.get("issue",0))
 var won=[]
 for t in [[3,"Gauntlet"],[4,"Moon"],[5,"PaperBag"],[6,"Belt"],[8,"TopHat"]]:if issue>=t[0]:won.append([t[1],"ffffff"])
 for k in won.size():put(won[k][0],-3.5+k*.6,.2,0,won[k][1],1.525,east,false,1.25)
 var medals=0
 for id in data.get("races",{}):
  if medals<5:put("Cup",-3.5+medals*.6,.2,0,"ffffff",2.075,east,false,1.25)
  medals+=1
 var row=0
 for c in preload("res://camp.gd").CAMPS:
  if c.crew in data.get("hideouts",[]):
   put("Flag",-3.6+row*.42,.2,0,c.color,.925,east,false,.95)
   row+=1
 for k in mini(3,int(data.get("plush",0))):put("Plush",-1.55+k*.34,.2,0,"ffffff",.925,east,false)
 for k in mini(issue,8):
  var file="res://assets/ui/covers/%d_%d.jpg"%[k+1,game.hero.origin]
  if ResourceLoader.exists(file):picture(east,load(file),.35+(k%4)*.72,2.35-int(k/4)*1.0,.56)

func corner():
 for k in 6:put("Cooler",-4.1+k*1.34,-4.05)
 for k in 3:
  put("GondolaSnacks",1.0+k*1.25,-1.6)
  put("GondolaPantry",1.0+k*1.25,.55)
 put("Checkout",-3.7,1.9,0,"d8434a")
 put("Freezer",5.4,.6,-PI/2)
 put("Cat",5.4,.5,-PI/2,"ee8a3a",.99,self,false)
 put("ComicSpinner",3.4,3.5)
 put("Vending",-5.5,-1.4,PI/2,"3fa06a")
 put("Baskets",1.7,3.8)
 put("PlantBig",5.4,3.8,0,"d8434a")
 put("Bin",-5.5,3.8)
 rug(0,2.6,2.2,1.4,"8a2f36","f4d98f")
 for x in [-2.6,2.6]:for z in [-2.4,1.2]:put("Tube",x,z,0,"ffffff",HIGH,self,false)
 poster(east,5,1.6,2.05,.0038)
 poster(west,4,-.6,2.05,.0038)
 poster(west,3,-2.4,1.9,.003)
 for k in 12:box(Vector3(-4.1+k*.72,2.9,.06),Vector3(.36,.22,.05),["d8434a","fbf4e2"][k%2],false,north)
 cashier=person(321,"Mr. Okafor",Vector3(-3.7,0,1.0),"wait",Vector3(-3.7,0,4))
 person(322,"Neighbor",Vector3(2.4,0,-.5),"wait",Vector3(1.9,0,-3))
 for p in [Vector3(-2.4,3.3,.4),Vector3(2.6,3.3,.2)]:lamp(p,1.0,8,"")
 spot("shop",Vector3(-3.7,0,3.2),1.5,"Shop   /   Mr. Okafor's counter")
 spot("cat",Vector3(4.3,0,.5),1.2,"Pet the cat")

func screen_on(n,k): # an attract mode running on a cabinet
 var s=surface(n,Vector3(0,1.37,.1),Vector3(-.235,0,0),Vector2(.57,.43),11,"ffffff")
 s.material_override.set_shader_parameter("seed",float(k))

func arcade():
 var tints=["d8434a","3c6fd0","f4b63a","2ba7a5","8a5bc8","ee7b3c","3fa06a","ef7fa8"]
 var k=0
 for i in 7:
  screen_on(put("Cabinet",-3.3+i*1.02,-5.45,0,tints[k%8]),k);k+=1
 for i in 5:
  screen_on(put("Cabinet",-7.45,-4.0+i*1.02,PI/2,tints[(k+2)%8]),k);k+=1
 for i in 3:
  screen_on(put("Racer",7.4,-3.9+i*1.35,-PI/2,tints[(k+1)%8]),k)
  put("Stool",6.45,-3.9+i*1.35,0,tints[k%8]);k+=1
 for i in 3:
  for s in [0,1]:screen_on(put("Cabinet",-1.9+i*1.02,-1.5+s*.86,s*PI+PI,tints[(k+4)%8]),k);k+=1
 put("AirHockey",4.0,-.9,0,"8a5bc8")
 put("Claw",3.1,3.4,-.35,"ef4fa0")
 put("Claw",4.5,3.1,-.35,"2ba7a5")
 put("PrizeBar",-5.2,3.3)
 put("Tokens",-7.6,2.4,PI/2,"f4b63a")
 put("Vending",7.5,1.9,-PI/2,"d8434a")
 for w in [north,east,west]:
  box(Vector3(0,2.72,.07),Vector3(11.0,.05,.05),"ff4fae",true,w)
  box(Vector3(0,2.6,.07),Vector3(11.0,.03,.04),"4fd8ff",true,w)
 for i in 7: # neon shapes over the back row
  var x=-3.3+i*1.02
  box(Vector3(x,3.05,.07),Vector3(.34,.34,.05),["ffd23c","4fd8ff","ff4fae"][i%3],true,north).rotation.z=PI/4*(i%2)
  box(Vector3(x,3.05,.1),Vector3(.24,.24,.05),"1a1436",false,north).rotation.z=PI/4*(i%2)
 poster(west,0,4.6)
 poster(east,6,3.6)
 poster(east,1,4.9,1.95,.0038)
 cashier=person(331,"Dot",Vector3(-5.2,0,2.5),"wait",Vector3(-5.2,0,6),1)
 person(332,"Player",Vector3(-1.26,0,-4.4),"wait",Vector3(-1.26,0,-7))
 person(333,"Player",Vector3(-6.35,0,-1.96),"wait",Vector3(-9,0,-1.96),1)
 person(334,"Kid",Vector3(4.0,0,.75),"wait",Vector3(4.0,0,-1),-1,"res://assets/street_npcs/PedKid.glb")
 person(335,"Player",Vector3(4.0,0,-2.5),"wait",Vector3(4.0,0,0),1)
 for p in [[Vector3(-4,3.3,-2.5),"b06aff"],[Vector3(4,3.3,-2.5),"4fb4ff"],[Vector3(0,3.3,3.2),"ff7fc0"]]:lamp(p[0],1.25,9,"").light_color=Color(p[1])
 spot("derby",Vector3(.78,0,-4.3),1.2,"Play Rocket Derby")
 spot("claw",Vector3(3.5,0,4.6),1.3,"Try the claw   /   $2")

func pharmacy():
 put("PharmaBar",0,-2.4)
 put("PillWall",0,-4.8)
 for s in [-1,1]:put("GondolaMeds",s*2.8,-4.65,0)
 for s in [-1,1]:for k in 2:put(["GondolaMeds","GondolaHouse"][k],s*(2.4+k*1.25),.5)
 put("WaitChairs",5.95,-1.9,-PI/2,"2ba7a5")
 put("WaitChairs",5.95,2.2,-PI/2,"2ba7a5")
 put("PlantBig",5.9,-3.9,0,"f4b63a")
 put("PlantBig",-5.9,3.9,0,"2ba7a5")
 put("Vending",-6.0,-3.2,PI/2,"f3f7f4")
 put("Tokens",-6.1,.4,PI/2,"ffffff") # the pulse machine
 put("Bin",1.7,4.4)
 rug(0,3.2,2.0,1.6,"9fd8d2","ffffff")
 for x in [-3,0,3]:put("Tube",x,.8,PI/2,"ffffff",HIGH,self,false)
 poster(west,8,-.9)
 poster(east,8,.2,1.95,.0036)
 poster(east,2,-3.6,1.95,.0032)
 cashier=person(341,"Nia",Vector3(.2,0,-3.4),"wait",Vector3(0,0,0),2)
 person(342,"Neighbor",Vector3(5.85,0,2.2),"sit",Vector3(3,0,2.2))
 person(343,"Neighbor",Vector3(-2.6,0,1.7),"phone",Vector3(-2.6,0,0))
 for p in [Vector3(-3,3.3,-.6),Vector3(3,3.3,-.6)]:lamp(p,1.0,9,"")
 spot("shop",Vector3(0,0,-1.3),1.6,"Talk to Nia   /   Pharmacy counter")
 spot("pulse",Vector3(-5.1,0,.4),1.2,"Check your pulse")

func books():
 for k in 8:
  put("TallBooks",-5.95+k*1.7,-5.25)
 put("Ladder",1.7,-4.95)
 for z in [-3.2,-1.5]:
  put("TallBooks",-6.75,z,PI/2)
  put("TallBooks",6.75,z,-PI/2)
 put("BookTable",-2.1,-1.6)
 put("BookTable",2.1,-1.6)
 put("BookTable",-1.9,1.2)
 rug(4.9,1.8,3.4,3.0,"7a2f3a","e9c48a")
 put("Armchair",5.9,.8,-PI/2-.3,"b8513a")
 put("Armchair",5.8,3.0,-PI/2+.35,"3c6fd0")
 put("FloorLamp",6.5,1.9,PI)
 put("CafeTable",4.5,1.9,0,"ffffff",0,self,true,.75)
 put("Cat",4.35,3.3,.6,"3b3f63",.02,self,false,1.05)
 put("Checkout",-4.7,3.2,0,"5a3626")
 put("ComicSpinner",-2.3,3.6)
 put("ComicSpinner",2.6,4.3)
 put("PlantBig",-6.4,4.8,0,"f4b63a")
 put("PlantSmall",6.4,-.2,0,"d8434a")
 poster(west,9,-1.6)
 poster(west,7,-3.0,1.95,.0036)
 poster(east,6,2.6,2.1,.0036)
 for s in [-1,1]:for k in 14:box(Vector3(-6.4+k*.98,3.1-.12*sin(PI*fmod(k*.25,1.0)),s*2.2),Vector3(.08,.1,.08),"ffd98a",true)
 cashier=person(351,"Ines",Vector3(-4.7,0,2.3),"wait",Vector3(-4.7,0,6))
 person(352,"Reader",Vector3(5.75,0,.8),"sit",Vector3(4.0,0,1.4))
 person(353,"Reader",Vector3(2.1,0,-.2),"wait",Vector3(2.1,0,-2))
 for p in [Vector3(-3,3.45,.6),Vector3(3.2,3.45,.6),Vector3(0,3.45,-3.2)]:lamp(p,1.05,8,"Pendant","b8513a")
 spot("comics",Vector3(-2.1,0,4.4),1.1,"Read your own comic")
 spot("shop",Vector3(-4.7,0,4.5),1.5,"Shop   /   Ines")
 spot("cat",Vector3(3.6,0,3.3),1.0,"Pet the cat")

func tick(dt):
 clock+=dt
 light()
 var eye=get_viewport().get_camera_3d()
 if eye:
  var at=eye.global_position-ORIGIN
  for w in walls:w[0].visible=(at-w[1]).dot(w[2])>.06
  var playing=eye==game.hero.camera
  for n in people:n.visible=not playing or n.position.distance_to(Vector3(at.x,n.position.y+minf(1.5,absf(at.y-n.position.y)),at.z))>1.3
  var head=game.hero.position-ORIGIN+Vector3.UP*1.3
  for t in tall:t[0].visible=(t[3]==null or t[3][0].visible) and (not playing or not t[2].intersects_segment(t[1]*at,t[1]*head))
 for n in people:
  n.set_tier(0)
  n.tick(dt)
