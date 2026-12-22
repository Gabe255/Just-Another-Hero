extends Node3D
## Pigeons that burst into the air when you charge past, and dogs out on their walks. You can pet the dogs.
## Nothing here can be hurt: no colliders, never a target.
const PACK=preload("res://assets/city/Animals.glb")
# where a flock sits (dropped onto whatever is there) and how many birds
const FLOCKS=[[Vector3(-30.5,9,-58.5),9],[Vector3(-3,9,66),8],[Vector3(-10.2,4,29.5),6],[Vector3(18,60,-32),7],[Vector3(-19,60,9),6],[Vector3(19,60,21),6],
 [Vector3(104,9,8),8],[Vector3(-82,9,92),8],[Vector3(82,9,-112),6],[Vector3(45.6,4,-14),5],[Vector3(-24,9,96),8],[Vector3(80,9,84),5],[Vector3(-82,9,-4),7]]
# owner, name, coat, length, leg, size
const DOGS=[["Marcus","Noodle","d59a52",1.0,1.0,1.0],["Greta","Mister Pickles","8a4b2c",1.45,.55,.82],["Leila","Comet","3a3f55",1.08,1.15,1.12],["Zara","Waffles","f1e6cf",1.0,.95,.95]]
const PRAISE=["%s doesn't do that for just anybody.","Oh, you've got a friend for life now.","%s has excellent taste in heroes.","Careful. %s will expect this every day."]
var game
var sit=MultiMeshInstance3D.new()
var air=MultiMeshInstance3D.new()
var flocks=[]
var dogs=[]
var clock=0.0
var petting=0.0
var friend

func setup(g):
 game=g
 var parts={}
 var pack=PACK.instantiate()
 for n in pack.find_children("*","MeshInstance3D",true,false):parts[str(n.name)]=n.mesh
 pack.free()
 var total=0
 for f in FLOCKS:total+=f[1]
 for pair in [[sit,"Pigeon",false],[air,"PigeonFly",true]]:
  var m=MultiMesh.new()
  m.transform_format=MultiMesh.TRANSFORM_3D
  m.use_colors=true # unused, but the web renderer reads junk without it
  m.use_custom_data=true
  m.mesh=parts[pair[1]]
  m.instance_count=total
  for i in total:
   m.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ZERO),Vector3.ZERO))
   m.set_instance_color(i,Color.WHITE)
  m.custom_aabb=AABB(Vector3(-130,-1,-130),Vector3(260,90,260))
  pair[0].multimesh=m
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://assets/city/bird.gdshader")
  mat.set_shader_parameter("fly",pair[2])
  pair[0].material_override=mat
  pair[0].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(pair[0])
 var rng=RandomNumberGenerator.new()
 rng.seed=88
 var id=0
 for f in FLOCKS:
  var birds=[]
  for k in f[1]:
   var a=rng.randf()*TAU
   birds.append({"id":id,"spot":Vector3(cos(a),0,sin(a))*rng.randf_range(.3,2.1),"p":Vector3.ZERO,"yaw":rng.randf()*TAU,"v":Vector3.ZERO,"t":rng.randf()*3,"peck":0.0})
   id+=1
  flocks.append({"at":f[0],"ready":false,"state":"down","t":0.0,"birds":birds,"near":false})
 for d in DOGS:
  for n in game.city.crowd:if n.id==d[0]:dogs.append(dog(d,n,parts))
 game.hero.cue.connect(func(sound):if sound in ["slam","boom","heavy"]:startle(game.hero.position,13))

func dog(info,owner_npc,parts):
 var root=Node3D.new()
 add_child(root)
 var coat=game.block.borough.enamel(info[2]).duplicate()
 var ink=ShaderMaterial.new()
 ink.shader=preload("res://assets/art/shaders/comic_outline.gdshader")
 coat.next_pass=ink
 var piece=func(id,p,parent):
  var m=MeshInstance3D.new()
  m.mesh=parts[id]
  m.material_override=coat
  m.visibility_range_end=48
  parent.add_child(m)
  m.position=p
  return m
 var trunk=Node3D.new()
 root.add_child(trunk)
 var body=piece.call("DogBody",Vector3.ZERO,trunk)
 body.scale.z=info[3]
 var d={"name":info[1],"owner":owner_npc,"root":root,"trunk":trunk,"legs":[],"phase":0.0,"sit":0.0,"joy":0.0,"leg":info[4],"long":info[3],"side":1.0,"check":0.0}
 d.head=piece.call("DogHead",Vector3(0,.56,.3*info[3]),trunk)
 d.tail=piece.call("DogTail",Vector3(0,.5,-.31*info[3]),trunk)
 for z in [1,-1]:
  for s in [-1,1]:d.legs.append(piece.call("DogLeg",Vector3(s*.08,.39,z*.2*info[3]),root))
 for l in d.legs:l.scale.y=info[4]
 root.scale=Vector3.ONE*info[5]
 var rope=MeshInstance3D.new()
 rope.mesh=BoxMesh.new()
 rope.mesh.size=Vector3(.016,.016,1)
 var red=StandardMaterial3D.new()
 red.albedo_color=Color("c9333f")
 rope.material_override=red
 rope.visibility_range_end=30
 rope.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(rope)
 d.rope=rope
 root.position=owner_npc.position
 return d

func startle(at,reach):
 for f in flocks:
  if f.near and f.state in ["down","landing"] and f.at.distance_to(at)<reach:scatter(f,at)

func scatter(f,from):
 f.state="up"
 f.t=0.0
 game.sfx.play("flutter",1.0,-4)
 for b in f.birds:
  var out=(b.p-from)*Vector3(1,0,1)
  out=(out.normalized() if out.length()>.1 else Vector3.RIGHT).rotated(Vector3.UP,randf_range(-.7,.7))
  b.v=out*randf_range(4,7)+Vector3.UP*randf_range(3.5,6.5)
  b.t=randf_range(0,.18) # they don't all go at once

func put(b,flying,shown=true):
 var none=Transform3D(Basis.from_scale(Vector3.ZERO),b.p)
 var here=Transform3D(Basis(Vector3.UP,b.yaw)*Basis.from_scale(Vector3.ONE*1.25),b.p)
 sit.multimesh.set_instance_transform(b.id,here if shown and not flying else none)
 air.multimesh.set_instance_transform(b.id,here if shown and flying else none)
 if flying:air.multimesh.set_instance_custom_data(b.id,Color(fposmod(b.id*.37,1.0),0,0))
 else:sit.multimesh.set_instance_custom_data(b.id,Color(b.peck,0,0))

func tick(dt):
 clock+=dt
 var h=game.hero
 if petting>0:
  petting-=dt
  if h.velocity.length()>1.2 or not h.is_on_floor():petting=0
  if petting<=0:
   h.visual.position.y=0
   friend=null
 if game.city.inside.place!="":
  if visible:hide()
  return
 show()
 birds(dt,h)
 for d in dogs:walk(d,dt,h)

func birds(dt,h):
 var speed=h.velocity.length()
 for f in flocks:
  var gap=f.at.distance_to(h.position)
  var near=gap<60 or f.state=="up"
  if not near:
   if f.near:
    f.near=false
    for b in f.birds:put(b,false,false)
   continue
  if not f.ready:
   var hit=h.ray(f.at,f.at+Vector3.DOWN*70)
   f.at=hit.position if hit else f.at*Vector3(1,0,1)
   for b in f.birds:b.p=f.at+b.spot
   f.ready=true
  f.near=true
  f.t+=dt
  match f.state:
   "down":
    if gap<(1.3 if h.sneak else 2.6+speed*.34):scatter(f,h.position)
    for b in f.birds:
     b.t-=dt
     var goal=f.at+b.spot
     var d=goal-b.p
     if d.length()>.04:
      b.p+=d.normalized()*minf(d.length(),dt*.7)
      b.yaw=lerp_angle(b.yaw,atan2(d.x,d.z),minf(1,dt*8))
      b.p.y=f.at.y+absf(sin(clock*13+b.id))*.02
     if b.t<=0:
      b.t=randf_range(.5,2.4)
      if randf()<.3:b.spot=(b.spot+Vector3(randf_range(-.6,.6),0,randf_range(-.6,.6))).limit_length(2.3)
     b.peck=move_toward(b.peck,1.0 if fmod(clock*1.3+b.id*.61,2.6)<.7 and fmod(clock*4+b.id,1.0)<.6 else 0.0,dt*7)
     put(b,false)
   "up":
    for b in f.birds:
     b.t-=dt
     if b.t>0:
      put(b,false)
      continue
     b.p+=b.v*dt
     b.v.y=move_toward(b.v.y,1.4,dt*1.6)
     b.yaw=atan2(b.v.x,b.v.z)
     put(b,true,f.t<5.5)
    if f.t>14 and gap>16:
     f.state="landing"
     f.t=0
     for b in f.birds:b.v=Vector3(randf_range(-9,9),randf_range(8,13),randf_range(-9,9))
   "landing":
    var k=minf(1,f.t/2.6)
    for b in f.birds:
     var was=b.p
     b.p=f.at+b.spot+b.v*pow(1-k,1.6)
     if was!=b.p:b.yaw=lerp_angle(b.yaw,atan2(b.p.x-was.x,b.p.z-was.z),.2)
     put(b,k<1)
    if k>=1:f.state="down"
    elif gap<4+speed*.3:scatter(f,h.position)

func walk(d,dt,h):
 var o=d.owner
 var near=o.visible and o.position.distance_to(h.position)<60
 d.root.visible=near
 d.rope.visible=near
 if not near:
  d.root.position=o.position
  return
 var r=d.root
 d.check-=dt
 if d.check<=0: # walk on the side that isn't a wall
  d.check=.5
  var from=o.position+Vector3.UP*.4
  for s in [d.side,-d.side]:
   if h.ray(from,from+o.basis*Vector3(1.2*s,0,-.55)).is_empty():
    d.side=s
    break
 var goal=o.position+o.basis*Vector3(.72*d.side,0,-.55)
 var to=(goal-r.position)*Vector3(1,0,1)
 if to.length()>6:r.position=goal
 var v=0.0
 if d==friend:
  var look=(h.position-r.position)*Vector3(1,0,1)
  r.rotation.y=lerp_angle(r.rotation.y,atan2(look.x,look.z),1-exp(-dt*9))
 elif to.length()>.12:
  v=minf(to.length()*3.0,4.6)
  r.position+=to.normalized()*minf(v*dt,to.length())
  r.rotation.y=lerp_angle(r.rotation.y,atan2(to.x,to.z) if to.length()>.3 else o.rotation.y+PI,1-exp(-dt*7))
 r.position.y=o.position.y
 d.phase+=dt*(4+v*5.2)*(1.35 if d.leg<.8 else 1.0)
 d.sit=move_toward(d.sit,1.0 if v<.15 else 0.0,dt*(1.2 if d!=friend else 4.0))
 d.joy=move_toward(d.joy,1.0 if d==friend or h.position.distance_to(r.position)<3 else 0.0,dt*3)
 var s=smoothstep(0,1,d.sit)
 var go=minf(1,v/1.2)
 var low=(1-d.leg)*.36
 var hop=absf(sin(clock*9))*.09*(1.0 if d==friend and petting>1.0 else 0.0)
 d.trunk.position=Vector3(0,-low-s*.11+absf(sin(d.phase))*.018*go+hop,0)
 d.trunk.rotation.x=-.42*s
 for i in 4:
  var l=d.legs[i]
  var front=i<2
  var swing=sin(d.phase+(0.0 if i in [0,3] else PI))*.62*go
  l.position.y=.39-low+hop+(.05*s if front else -.22*s)
  l.position.z=(.2 if front else -.2)*d.long-(.03*s if front else 0.0)
  l.rotation.x=swing if front else lerpf(swing,-1.45,s)
 d.tail.rotation.z=sin(clock*(9+9*d.joy))*(.25+.5*d.joy)
 var turn=0.0
 var nod=.42*s+(.35 if fmod(clock+d.long*3,7.0)<1.6 and d.joy<.1 and s<.5 else 0.0)
 if d.joy>.05:
  var look=r.to_local(h.position+Vector3.UP*1.1)-Vector3(0,.6,.3)
  turn=clampf(atan2(look.x,maxf(look.z,.2)),-1.1,1.1)*d.joy
  nod=lerpf(nod,.42*s-.35,d.joy)
 d.head.rotation=d.head.rotation.lerp(Vector3(nod,turn,sin(clock*2.1)*.12*d.joy),1-exp(-dt*7))
 var hand=o.position+o.basis*Vector3(.3*d.side,.84,-.12)
 var neck=d.trunk.to_global(d.head.position+Vector3(0,-.02,-.08))
 d.rope.global_transform=Transform3D(Basis.looking_at(neck-hand,Vector3.UP)*Basis.from_scale(Vector3(1,1,hand.distance_to(neck))),(hand+neck)*.5)

func near():
 if petting>0:return null
 for d in dogs:
  if d.root.visible and d.owner.state!="flee" and d.root.position.distance_to(game.hero.position)<1.25:return d
 return null

func pet(d):
 if d==null:return
 var h=game.hero
 var data=game.city.data
 friend=d
 petting=2.4
 h.visual.gesture.start("pet")
 h.velocity=Vector3.ZERO
 var look=d.root.position-h.position
 h.visual.rotation.y=atan2(-look.x,-look.z)
 game.sfx.play("woof",1.0 if d.leg>.8 else 1.35,-3)
 data.pets=int(data.pets)+1
 d.owner.state="talk"
 d.owner.focus=h.position
 d.owner.timer=3.4
 var line=PRAISE[data.pets%PRAISE.size()]
 d.owner.say(line%d.name if "%s" in line else line,3.2)
 if int(data.petted.get(d.name,0))!=int(data.day):
  data.petted[d.name]=int(data.day)
  if not h.civilian:
   data.fans=int(data.fans)+2
   game.notify("%s approves. Somebody filmed it. +2 fans"%d.name)
 if data.pets==10:game.notify("Ten pets. The dogs of Westbrook have voted, and it's unanimous.")

func _process(dt):
 if petting<=0 or friend==null or game.page!="":return
 game.cutscene.pose(game.hero.visual,"kneel",dt)
 game.hero.visual.position.y=lerpf(game.hero.visual.position.y,-.44,1-exp(-dt*10))
