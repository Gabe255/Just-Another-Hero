extends "res://drone_pair.gd"
var courier
var dispatch
var delivery
var eta=7.0

func setup(world,h,saved):
 if not saved.is_empty():info=saved.duplicate(true)
 deploy(world,h,[Vector3(-3,1.7,-13),Vector3(3,1.7,-13)])
 courier=preload("res://npc.gd").new()
 add_child(courier)
 courier.setup(818,"Courier")
 courier.position=Vector3(2,0,-17)
 courier.state="sit"
 courier.focus=Vector3(0,0,0)
 courier.timer=1e8
 delivery=block.box(self,Vector3(2,.38,-16.4),Vector3(2,.76,.5),"cb585c")
 delivery.visible=not info.rescued
 dispatch=block.box(self,Vector3(-5,.82,-30),Vector3(2.3,1.6,4),"f6ffff")
 block.box(dispatch,Vector3(0,.88,0),Vector3(1.8,.2,.43),"2878ff")

 dispatch.visible=info.reported
 if info.closed: eta=0

func report():
 if info.reported: return
 info.reported=true
 dispatch.visible=true
 notice.emit("CityWatch   /   Medics dispatched to the crossing.")
 checkpoint.emit()

func objective():
 if info.closed:return "Patrol complete"
 if not info.rescued and hero.position.distance_to(courier.position)<3: return "Lift the fallen barrier"
 if info.hp.max()>0:return "Take down both drones" if info.hp.min()>0 else "Take down the last drone"
 if not info.rescued:return "Free the courier"
 if not info.reported:return "Call CityWatch for medics"
 return "Medics arriving   /   %d s" % ceil(eta)

func tick(dt):
 courier.tick(dt)
 if info.reported:
  eta=max(0,eta-dt)
  dispatch.position.z=-16-eta*2
 if info.rescued:
  if courier.state=="sit":courier.go([Vector3(-3,0,-16)],1.2)
  elif courier.path.is_empty():
   courier.state="wait"
   courier.timer=10
 if info.closed:return
 if hero.position.distance_to(Vector3(0,0,-13))<17:active=true
 if Input.is_action_just_pressed("use") and not info.rescued and hero.position.distance_to(courier.position)<3:
  info.rescued=true
  delivery.hide()
  notice.emit("Courier   /   I can walk. Can you get someone to check my arm?")
  checkpoint.emit()
 update_drones(dt)
 if info.rescued and info.reported and eta<=0 and info.hp.max()==0:
  info.closed=true
  checkpoint.emit()
