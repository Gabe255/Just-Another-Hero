extends SceneTree

func _initialize():
 call_deferred("capture")

func capture():
 var game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://street-review-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 game.start(0)
 for view in ["street","shops","station"]:
  if view=="shops":
   game.hero.position=Vector3(4,0,0)
   game.hero.pivot.rotation=Vector3(.09,-1.45,0)
  if view=="station":
   game.hero.position=Vector3(0,9,-4)
   game.hero.flying=true
   game.hero.pivot.rotation=Vector3(-.13,0,0)
  for i in 10:await physics_frame
  await RenderingServer.frame_post_draw
  var path=OS.get_environment("PATROL_CAPTURE").path_join(view+".png")
  if root.get_texture().get_image().save_png(path)!=OK:
   quit(1)
   return
  print("CAPTURE ",view)
 quit()
