extends Node3D
signal landed(at,move)
signal notice(text)
signal checkpoint
signal destroyed(at)
var info={"hp":[4,4],"rescued":false,"reported":false,"closed":false}
var drones=[]
var timers=[1.4,2.2]
var block
var hero
var active=false
var age=0.0
var stun=[0.0,0.0]
var stagger=[Vector3.ZERO,Vector3.ZERO]

var ceiling=9.0

func deploy(world,h,positions):
 block=world
 hero=h
 for pos in positions:
  var drone=preload("res://sentinel.gd").new()
  add_child(drone)
  drone.setup(block)
  drones.append(drone)
  drone.position=pos
  drone.visible=info.hp[drones.size()-1]>0
 hero.attack.connect(hit)

func threat(i):
 if not active or info.hp[i]<=0 or timers[i]>.65 or stun[i]>0:return false
 var p=drones[i].position
 return p.distance_to(hero.position+Vector3.UP)<9 and not hero.ray(p,hero.position+Vector3.UP*1.45)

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
 if i<0 and info.closed:return
 var start=hero.visual.hand(hero.combat.hand())
 var end=drones[i].position if i>=0 else start-hero.pivot.global_basis.z*(12 if kind=="blast" else 2)
 var move=hero.combat.move
 if kind=="blast":
  hero.fx.bolt(start,end,hero.origin==0)
  if move=="Pulse":hero.fx.bolt(hero.visual.hand("L"),end,hero.origin==0)
 if i<0:return
 var heavy=move in ["Counter","Comet","Launcher","Pulse"]
 landed.emit(end,move)
 var strength=hero.TUNING[hero.origin].damage-1
 var amount=1 if kind=="blast" else strength
 if heavy:
  amount+=2 if move=="Launcher" else 1
  stun[i]=.56
  # Only nearby unobstructed drones stagger. A crowd-control hit pays out once.
  if move in ["Launcher","Pulse"]:
   var other=1-i
   var neighbor=drones[other].position
   if info.hp[other]>0 and neighbor.distance_to(end)<5 and not hero.ray(end,neighbor):
    stun[other]=maxf(stun[other],.6)
 elif kind=="strike":stun[i]=maxf(stun[i],.14)
 var away=(end-hero.position-Vector3.UP).normalized()
 stagger[i]=Vector3.UP*1.12 if move=="Launcher" else away*(.58 if heavy else .19)
 hero.fx.impact(end,.98 if heavy else .46)
 damage(i,amount,move)

func beam(a,b,color):
 if a.distance_to(b)<.01:return
 var trail=block.box(self,(a+b)/2,Vector3(.13,.13,a.distance_to(b)),color)
 trail.look_at(b,Vector3.RIGHT if abs((b-a).normalized().y)>.99 else Vector3.UP)
 var tween=create_tween()
 tween.tween_property(trail,"scale",Vector3(.05,.05,1),.14)
 tween.tween_callback(trail.queue_free)

func damage(i,amount,move=""):
 info.hp[i]=max(0,info.hp[i]-amount)
 active=true
 hero.controls.vibrate()
 if info.hp[i]==0:
  if move in ["Launcher","Counter","Comet","Pulse"]:
   # The defeated drone is untargetable immediately. Only its shell follows the arc.
   var drone=drones[i]
   var shell=drone.body
   var launch=Vector3.UP*1.7 if move=="Launcher" else stagger[i]*1.7+Vector3.UP*.42
   if hero.ray(drone.position,drone.position+launch):launch=Vector3.ZERO
   var finish=create_tween().set_parallel()
   finish.tween_property(shell,"global_position",drone.position+launch,.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
   finish.tween_property(shell,"rotation:x",TAU,.26)
   finish.tween_property(shell,"scale",Vector3.ONE*.02,.16).set_delay(.1)
   finish.chain().tween_callback(drone.hide)
  else:drones[i].hide()
  hero.fx.impact(drones[i].position,1.5)
  debris(drones[i].position)
  destroyed.emit(drones[i].position)
 checkpoint.emit()

func update_drones(dt):
 age+=dt
 for i in 2:
  if info.hp[i]<=0:continue
  var n=drones[i]
  var delta=hero.position+Vector3.UP-n.position
  if Vector2(delta.x,delta.z).length()>.05:n.rotation.y=atan2(delta.x,delta.z)
  var distance=delta.length()
  n.update_pose(age,i,stun[i],threat(i))
  n.body.position=Vector3.UP*n.body.position.y+n.basis.inverse()*stagger[i]
  stagger[i]*=exp(-dt*12.)
  if not active or distance>23:continue
  if stun[i]>0:
   stun[i]-=dt
   continue
  timers[i]-=dt
  if timers[i]>.65:
   if distance>2.7 and not hero.ray(n.position,n.position+delta.normalized()*1.1):
    n.position+=delta.normalized()*dt*(3.6 if i==0 else 2.7)
   n.position.y=clamp(n.position.y,1.45,ceiling)
  if timers[i]<=0:
   timers[i]=2.7
   if distance<9 and not hero.ray(n.position,hero.position+Vector3.UP*1.45):
    beam(n.position,hero.position+Vector3.UP,"ff4060")
    if hero.guard and hero.parry>0:
     hero.fx.bolt(hero.visual.hand("L"),n.position,hero.origin==0)
     stun[i]=.9
     landed.emit(n.position,"Parry")
     damage(i,2)
    else: hero.hit(14)

# Wreck: a handful of panels tumble out under gravity and shrink away.
func debris(at):
 for k in 9:
  var piece=block.box(self,at,Vector3(randf_range(.12,.3),randf_range(.05,.12),randf_range(.12,.3)),["20263a","e8413a","ffd24a"][k%3])
  var v=Vector3(randf_range(-4,4),randf_range(3,7),randf_range(-4,4))
  var spin=Vector3(randf_range(-9,9),randf_range(-9,9),randf_range(-9,9))
  var tween=create_tween()
  tween.tween_method(func(t):
   if is_instance_valid(piece):
    piece.position=at+v*t+Vector3.DOWN*4.9*t*t
    piece.rotation=spin*t
    piece.scale=Vector3.ONE*clampf(1.6-t*1.3,0,1)
  ,0.0,1.2,1.2)
  tween.tween_callback(piece.queue_free)
