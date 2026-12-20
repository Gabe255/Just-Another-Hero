extends SceneTree
## Staged screenshots for review. PATROL_CAPTURE = output dir, CAPTURE_VIEWS = comma list (default all).
const VIEWS={
 "street":[Vector3(0,0,22),Vector3(.02,0,0),false],
 "shops_east":[Vector3(3,0,2),Vector3(.05,-1.5,0),false],
 "shops_west":[Vector3(-3,0,14),Vector3(.05,1.5,0),false],
 "rooftops":[Vector3(-4,24,12),Vector3(-.5,-2.4,0),true],
 "bus_stop":[Vector3(7,0,24),Vector3(.05,-.6,0),false],
}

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
  if game.has_method("stage"):game.stage(view)
  game.hero.position=v[0]
  game.hero.flying=v[2]
  game.hero.pivot.rotation=v[1]
  for i in 12:await physics_frame
  await RenderingServer.frame_post_draw
  var path=OS.get_environment("PATROL_CAPTURE").path_join(view+".png")
  if root.get_texture().get_image().save_png(path)!=OK:
   quit(1)
   return
  print("CAPTURE ",view)
 quit()
