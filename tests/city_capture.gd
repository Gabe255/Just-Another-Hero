extends SceneTree
## Staged screenshots for review. PATROL_CAPTURE = output dir, CAPTURE_VIEWS = comma list (default all).
const VIEWS={
 "street":[Vector3(0,0,22),Vector3(.02,0,0),false],
 "central":[Vector3(-20,0,-48),Vector3(-.12,0,0),false],
 "strip":[Vector3(80,0,-46),Vector3(-.05,0,0),false],
 "harbor":[Vector3(100,0,-38),Vector3(-.08,PI-.25,0),false],
 "bayview":[Vector3(82,0,52),Vector3(-.08,PI,0),false],
 "park":[Vector3(9,0,66),Vector3(-.1,PI+.5,0),false],
 "university":[Vector3(-36,0,82),Vector3(-.06,1.57,0),false],
 "skyline":[Vector3(0,40,30),Vector3(-.35,0,0),true],
 "shops_east":[Vector3(3,0,2),Vector3(.05,-1.5,0),false],
 "shops_west":[Vector3(-3,0,14),Vector3(.05,1.5,0),false],
 "rooftops":[Vector3(-4,24,12),Vector3(-.5,-2.4,0),true],
 "bus_stop":[Vector3(7,0,24),Vector3(.05,-.6,0),false],
 "crowd":[Vector3(0,0,6),Vector3(-.05,-.35,0),false],
 "market":[Vector3(1,0,405),Vector3(-.35,.5,0),false],
 "coffee":[Vector3(0,0,401.2),Vector3(-.35,0,0),false],
 "corner":[Vector3(1,0,403),Vector3(-.35,.4,0),false],
 "apartment":[Vector3(2,0,406),Vector3(-.4,.3,0),false],
 "bedrooms":[Vector3(0,0,401.5),Vector3(-.45,0,0),false],
 "robbery":[Vector3(-6,0,-6),Vector3(-.1,2.6,0),false],
 "rescue":[Vector3(4,8,-14),Vector3(-.05,-.7,0),true],
 "accident":[Vector3(-1,0,12),Vector3(-.1,0,0),false],
 "idle":[Vector3(0,0,22),Vector3(.02,0,0),false],
 "combat":[Vector3(1.5,0,-9.5),Vector3(-.05,.25,0),false],
 "dusk":[Vector3(0,0,22),Vector3(.02,0,0),false],
 "night":[Vector3(0,0,22),Vector3(.02,0,0),false],
 "night_sky":[Vector3(0,40,30),Vector3(-.35,0,0),true],
 "director":[Vector3(2.6,0,13),Vector3(-.06,.3,0),false],
 "nocturnal":[Vector3(2.6,0,13),Vector3(.1,.3,0),false],
}
const PLACE={"market":"market","coffee":"coffee","corner":"corner","apartment":"apartment","bedrooms":"apartment"}

func _initialize():
 call_deferred("capture")

func capture():
 var game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://city-review-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 game.start(0)
 var wanted=OS.get_environment("CAPTURE_VIEWS")
 for view in VIEWS:
  if wanted!="" and not view in wanted.split(","):continue
  var v=VIEWS[view]
  var city=game.city
  if city.inside.place!="":
   city.inside.close()
   city.street(true)
  city.events.clear()
  game.hero.collision_mask=1
  game.hero.bounds=Vector3.ZERO
  city.data.clock=19*60.0 if view=="apartment" else ({"nocturnal":22*60.0,"night":22*60.0,"night_sky":21.5*60.0,"dusk":19*60.0}.get(view,15*60.0))
  if PLACE.has(view):
   city.inside.open(PLACE[view],game.hero)
   city.street(false)
  if view in ["robbery","rescue","accident"]:
   city.events.next_kind=["robbery","rescue","accident"].find(view)
   city.events.spawn()
   for i in 60:await physics_frame
  if view in ["director","nocturnal"]:
   city.events.spawn_villain()
   city.events.villain_timer=1e9
   for i in 30:await physics_frame
  game.hero.position=v[0]
  game.hero.flying=v[2]
  game.hero.pivot.rotation=v[1]
  for i in 12:await physics_frame
  if view=="idle":
   for i in 540:await physics_frame
  if view=="combat":
   var d=game.incident.drones[0].position
   for m in ["Jab","Cross","Launcher"]:
    game.landed(d+Vector3(randf_range(-.6,.6),randf_range(-.2,.4),0),m)
    for i in 5:await physics_frame
  await RenderingServer.frame_post_draw
  var path=OS.get_environment("PATROL_CAPTURE").path_join(view+".png")
  if root.get_texture().get_image().save_png(path)!=OK:
   quit(1)
   return
  print("CAPTURE ",view)
 quit()
