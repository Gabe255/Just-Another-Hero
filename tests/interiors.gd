extends SceneTree
## Exercise the real door and spot dispatchers without using a player save.
var failures=0

func check(ok,what):
 print("PASS " if ok else "FAIL ",what)
 if not ok:failures+=1

func _initialize():call_deferred("review")

func review():
 var g=load("res://patrol.tscn").instantiate()
 g.profile.path="user://inside-review-"+str(Time.get_ticks_usec())+".json"
 root.add_child(g)
 g.start(0)
 g.set_physics_process(false)
 var city=g.city
 var h=g.hero
 var room=city.inside
 for id in room.PLACES:
  h.position=room.door_point(id)+Vector3.UP*.05
  h.velocity=Vector3.ZERO
  for i in 14:
   await physics_frame
   h.step(1./60.)
  city.find_prompt()
  check(city.action=="enter:"+id,id+" entrance "+city.action)
  if city.action!="enter:"+id:continue
  city.use()
  await physics_frame
  check(room.place==id and room.spots.size()>1,id+" has activities")
  for hour in [13,22]:
   g.block.hour=hour
   room.tick(.016)
   check(room.lamps.size()>0 and room.lamps[0][0].light_energy>0,id+" lights "+str(hour))
  if id=="campus":
   Input.action_press("forward")
   for i in 220:
    await physics_frame
    h.step(1./60.)
    if h.position.z<room.ORIGIN.z-4.22:break
   Input.action_release("forward")
   city.find_prompt()
   check(city.action=="lecture","walk from hallway to class "+str(h.position))
   if city.action=="lecture":
    city.use()
    g.menu("")
  h.position=room.ORIGIN+Vector3(0,.05,room.PLACES[id][3].y-.86)
  h.velocity=Vector3.ZERO
  for i in 12:
   await physics_frame
   h.step(1./60.)
  city.find_prompt()
  check(city.action=="exit",id+" exit")
  city.action="exit"
  city.use()
  await physics_frame
  check(room.get_child_count()==0 and room.place=="",id+" unload")
 print("Room failures ",failures)
 quit(int(failures>0))
