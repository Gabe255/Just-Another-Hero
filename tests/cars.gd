extends SceneTree
## Cars have weight: you can stand on them, shove them, throw them into each other, and the street recovers.
var g
var h
var b
var failed=0
func _initialize():call_deferred("run")
func check(ok,name):
 if ok:print("PASS ",name)
 else:
  failed+=1
  print("FAIL ",name)
func wait(k):
 for i in k:await physics_frame
func put(p,yaw=0.0):
 h.position=p
 h.velocity=Vector3.ZERO
 h.visual.rotation.y=yaw
 h.pivot.rotation=Vector3(0,yaw,0)
 h.reset_physics_interpolation()
func run():
 g=load("res://patrol.tscn").instantiate()
 g.profile.path="user://cars-%d.json"%Time.get_ticks_usec()
 root.add_child(g)
 await wait(20)
 g.start(0)
 g.tutorial.hide()
 h=g.hero
 b=g.block
 g.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
 g.city.events.cool=9999
 await wait(10)
 var car=b.parked[1]
 var home=car.transform
 # Solid.
 put(car.position+Vector3(0,2.2,0))
 await wait(50)
 check(h.is_on_floor() and h.position.y>1,"you can stand on a car (%.2f)"%h.position.y)
 put(car.position+Vector3(-3,-.43,0))
 h.velocity=Vector3(5,0,0)
 for i in 40:
  h.velocity=Vector3(5,0,0)
  h.move_and_slide()
 check(h.position.x<car.position.x-1.1,"and you can't walk through one")
 check(not car.loose and car.transform.is_equal_approx(home),"walking into it doesn't move it")
 # A light hit rocks it, a heavy one sends it.
 put(car.position+Vector3(-1.9,-.43,0),-PI/2)
 h.combat.move="Jab"
 g.on_attack("strike")
 h.combat.clear()
 await wait(70)
 var light=car.position.distance_to(home.origin)
 check(light>.1 and light<3,"a jab shoves it (%.1f m)"%light)
 g.block.tidy() # it ended up against the shopfront; hit it out into the road
 await wait(2)
 put(car.position+Vector3(1.9,-.43,0),PI/2)
 h.combat.move="Launcher"
 var before=car.position
 g.on_attack("strike")
 h.combat.clear()
 await wait(90)
 check(car.position.distance_to(before)>light+1,"a launcher sends it (%.1f m)"%car.position.distance_to(before))
 # Tow truck.
 put(Vector3(0,30,-90))
 h.flying=true
 await wait(5)
 check(car.transform.is_equal_approx(home) and not car.loose,"it's back in its spot once you leave")
 h.flying=false
 # Pile-up: one thrown car wakes the next.
 var two=b.parked[0]
 put(Vector3(0,.1,14))
 await wait(3)
 car.position=two.position+Vector3(0,.8,9) # along the kerb, clear of the lanes
 var way=(two.position-car.position).normalized()
 car.knock(way*24,car.global_position)
 await wait(60)
 check(two.loose,"a thrown car knocks the next one along")
 b.tidy()
 await wait(3)
 check(b.wild.is_empty() and two.position.distance_to(two.get_meta("home",two.transform).origin)<.1,"a restart puts them all back")
 # Leave one in the road and the traffic queues behind it.
 var van=b.cars[1]
 var lane=van.lane
 for other in b.cars:if other!=van and other.lane==lane:other.position.z=(20+b.cars.find(other)%3*6)*lane
 van.position.z=-24*lane
 car.knock(Vector3.ZERO,car.global_position)
 car.position=Vector3(4.75*lane,.55,-10*lane)
 put(Vector3(0,.1,30))
 await wait(130)
 check(absf(van.position.z-car.position.z)>4.6 and absf(van.position.z-car.position.z)<6.5,"traffic queues behind a dumped car (%.1f m)"%absf(van.position.z-car.position.z))
 b.tidy()
 # Ride a cab on its roof, and stay on the street when it goes round again.
 var ride=b.cars[4]
 ride.position.z=20*ride.lane
 put(ride.position+Vector3(0,1.15,0))
 await wait(40)
 check(h.is_on_floor() and h.position.y>1 and absf(h.position.z-ride.position.z)<1.5,"you can ride on a roof")
 var jump=0.0
 var at=h.position
 for i in 120:
  await physics_frame
  jump=maxf(jump,at.distance_to(h.position))
  at=h.position
 check(ride.position.z*ride.lane<0 and jump<1,"and don't get flung when it loops (%.1f m)"%jump)
 # Traffic brakes for you, takes a shove without flipping, then drives on.
 var cab=b.cars[4]
 var side=cab.lane
 for other in b.cars:if other!=cab and other.lane==side:other.position.z=(20+b.cars.find(other)%3*6)*side
 cab.position.z=-20*side
 b.district.clock=1.0
 put(Vector3(cab.position.x,.1,-8*side))
 var closest=99.0
 for i in 150:
  h.position=Vector3(cab.position.x,.1,-8*side)
  await physics_frame
  closest=minf(closest,absf(cab.position.z-h.position.z))
 check(closest>3.6 and closest<5,"traffic stops short of you (%.1f m)"%closest)
 put(Vector3(cab.position.x-2*side,.1,cab.position.z))
 var lane_x=cab.position.x
 cab.knock(Vector3(9*side,6,0),cab.global_position)
 var tilt=1.0
 for i in 60:
  await physics_frame
  tilt=minf(tilt,cab.global_basis.y.y)
 check(cab.loose and tilt>.75 and absf(cab.position.x-lane_x)>.3,"a car with a driver slides, never flips (%.2f, %.1f m)"%[tilt,absf(cab.position.x-lane_x)])
 put(Vector3(0,.1,30))
 for i in 420:
  await physics_frame
  if not cab.loose and cab.drift==0:break
 check(not cab.loose and absf(cab.position.x-lane_x)<.05,"then pulls back into the lane (%s %.2f %.2f)"%[cab.loose,cab.still,cab.position.x-lane_x])
 print("Car failures ",failed)
 quit(1 if failed else 0)
