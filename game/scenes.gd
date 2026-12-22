extends Node3D
## People busy with their own day: a busker, chess in the park, dancers on the Strip, a window washer who waves when you fly by.
## Each scene is only built the first time you come near it, one person per frame, and sleeps when you leave.
## They have no colliders and are never a target. When a crime starts next to them they stop and duck.
const NPC=preload("res://npc.gd")
const PACK=preload("res://assets/city/Street.glb")
const PED="res://assets/street_npcs/%s.glb"
const NEAR=58.0
# at, hours open, sound, people [name, model, offset, facing, act], props [mesh, offset, yaw, tint], solid boxes [offset, size]
const LIST={
 "busker":{"at":Vector3(3.1,0,71.4),"open":[8,24],"sound":"busker",
  "people":[["Remy","PedCommuter",Vector3.ZERO,Vector3.LEFT,"guitar"],["Fan one","PedStudent",Vector3(-3.6,0,-1.1),Vector3(1,0,.3),"listen"],["Fan two","PedCommuter",Vector3(-3.9,0,.9),Vector3(1,0,-.2),"listen"]],
  "props":[["Case",Vector3(-1.1,0,.1),0.0,"ffffff"]],
  "lines":["This one's for whoever keeps catching the buses.","Any requests? I know four songs.","You float, I strum. We all have a thing."]},
 "chess":{"at":Vector3(-9.5,0,73.1),"open":[8,20],
  "people":[["Abel","PedElder",Vector3(0,0,-.82),Vector3.BACK,"chess"],["Rocco","PedElder",Vector3(0,0,.82),Vector3.FORWARD,"chess"]],
  "props":[["Chess",Vector3.ZERO,0.0,"ffffff"]],"solid":[[Vector3(0,.4,0),Vector3(.8,.8,.8)]],
  "lines":["Forty years. He has never once beaten me.","He cheats. Write that down, hero.","Shh. He's about to lose his queen."]},
 "dance":{"at":Vector3(87.7,0,-74),"open":[17,3],"sound":"boombox",
  "people":[["Juno","PedStudent",Vector3(-.5,0,-1.9),Vector3.LEFT,"dance"],["Tavi","PedCommuter",Vector3(-.9,0,0),Vector3.LEFT,"dance"],["Bex","PedJogger",Vector3(-.5,0,1.9),Vector3.LEFT,"dance"]],
  "props":[["Boombox",Vector3(.9,0,0),-PI/2,"ffffff"]],
  "lines":["Hero on the floor! Make some room!","Can you do a backflip? You can FLY, so probably.","Five, six, seven, eight!"]},
 "sweep":{"at":Vector3(10.6,0,-8),"open":[6,12],
  "people":[["Mrs. Park","PedCommuter",Vector3.ZERO,Vector3.LEFT,"sweep"]],"props":[],
  "lines":["You fly over, I sweep under. Teamwork.","Mind the clean part!","Last fight left glass everywhere. I am not mad. I am sweeping."]},
 "washer":{"at":Vector3(-45.95,33,-56),"open":[7,19],
  "people":[["Gus","PedCommuter",Vector3(.05,.1,.5),Vector3.LEFT,"wash"]],
  "props":[["Cradle",Vector3.ZERO,PI/2,"ffffff"]],"solid":[[Vector3(0,.05,0),Vector3(.8,.12,3.2)]],
  "lines":["Morning! You missed a spot. Kidding, I missed it.","Best view in Westbrook and you get it for free!","Please don't sneeze near the ropes."]},
 "painter":{"at":Vector3(-22.3,15.0,-13),"open":[8,20],
  "people":[["Odile","PedCommuter",Vector3(.15,0,1.05),Vector3.FORWARD,"paint"]],
  "props":[["Easel",Vector3.ZERO,0.0,"ffffff"]],
  "lines":["Hold still up there. No? Nobody ever holds still.","You are in the painting now. Small, but heroic.","Everyone looks at the street. The roofs are the good part."]},
 "skate":{"at":Vector3(-20,0,-55.7),"open":[10,21],
  "people":[["Kit","PedStudent",Vector3.ZERO,Vector3.LEFT,"skate"]],"props":[["Board",Vector3.ZERO,0.0,"ffffff"]],
  "lines":["Did you SEE that? Tell me you saw that.","Race you around the fountain. No flying."]},
 "hoops":{"at":Vector3(54.5,0,50),"open":[8,22],
  "people":[["Dre","PedStudent",Vector3(-.7,0,5.3),Vector3.FORWARD,"shoot"],["Nico","PedStudent",Vector3(2.4,0,3.4),Vector3.FORWARD,"rebound"]],
  "props":[["Hoop",Vector3.ZERO,0.0,"ffffff"],["Ball",Vector3(0,.12,3),0.0,"ffffff"]],"solid":[[Vector3(0,1.4,-.7),Vector3(.3,2.8,.3)]],
  "lines":["Next hoop wins. No powers!","My ball, my rules, hero.","You ever dunk from orbit?"]},
 "cart":{"at":Vector3(-9.5,0,-51.6),"open":[9,23],
  "people":[["Big Sal","PedCommuter",Vector3(0,0,-.95),Vector3.BACK,"cook"],["Customer","PedStudent",Vector3(.45,0,1.35),Vector3.FORWARD,"listen"]],
  "props":[["HotCart",Vector3.ZERO,0.0,"ffffff"]],"solid":[[Vector3(0,.6,0),Vector3(1.8,1.2,.9)]],
  "lines":["Hot dogs! Saved the city? Still four dollars!","Extra mustard for extra heroes.","Smell that? That's justice. And onions."]},
 "yoga":{"at":Vector3(124,-.05,72.2),"open":[6,11],
  "people":[["Yogi","PedJogger",Vector3(1.8,0,0),Vector3.LEFT,"yoga"],["Yoga one","PedCommuter",Vector3(-1.2,0,-1.5),Vector3.RIGHT,"yoga"],["Yoga two","PedStudent",Vector3(-1.2,0,1.5),Vector3.RIGHT,"yoga"]],
  "props":[["Mat",Vector3(1.8,0,0),PI/2,"8a5bc8"],["Mat",Vector3(-1.2,0,-1.5),PI/2,"2ba7a5"],["Mat",Vector3(-1.2,0,1.5),PI/2,"ee7b3c"]],
  "lines":["Breathe in. Breathe out. Ignore the superhero.","Tree pose. You there, in the sky, that's cheating."]}}
const YOGA=[{"UpperArm":[-2.95,.12],"ForeArm":[-.05]},{"UpperArm":[0,1.45],"ForeArm":[-.05],"UpLeg.L":[-.95],"Leg.L":[.95],"UpLeg.R":[.55],"Leg.R":[.1],"drop":.2},{"UpperArm":[-2.8,-.1],"ForeArm":[-.5],"UpLeg.L":[-.75,.85],"Leg.L":[2.0]},{"Spine":[1.15],"Spine1":[.5],"UpperArm":[-1.9],"ForeArm":[-.1],"UpLeg":[-.12],"Leg":[.1]}]
var game
var mesh={}
var live={}
var clock=0.0
var swish=0
var shots=0
var throw={} # the player's own shot

func setup(g):
 game=g
 var pack=PACK.instantiate()
 for n in pack.find_children("*","MeshInstance3D",true,false):mesh[str(n.name)]=n.mesh
 pack.free()

func open(info):
 var h=game.city.data.clock/60.0
 var a=info.open[0]
 var b=info.open[1]
 return h>=a and h<b if a<b else h>=a or h<b

func piece(parent,id,tint="ffffff"):
 var m=MeshInstance3D.new()
 m.mesh=mesh[id]
 m.material_override=game.block.borough.enamel(tint)
 m.visibility_range_end=75
 parent.add_child(m)
 return m

func build(id):
 var info=LIST[id]
 var root=Node3D.new()
 add_child(root)
 root.position=info.at
 var s={"id":id,"root":root,"people":[],"props":[],"wait":info.people.duplicate(),"rest":0.0,"scared":false,"born":live.size()}
 for p in info.props:
  var m=piece(root,p[0],p[3])
  m.position=p[1]
  m.rotation.y=p[2]
  s.props.append(m)
 for b in info.get("solid",[]):
  var body=StaticBody3D.new()
  var shape=CollisionShape3D.new()
  shape.shape=BoxShape3D.new()
  shape.shape.size=b[1]
  body.add_child(shape)
  root.add_child(body)
  body.position=b[0]
 if info.has("sound"):
  var a=AudioStreamPlayer3D.new()
  var wav=load("res://assets/audio/%s.wav"%info.sound)
  wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
  wav.loop_end=int(wav.get_length()*wav.mix_rate)
  a.stream=wav
  a.unit_size=5
  a.max_distance=42
  a.volume_db=-7
  root.add_child(a)
  a.position=Vector3.UP
  s.sound=a
 live[id]=s
 return s

func add_person(s):
 var info=s.wait.pop_front()
 var n=NPC.new()
 add_child(n) # people think in world positions, so they don't hang under the scene
 n.setup(700+s.born*7+s.people.size(),info[0],-1,PED%info[1])
 n.position=s.root.position+info[2]
 n.set_tier(0)
 n.traits="chatty"
 n.set_meta("act",info[4])
 n.set_meta("face",info[3])
 n.rotation.y=atan2(-info[3].x,-info[3].z)
 rest(n)
 if info[4]=="guitar":n.set_meta("held",piece(s.root,"Axe"))
 if info[4]=="sweep":n.set_meta("held",piece(s.root,"Broom"))
 if info[4]=="wash":n.set_meta("held",piece(s.root,"Squeegee"))
 s.people.append(n)

func rest(n):
 n.state="sit" if n.get_meta("act")=="chess" else "wait"
 n.timer=1e9
 n.focus=n.position+n.get_meta("face")*4

func tick(dt):
 clock+=dt
 var h=game.hero
 var away=game.city.inside.place!=""
 var danger=game.city.events.danger()
 for id in LIST:
  var info=LIST[id]
  var near=not away and h.position.distance_to(info.at)<NEAR and open(info)
  var s=live.get(id)
  if not near:
   if s and s.root.visible:
    s.root.hide()
    for n in s.people:n.hide()
    if s.has("sound"):s.sound.stop()
   continue
  if s==null:s=build(id)
  if not s.wait.is_empty():add_person(s)
  if not s.root.visible:
   s.root.show()
   for n in s.people:n.show()
  s.scared=not danger.is_empty() and info.at.distance_to(danger[0])<danger[1]+9
  if s.has("sound"):
   if s.scared and s.sound.playing:s.sound.stop()
   elif not s.scared and not s.sound.playing:s.sound.play()
  for i in s.people.size():
   var n=s.people[i]
   if s.scared:
    n.state="react"
    n.traits="nervous"
    n.focus=danger[0]
    n.timer=1.0
   elif n.traits=="nervous":
    n.traits="chatty"
    rest(n)
   n.tick(dt)
   if s.scared:cower(n)
   else:perform(s,n,i,dt)
  if id=="hoops" and not s.scared and s.people.size()==2:hoops(s,dt)
  s.rest-=dt
  if s.rest<=0 and not s.scared and not s.people.is_empty() and not h.civilian and h.position.distance_to(info.at)<11:
   s.rest=26.0
   s.people[0].say(info.lines[randi()%info.lines.size()],3.6)

func cower(n):
 var v=n.visual
 v.position.y-=.3
 v.bend("Spine",.45)
 v.bend("Head",.3)
 for side in [".L",".R"]:
  v.bend("UpLeg"+side,-.95)
  v.bend("Leg"+side,1.35)
  v.bend("Foot"+side,-.35)
  v.bend("UpperArm"+side,-2.1,-.12 if side==".L" else .12)
  v.bend("ForeArm"+side,-1.9)
 if n.has_meta("held"):n.get_meta("held").hide()

# Point a held thing from one place at another; "up" is the way its top looks.
func aim(m,at,to,up):
 var z=(to-at).normalized()
 var x=up.cross(z).normalized()
 m.global_transform=Transform3D(Basis(x,z.cross(x),z),at)
 m.show()

func perform(s,n,i,dt):
 var v=n.visual
 var t=clock+i*.13
 var f=-n.global_basis.z
 match n.get_meta("act"):
  "guitar":
   var b=clock*92/60*PI
   v.position.y-=.025*absf(sin(b))
   v.bend("Spine",.05+.03*sin(b))
   v.bend("Spine1",.05,.05*sin(b*.5))
   v.bend("Head",.2+.09*sin(b*2),.06*sin(b*.5),.28)
   v.bend("UpperArm.L",-.62,.5)
   v.bend("ForeArm.L",-1.5)
   v.bend("UpperArm.R",.12,-.34)
   v.bend("ForeArm.R",-1.42+.17*sin(clock*92/60*TAU*2))
   v.bend("Leg.R",.12+.1*maxf(0,sin(b*2)))
   var hold=v.hand("R")+f*.05
   aim(n.get_meta("held"),hold,v.hand("L")+f*.02,(f+Vector3.UP*.25).normalized())
  "listen":
   var b=clock*92/60*PI+i
   var clap=smoothstep(.2,.6,sin(clock*.23+i*2.1))
   v.bend("Spine1",0,.06*sin(b))
   v.bend("Head",.08*sin(b*2),.05*sin(b),0)
   for k in [-1,1]:
    var side=".L" if k==1 else ".R"
    v.bend("UpperArm"+side,-.62*clap,(.04-.22*clap*maxf(0,sin(b*2)))*k)
    v.bend("ForeArm"+side,-1.35*clap-.1)
  "dance":
   var b=clock*108/60*PI
   var bar=int(clock*108/60/8.0)
   var move=(bar+(0 if bar%4==3 else i))%4 # every fourth phrase they fall in step
   var dip=absf(sin(b))
   var spin=clampf(fmod(clock*108/60,8.0)-7.0,0,1)
   n.rotation.y=atan2(-n.get_meta("face").x,-n.get_meta("face").z)+TAU*smoothstep(0,1,spin)*float((bar+i)%2)
   v.position.y-=.09*dip
   v.bend("Hips",0,.1*sin(b))
   v.bend("Head",.12*sin(b*2),-.1*sin(b),0)
   for k in [-1,1]:
    var side=".L" if k==1 else ".R"
    var w=sin(b+(PI if k<0 else 0.0))
    var leg=-.28*dip
    var knee=.62*dip
    var arm=Vector2(-.7,.1)
    var fore=-1.5
    match move:
     0:arm=Vector2(-1.6-.9*w,.15);fore=-.9+.5*w
     1:
      leg-=.75*maxf(0,w)
      knee+=1.0*maxf(0,w)
      arm=Vector2(-.6-.8*w,.05)
     2:arm=Vector2(-2.75,.25+.25*sin(b*.5)*k);fore=-.25-.3*dip
     3:arm=Vector2(-.15,1.25+.25*w);fore=-.5-.9*maxf(0,w)
    v.bend("UpLeg"+side,leg,.1*k)
    v.bend("Leg"+side,knee)
    v.bend("Foot"+side,clampf(-leg-knee,-.6,.4))
    v.bend("UpperArm"+side,arm.x,arm.y*k)
    v.bend("ForeArm"+side,fore)
   v.bend("Spine",.06+(.18*dip if move==1 else 0.0))
   v.bend("Spine1",0,.14*sin(b*(.5 if move==2 else 1.0)),.25*sin(b*.5) if move==3 else 0.0)
  "sweep":
   var k=sin(clock*2.3)
   v.bend("Spine",.24)
   v.bend("Spine1",.1,.04*k,.22*k)
   v.bend("Head",.3,0,.15*k)
   v.bend("UpperArm.L",-.55,-.3)
   v.bend("ForeArm.L",-1.75)
   v.bend("UpperArm.R",-.5,-.12-.12*k)
   v.bend("ForeArm.R",-.55)
   var tip=n.global_position+f*(.72+.1*absf(k))+n.global_basis.x*k*.42+Vector3.UP*(.01+.05*maxf(0,-cos(clock*2.3)))
   var hand=v.hand("R")
   var z=(tip-hand).normalized()
   aim(n.get_meta("held"),tip-z*1.36,tip,f)
  "chess":
   var turn=fmod(clock+i*7.0,14.0)
   var reach=smoothstep(0,.5,turn)*(1-smoothstep(1.2,1.8,turn))
   v.bend("Spine",.24+.14*reach)
   v.bend("Head",.2,.05*sin(clock*.6+i))
   v.bend("UpperArm.R",-.85,.18)
   v.bend("ForeArm.R",-2.25)
   v.bend("UpperArm.L",lerpf(-.35,-1.15,reach),lerpf(.1,-.1,reach))
   v.bend("ForeArm.L",lerpf(-.8,-.3,reach))
  "skate":
   var r=5.7
   var a=clock*.56
   var hop=fmod(clock,6.0)
   var air=maxf(0,1-pow((hop-.45)/.42,2))*.62
   var at=Vector3(cos(a)*r,0,sin(a)*r)
   var go=Vector3(-sin(a),0,cos(a))
   n.position=s.root.position+at+Vector3.UP*(.12+air)
   n.rotation.y=atan2(-go.x,-go.z)+PI/2
   var crouch=.35+.5*smoothstep(1.2,.0,hop)*float(air<.02)+.35*float(air>.02)+.12*sin(clock*1.7)
   v.position.y-=.3*crouch
   v.bend("Spine",.1+.4*crouch)
   v.bend("Spine1",0,0,-.35)
   v.bend("Head",-.1,0,-.95)
   for k in [-1,1]:
    var side=".L" if k==1 else ".R"
    v.bend("UpLeg"+side,-.85*crouch,.3*k)
    v.bend("Leg"+side,1.35*crouch)
    v.bend("Foot"+side,-.45*crouch)
    v.bend("UpperArm"+side,-.2+.15*sin(clock*2+k),(.75+.55*air+.1*sin(clock*1.3+k))*k)
    v.bend("ForeArm"+side,-.35)
   var board=s.props[0]
   board.position=at+Vector3.UP*air
   board.rotation=Vector3(0,atan2(go.x,go.z),TAU*clampf((hop-.12)/.6,0,1) if air>0 else 0.0)
  "paint":
   var dab=sin(clock*5.0)*smoothstep(-.2,.3,sin(clock*.5))
   v.bend("Spine1",.05,.03*sin(clock*.5))
   v.bend("Head",.05,.12*sin(clock*.5),.1)
   v.bend("UpperArm.R",-1.12+.06*dab,-.06+.14*sin(clock*.9))
   v.bend("ForeArm.R",-.62+.12*dab)
   v.bend("UpperArm.L",-.35,.12)
   v.bend("ForeArm.L",-1.55)
  "wash":
   var hero=game.hero.position
   var here=hero.distance_to(n.global_position)
   var hello=here<24 and not game.hero.civilian
   var look=(hero-n.global_position) if hello else n.get_meta("face")
   n.focus=n.global_position+look*Vector3(1,0,1)*3
   n.set_meta("wave",move_toward(n.get_meta("wave",0.0),1.0 if hello else 0.0,dt*2.5))
   var w=smoothstep(0,1,n.get_meta("wave"))
   v.bend("UpperArm.R",lerpf(-1.75+.4*cos(clock*2.2),-.2,w),lerpf(-.12+.4*sin(clock*2.2),-.1,w))
   v.bend("ForeArm.R",-.4)
   v.bend("UpperArm.L",lerpf(-.2,-2.7,w),.18)
   v.bend("ForeArm.L",lerpf(-.4,-.35+.45*sin(clock*8),w))
   var hand=v.hand("R")
   aim(n.get_meta("held"),hand+(n.get_meta("face")*.22 if w<.5 else f*.1),hand+(n.get_meta("face") if w<.5 else f)*3,Vector3.UP)
  "cook":
   var stir=clock*3.2
   v.bend("Spine",.16)
   v.bend("Head",.18 if sin(clock*.4)>0 else -.02)
   v.bend("UpperArm.R",-.95+.1*sin(stir),-.12+.12*cos(stir))
   v.bend("ForeArm.R",-.7)
   v.bend("UpperArm.L",.25,.5)
   v.bend("ForeArm.L",-1.35)
  "yoga":
   var step=clock/6.0
   var a=YOGA[int(step)%4]
   var b=YOGA[(int(step)+1)%4]
   var k=smoothstep(.72,1.0,fmod(step,1.0))
   v.position.y-=lerpf(a.get("drop",0.0),b.get("drop",0.0),k)
   for bone in ["Spine","Spine1","UpperArm.L","UpperArm.R","ForeArm.L","ForeArm.R","UpLeg.L","UpLeg.R","Leg.L","Leg.R"]:
    var one=a.get(bone,a.get(bone.get_slice(".",0),[0.0]))
    var two=b.get(bone,b.get(bone.get_slice(".",0),[0.0]))
    var side=-1.0 if bone.ends_with(".R") else 1.0
    v.bend(bone,lerpf(one[0],two[0],k),lerpf(one[1] if one.size()>1 else 0.0,two[1] if two.size()>1 else 0.0,k)*side)
   v.bend("Head",.35*lerpf(float(a.has("Spine")),float(b.has("Spine")),k))

func arms(v,x,z,fore):
 for k in [-1,1]:
  var side=".L" if k==1 else ".R"
  v.bend("UpperArm"+side,x,z*k)
  v.bend("ForeArm"+side,fore)

const RIM=Vector3(0,3.05,.62)
# One shot every few seconds: bounce, bounce, up, in. They take turns.
func hoops(s,dt):
 var ball=s.props[1]
 if not throw.is_empty():
  my_shot(s,ball,dt)
  return
 var long=5.0
 var who=int(clock/long)%2
 var t=fmod(clock,long)
 var n=s.people[who]
 var v=n.visual
 var other=s.people[1-who].visual
 for p in s.people:p.focus=s.root.to_global(Vector3(0,0,.6))
 var top=n.position-s.root.position+Vector3(0,2.15,-.15)
 if t<2.0:
  var b=absf(cos(t*PI*2.0))
  v.bend("Spine",.22)
  v.bend("UpLeg.L",-.4);v.bend("Leg.L",.6);v.bend("UpLeg.R",-.4);v.bend("Leg.R",.6)
  v.position.y-=.08
  v.bend("UpperArm.R",-.55+.2*b,-.08)
  v.bend("ForeArm.R",-.75-.25*b)
  var hand=s.root.to_local(v.hand("R"))
  ball.position=Vector3(hand.x,lerpf(.12,hand.y-.14,b),hand.z-.05)
 elif t<2.5:
  var k=smoothstep(2.0,2.4,t)
  v.position.y+=.22*maxf(0,1-pow((t-2.42)/.2,2))-.12*(1-k)
  arms(v,lerpf(-.8,-2.75,k),-.08,lerpf(-1.5,-.4,k))
  ball.position=ball.position.lerp(top,minf(1,dt*16))
 elif t<3.45:
  arms(v,-2.7,-.05,-.15-.5*smoothstep(3.0,3.4,t))
  var k=(t-2.5)/.95
  ball.position=top.lerp(RIM,k)+Vector3.UP*5.0*k*(1-k)
  if k>.96 and swish!=int(clock/long):
   swish=int(clock/long)
   game.sfx.play("dash",1.9,-16+minf(0,-game.hero.position.distance_to(s.root.position)*.5))
 else:
  var k=t-3.45
  var goal=s.people[1-who].position-s.root.position+Vector3(0,.12,-.5)
  var fall=3.05-4.9*k*k
  var y=fall if fall>.12 else .12+absf(sin((k-.77)*6.5))*.7*exp(-(k-.77)*1.8)
  ball.position=Vector3(lerpf(0,goal.x,smoothstep(.2,1.5,k)),y,lerpf(.62,goal.z,smoothstep(.2,1.5,k)))
  if k<1.0:
   arms(v,-2.6+.2*sin(clock*13),.3,-.2)
   v.position.y+=.1*absf(sin(clock*9))
 if t<2.5:
  other.position.y-=.1
  other.bend("UpLeg.L",-.45,.15);other.bend("Leg.L",.7);other.bend("UpLeg.R",-.45,-.15);other.bend("Leg.R",.7)
  arms(other,-1.0,.55,-.7+.1*sin(clock*5))

func my_shot(s,ball,dt):
 throw.t+=dt
 var k=throw.t/throw.long
 if k<1:ball.position=throw.from.lerp(throw.to,k)+Vector3.UP*(2.2+throw.long*2.6)*k*(1-k)
 else:
  if not throw.done:
   throw.done=true
   if throw.good:
    shots+=1
    game.sfx.play("success",1.2,-6)
    game.city.data.fans=int(game.city.data.fans)+(1 if not game.hero.civilian else 0)
    s.people[0].say(["Nothing but net!","No WAY.","Okay, okay. Again!","Somebody sign them!"][mini(shots-1,3)],2.6)
    game.notify("Swish!   %d in a row"%shots)
    for n in s.people:n.state="react";n.traits="fan";n.timer=1.8;n.focus=game.hero.position
   else:
    shots=0
    game.sfx.play("hit",1.6,-10)
    s.people[1].say(["Brick!","The rim says no.","Try it from closer."][randi()%3],2.4)
  var f=throw.t-throw.long
  ball.position=throw.to+(Vector3.ZERO if throw.good else throw.off*f*2.4)
  ball.position.y=maxf(.12,throw.to.y-4.9*f*f)
  if f>1.6:
   throw={}
   for n in s.people:
    n.traits="chatty"
    rest(n)

# What the player can do here: [scene, label] or null.
func near():
 var h=game.hero.position
 for id in ["busker","cart","hoops"]:
  var s=live.get(id)
  if s==null or not s.root.visible or s.scared or not s.wait.is_empty():continue
  var d=h.distance_to(s.root.position)
  if id=="busker" and d<2.4:return [id,"Tip Remy $5"]
  if id=="cart" and d<2.6:return [id,"Hot dog $4"]
  if id=="hoops" and throw.is_empty() and game.hero.is_on_floor() and absf(h.x-s.root.position.x)<5.6 and h.z>s.root.position.z+1.0 and h.z<s.root.position.z+10:return [id,"Take a shot"]
 return null

func use(id):
 var data=game.city.data
 var s=live[id]
 var h=game.hero
 match id:
  "busker":
   if data.money<5:
    game.notify("You check your pocket. Lint.")
    return
   data.money-=5
   game.sfx.play("coin" if game.sfx.sounds.has("coin") else "success",1.4,-8)
   data.fans=int(data.fans)+(1 if not h.civilian else 0)
   s.people[0].say(["You're the realest one out here.","That's lunch! Thank you!","I'm naming a song after you."][randi()%3],3)
  "cart":
   if data.money<4:
    s.people[0].say("Four dollars, friend. I got a cart to feed.",3)
    return
   data.money-=4
   h.hp=mini(100,h.hp+25)
   game.sfx.play("success",1.1,-8)
   s.people[0].say(["One Westbrook Special!","Eat it before you fly. Trust me.","Extra onions. You earned it."][randi()%3],3)
   game.notify("Hot dog.   Health +25")
  "hoops":
   var from=s.root.to_local(h.position+Vector3.UP*2.1)
   var far=Vector2(from.x-RIM.x,from.z-RIM.z).length()
   var good=randf()<clampf(1.12-far*.075,.35,.95)
   var off=Vector3(randf_range(-1,1),0,1).normalized()
   throw={"t":0.0,"long":.7+far*.05,"from":from,"to":RIM if good else RIM+off*.26+Vector3.UP*.08,"good":good,"off":off,"done":false}
   h.visual.rotation.y=atan2(from.x-RIM.x,from.z-RIM.z)
   game.sfx.play("dash",1.3,-8)
