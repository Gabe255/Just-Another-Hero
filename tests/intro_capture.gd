extends SceneTree
## Screenshots of every cutscene shot. PATROL_CAPTURE = output dir, SCENE = morning | origin0 | origin1.

func _initialize():
 call_deferred("capture")

func capture():
 var game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://intro-review-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 await process_frame
 var out=OS.get_environment("PATROL_CAPTURE")
 var scene=OS.get_environment("SCENE")
 game.play_origin(1 if scene=="origin1" else 0,"morning" if scene=="morning" else "origin")
 var cs=game.cutscene
 for i in cs.shots.size():
  for part in [.35,.8]:
   while cs.playing and (cs.shot<i or cs.t<cs.shots[i].len*part):await process_frame
   await RenderingServer.frame_post_draw
   root.get_viewport().get_texture().get_image().save_png("%s/%s_%02d_%d.png"%[out,scene,i,part*100])
 print("CAPTURED ",cs.shots.size())
 quit()
