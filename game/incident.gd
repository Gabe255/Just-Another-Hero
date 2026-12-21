extends Node3D
signal landed(at,move)
signal notice(text)
signal checkpoint
var info={"hp":[4,4],"rescued":false,"reported":false,"closed":false}
var drones=[]
var labels=[]
var timers=[1.4,2.2]
var block
var hero
var courier
var dispatch
var delivery
var eta=7.0
var active=false
var age=0.0
var stun=[0.0,0.0]
var status_lights=[]
var status_materials=[]
var pulses=[0.0,0.0]

func setup(world,h,saved):
 block=world
 hero=h
 if not saved.is_empty(): info=saved.duplicate(true)
 for s in [-1,1]:
  var drone=block.box(self,Vector3(s*3,1.7,-13),Vector3(1.3,.66,.7),"ef3159")
  var strip=block.box(drone,Vector3(0,0,.38),Vector3(.66,.16,.1),"ffed72")
  var lamp=StandardMaterial3D.new()
  lamp.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  lamp.albedo_color=Color("ffed72")
  strip.material_override=lamp
  status_lights.append(strip)
  status_materials.append(lamp)
  labels.append(block.tag(drone,Vector3(0,.82,0),""))
  drones.append(drone)
  drone.visible=info.hp[drones.size()-1]>0
 courier=block.box(self,Vector3(2,.72,-17),Vector3(.55,1.44,.5),"ffcb44")
 block.box(courier,Vector3(0,.94,0),Vector3(.42,.42,.42),"9d623f")
 delivery=block.box(self,Vector3(2,.38,-16.4),Vector3(2,.76,.5),"cb585c")
 delivery.visible=not info.rescued
 block.tag(courier,Vector3(0,2.1,0),"COURIER","fff292")
 dispatch=block.box(self,Vector3(-5,.82,-30),Vector3(2.3,1.6,4),"f6ffff")
 block.box(dispatch,Vector3(0,.88,0),Vector3(1.8,.2,.43),"2878ff")
 block.tag(dispatch,Vector3(0,2.2,0),"CITY MEDICS", "79ffda")
 dispatch.visible=info.reported
 if info.closed: eta=0
 hero.attack.connect(hit)

func report():
 if info.reported: return
 info.reported=true
 dispatch.visible=true
 notice.emit("CityWatch   /   Medics dispatched to the crossing.")
 checkpoint.emit()

func nearest(limit):
 var candidate=-1
 var aim=-hero.pivot.global_basis.z
 for i in 2:
  if info.hp[i]<=0: continue
  var d=drones[i].position-hero.position-Vector3.UP
  if d.length()>limit: continue
  if d.normalized().dot(aim)<(0.12 if hero.controls.cfg.assists.get("combat targeting",true) else .94) and d.length()>3: continue
  if hero.ray(hero.position+Vector3.UP*1.45,drones[i].position): continue
  candidate=i
  limit=d.length()
 return candidate

func hit(kind):
 var i=nearest(18 if kind=="blast" else 3.6)
 var start=hero.visual.hand(hero.combat.hand())
 var end=drones[i].position if i>=0 else start-hero.pivot.global_basis.z*(12 if kind=="blast" else 2)
 if kind=="blast":hero.fx.bolt(start,end,hero.origin==0)
 if i<0:return
 var finish=hero.combat.move=="Launcher"
 landed.emit(end,"Blast" if kind=="blast" else hero.combat.move)
 if kind=="strike":
  stun[i]=.56 if finish else .14
  if finish:
   drones[i].position.y+=.92
   for other in 2:
    if other!=i and drones[other].position.distance_to(end)<5:stun[other]=.6
  notice.emit(hero.combat.move.to_upper()+"   /   "+str(["Jab","Cross","Launcher"].find(hero.combat.move)+1)+" of 3")
 hero.fx.impact(end,.98 if finish else .46)
 var strength=hero.TUNING[hero.origin].damage-1
 damage(i,1 if kind=="blast" else strength+(2 if finish else 0))

func beam(a,b,color):
 if a.distance_to(b)<.01:return
 var trail=block.box(self,(a+b)/2,Vector3(.13,.13,a.distance_to(b)),color)
 trail.look_at(b,Vector3.RIGHT if abs((b-a).normalized().y)>.99 else Vector3.UP)
 var tween=create_tween()
 tween.tween_property(trail,"scale",Vector3(.05,.05,1),.14)
 tween.tween_callback(trail.queue_free)

func damage(i,amount):
 info.hp[i]=max(0,info.hp[i]-amount)
 pulses[i]=.22
 active=true
 hero.controls.vibrate()
 if info.hp[i]==0:
  drones[i].hide()
  notice.emit("Drone offline")
 checkpoint.emit()

func objective():
 if info.closed:return "Patrol complete"
 if not info.rescued and hero.position.distance_to(courier.position)<3: return hero.controls.hint("use")+"   Lift the fallen barrier"
 if info.hp.max()>0:return "Stop the cargo theft   /   %d drones" % (int(info.hp[0]>0)+int(info.hp[1]>0))
 if not info.rescued:return "Free the courier   /   %d m" % hero.position.distance_to(courier.position)
 if not info.reported:return hero.controls.hint("phone")+"   Call CityWatch for medics"
 return "Medics arriving   /   %d s" % ceil(eta)

func tick(dt):
 age+=dt
 if info.reported:
  eta=max(0,eta-dt)
  dispatch.position.z=-16-eta*2
 if info.rescued:
  courier.position=courier.position.move_toward(Vector3(-3,.72,-16),dt*2)
 if info.closed:return
 if hero.position.distance_to(Vector3(0,0,-13))<17:active=true
 if Input.is_action_just_pressed("use") and not info.rescued and hero.position.distance_to(courier.position)<3:
  info.rescued=true
  delivery.hide()
  notice.emit("Courier   /   I can walk. Can you get someone to check my arm?")
  checkpoint.emit()
 for i in 2:
  if info.hp[i]<=0:continue
  var n=drones[i]
  var delta=hero.position+Vector3.UP-n.position
  var distance=delta.length()
  pulses[i]=maxf(0.0,float(pulses[i])-dt)
  var state="Standby"
  var color=Color("ffed72")
  if active and distance<=23:
   state="Alert"
   color=Color("ff9955")
   if stun[i]>0:
    state="Staggered"
    color=Color("73eaff")
   elif timers[i]<=.65:
    state="Warning"
    color=Color("ff5272")
  status_materials[i].albedo_color=Color.WHITE if pulses[i]>0 else color
  labels[i].modulate=color
  labels[i].text="DRONE %d / %d   •   %s"%[int(info.hp[i]),4,state]
  if not active or distance>23:continue
  if stun[i]>0:
   stun[i]-=dt
   labels[i].text="STAGGERED / %d HP"%int(info.hp[i])
   continue
  timers[i]-=dt
  if timers[i]>.65:
   if distance>2.7:n.position+=delta.normalized()*dt*(3.6 if i==0 else 2.7)
   n.position.y=clamp(n.position.y,1.45,9)
  else:
   labels[i].text="!   INCOMING   !"
  if timers[i]<=0:
   timers[i]=2.7
   if distance<9 and not hero.ray(n.position,hero.position+Vector3.UP*1.45):
    beam(n.position,hero.position+Vector3.UP,"ff4060")
    if hero.guard and hero.parry>0: damage(i,2)
    else: hero.hit(14)
 if info.rescued and info.reported and eta<=0 and info.hp.max()==0:
  info.closed=true
  checkpoint.emit()
