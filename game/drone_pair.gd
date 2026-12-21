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
 active=true
 hero.controls.vibrate()
 if info.hp[i]==0:
  drones[i].hide()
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
     hero.fx.bolt(hero.visual.hand("L"),n.position,true)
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
