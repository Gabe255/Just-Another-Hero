extends SceneTree
## Native environment review. Same fixed camera positions and clock for each revision.
const ANGLES={
 "avenue":[Vector3(3.8,2.05,18),Vector3(-4.4,4,-4),845],
 "market":[Vector3(4.3,1.72,4.6),Vector3(12.3,2.32,.2),910],
 "coffee":[Vector3(-6.9,1.81,14),Vector3(-12.25,3.36,9.7),935],
 "roofs":[Vector3(30,30,32),Vector3(-9,12,1),945],
 "alley":[Vector3(-29,2.1,25),Vector3(-28,4,2),985],
 "crossing":[Vector3(-4,2.4,-12),Vector3(5,4,0),1305],
 "central":[Vector3(-7,15,-40),Vector3(-24,10,-68),860],
 "strip":[Vector3(78.5,3.5,-52),Vector3(84,8,-85),1270],
 "harbor":[Vector3(85,5,8),Vector3(115,10,-9),1020],
 "bayview":[Vector3(79,2.23,72),Vector3(95,3,62),880],
 "park":[Vector3(-.6,1.72,58.3),Vector3(.7,2.76,74),835],
 "campus":[Vector3(-78,2.4,89),Vector3(-83,8.7,62),900],
 "mews":[Vector3(-8.1,1.62,24.48),Vector3(-20.4,2.39,25.7),1124],
 "pier":[Vector3(117,2.2,73),Vector3(122,3.1,104),1020],
 "tower":[Vector3(-8,31,-7),Vector3(-20,23,-21),983],
 "skyline":[Vector3(3,56,72),Vector3(-18,29,-80),1125]}
var game
var cam=Camera3D.new()
var folder=OS.get_environment("MAP_CAPTURE")

func _initialize():call_deferred("review")

func review():
 seed(209)
 game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://review-map-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 game.start(0)
 game.hud.hide()
 game.tutorial.hide()
 game.hero.hide()
 game.set_physics_process(false)
 root.add_child(cam)
 cam.fov=64
 cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 cam.make_current()
 var args=OS.get_cmdline_user_args()
 var perf="--perf" in args
 print("RENDER ",root.size," lite ",game.lite()," scale ",root.scaling_3d_scale)
 for name in ANGLES:
  if name not in args and not "--all" in args:continue
  var view=ANGLES[name]
  game.hero.position=view[0]
  game.city.data.clock=view[2]
  game.block.daylight(view[2])
  cam.position=view[0]
  cam.look_at(view[1])
  for actor in game.city.crowd:actor.set_tier(0 if actor.position.distance_to(cam.position)<30 else 2)
  for i in 5:await RenderingServer.frame_post_draw
  var image=root.get_texture().get_image()
  if image.save_png(folder.path_join(name+".png"))!=OK:
   quit(1)
   return
  var times=[]
  var calls=0
  var triangles=0
  for i in (24 if perf else 2):
   var before=Time.get_ticks_usec()
   await RenderingServer.frame_post_draw
   times.append((Time.get_ticks_usec()-before)*.001)
   calls+=int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
   triangles+=int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
  times.sort()
  var n=times.size()
  print("VIEW %s frames=%s median_ms=%.2f p95_ms=%.2f draws=%d primitives=%d"%[name,n,times[n/2],times[ceili(.95*n)-1],calls/n,triangles/n])
 quit()
