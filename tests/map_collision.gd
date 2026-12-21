extends SceneTree
## Run from the repo root with godot --headless --path game --fixed-fps 60 --script ../tests/map_collision.gd
var failed=0
var hero
func _initialize():call_deferred("test")

func check(ok,title):
 print(("PASS " if ok else "FAIL ")+title)
 if not ok:failed+=1

func surface(p,title):
 var hit=hero.ray(p+Vector3.UP*1.7,p-Vector3.UP*.4)
 check(not hit.is_empty() and absf(hit.position.y-p.y)<.06,title+" at "+str(p))

func parkour(origin):
 hero.origin=origin
 hero.change_outfit(false)
 for barrier in [8,-8]:
  hero.reset()
  hero.position=Vector3(0,.05,barrier+7)
  Input.action_press("forward")
  Input.action_press("boost")
  var vaulted=false
  for i in 80:
   await physics_frame
   hero.step(1./60.)
   vaulted=vaulted or hero.state=="Vault"
   if hero.position.z<barrier-1.3:break
  Input.action_release("boost")
  Input.action_release("forward")
  check(vaulted and hero.position.z<barrier-1.3,"boost across barrier %d, origin %d"%[barrier,origin])
 # Climb the street side just beside East Cut and mantle onto the original east-side block.
 hero.reset()
 hero.position=Vector3(10,.06,-17.)
 Input.action_press("right")
 Input.action_press("boost")
 var climbed=false
 var mantled=false
 for i in 210:
  await physics_frame
  hero.step(1./60.)
  climbed=climbed or hero.state=="Climb"
  mantled=mantled or hero.state=="Mantle"
  if hero.position.x>13.2:break
 Input.action_release("right")
 Input.action_release("boost")
 check(climbed and mantled and hero.position.x>13.2 and hero.position.y>13.95,"climb and mantle beside East Cut, origin "+str(origin))
 # Start airborne, parallel to the rear wall. This exercises actual side probes.
 hero.reset()
 hero.position=Vector3(-26.09,5.,3.)
 hero.velocity=Vector3(0,0,-14.)
 Input.action_press("forward")
 Input.action_press("boost")
 var running=0
 for i in 14:
  await physics_frame
  hero.step(1./60.)
  if hero.state=="WallRun":running+=1
 Input.action_release("forward")
 Input.action_release("boost")
 check(running>=10,"wall run on service frontage, origin "+str(origin))

func test():
 var game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://collision-map-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 game.start(0)
 game.set_physics_process(false)
 hero=game.hero
 await physics_frame
 await physics_frame
 for s in [-1,1]:
  for i in 7:
   var h=9+(i*7+3*s+12)%17
   var z=10*i-30
   surface(Vector3(14*s,h,z),"original roof")
   surface(Vector3(18*s,h+1.16,z),"chiller")
   if i%3==1:
    for f in range(1,int((h-.4)/3)):
     surface(Vector3(s*11.65,3*f+.93,z),"escape")
  var lane=25 if s<0 else -15
  var action="left" if s<0 else "right"
  hero.reset()
  hero.position=Vector3(s*10.4,.05,lane)
  Input.action_press(action)
  for tick in 255:
   hero.step(1./60.)
   if hero.position.x*s>27.:break
   await physics_frame
  Input.action_release(action)
  check(hero.position.x*s>27. and hero.is_on_floor() and absf(hero.position.z-lane)<.1,"walk through passage "+str(lane))
 for route in game.city.DISTRICT_ROUTES:
  var free=true
  for h in [.3,1.1,1.8]:
   var v=Vector3.UP*h
   if hero.ray(route[2]+v,route[3]+v):free=false
  check(free,route[0]+" • "+route[1]+" route")
 for door in ["market","coffee","corner","apartment"]:
  var p=game.city.inside.door_point(door)
  var toward=Vector3.RIGHT*signf(p.x)
  var wall=hero.ray(p+Vector3.UP,p+Vector3.UP+toward*1.5)
  check(not wall.is_empty() and absf(absf(wall.position.x)-12.5)<.01,door+" entrance")
 surface(Vector3(-82,16,60.4),"bell gallery")
 surface(Vector3(125,30.8,-12),"crane")
 for origin in 2:await parkour(origin)
 print("Map failures ",failed)
 quit(1 if failed else 0)
