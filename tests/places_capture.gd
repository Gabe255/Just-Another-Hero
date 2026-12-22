extends SceneTree
## CAPTURE=/tmp/places godot --path game --script ../tests/places_capture.gd -- lab campus rooms street
var cam=Camera3D.new()
var game
var out=OS.get_environment("CAPTURE")
var args=OS.get_cmdline_user_args()

func _initialize():call_deferred("capture")

func shot(id,eye,target,fov=70):
 cam.fov=fov
 cam.position=eye
 cam.look_at(target)
 for i in 3:await RenderingServer.frame_post_draw
 if root.get_texture().get_image().save_png(out.path_join(id+".png"))!=OK:
  quit(1)
 print("SHOT ",id," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))

func capture():
 seed(209)
 game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://places-review-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 game.start(0)
 game.hud.hide()
 game.tutorial.hide()
 game.hero.hide()
 game.set_physics_process(false)
 root.add_child(cam)
 cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 cam.make_current()
 var city=game.city
 var inside=city.inside
 game.block.daylight(880)
 if "campus" in args:
  await shot("quad",Vector3(-90,3.4,87),Vector3(-104,3.4,82),60)
  await shot("court",Vector3(-101,6,61),Vector3(-111,1.6,54),61)
 if "street" in args:
  await shot("street",Vector3(3,2.2,19),Vector3(-11,4,7))
  await shot("roofs",Vector3(-5,37,32),Vector3(-16,13,1))
 if "blocks" in args:
  var views={
   "west":[Vector3(3,8,17),Vector3(-12,8,10),920],
   "service":[Vector3(-33,5.2,-15),Vector3(-25,5,-10),840],
   "harbor":[Vector3(87,4,-16),Vector3(74,6,-22),845],
   "evergreen":[Vector3(2.55,1.82,61.4),Vector3(5,1.4,58),880],
   "central":[Vector3(-75,12,-36),Vector3(-61,20,-54),905],
   "strip":[Vector3(78,4,-52),Vector3(88,7,-72),1270],
   "bay":[Vector3(81,2.3,58),Vector3(72,2.8,65),860]}
  for key in views:
   if "cart" in args and key!="evergreen":continue
   if "gable" in args and key!="bay":continue
   var v=views[key]
   game.block.daylight(v[2])
   await shot(key,v[0],v[1],58)
 city.street(false)
 if "lab" in args:
  game.block.daylight(120)
  var stage=game.cutscene
  for mode in 2:
   stage.origin=mode
   stage.build_lab()
   stage.lab_walls()
   await shot("lab"+str(mode),stage.LAB+Vector3(2,2.1,4),stage.LAB+Vector3(-.5,1.9,-3.5),64)
   stage.set_root.queue_free()
   await process_frame
 for id in inside.PLACES:
  if id not in args and ("campus" if id=="campus" else "rooms") not in args:continue
  inside.open(id,game.hero)
  for hour in [13,22]:
   game.block.hour=hour
   var p=inside.ORIGIN
   cam.position=p+Vector3(.6,2.08,inside.PLACES[id][3].y-.6)
   inside.tick(.01)
   await shot(id+str(hour),cam.position,p+Vector3(0,1.45,-1.8),78)
   if id=="campus":
    cam.position=p+Vector3(1,1.86,2.95)
    inside.tick(.01)
    await shot("lecture"+str(hour),cam.position,p+Vector3(0,1.56,-4.2),69)
  inside.close()
  await process_frame
 quit()
