extends SceneTree
## Screenshots of every opening-cutscene shot, both origins. PATROL_CAPTURE = output dir.

func _initialize():
 call_deferred("capture")

func capture():
 var game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://intro-review-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 await process_frame
 var out=OS.get_environment("PATROL_CAPTURE")
 for which in [0,1]:
  game.intro(which)
  var cs=game.cutscene
  for i in cs.shots.size():
   while cs.playing and cs.shot<i:await process_frame
   if not cs.playing:break
   cs.t=cs.shots[i].len*.62-.5
   for f in 30:await process_frame
   var path="%s/intro%d_%d.png"%[out,which,i]
   root.get_viewport().get_texture().get_image().save_png(path)
   print("CAPTURE ",path)
   cs.t=cs.shots[i].len-.02
  while cs.playing:await process_frame
  for f in 10:await process_frame
  game.menu("select")
 quit()
