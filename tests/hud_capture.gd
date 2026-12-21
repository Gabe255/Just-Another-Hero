extends SceneTree
## Deterministic poses for native layout review. Writes only in PATROL_CAPTURE and an isolated profile.
var game
func _initialize():call_deferred("review")

func take(id):
 for i in 5:await physics_frame
 await RenderingServer.frame_post_draw
 var file=OS.get_environment("PATROL_CAPTURE").path_join(id+".png")
 if root.get_texture().get_image().save_png(file)!=OK:
  quit(1)
  return
 print("SAVED ",id)

func review():
 seed(173)
 game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://ui-review-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 game.start(0)
 var h=game.hero
 var c=game.city
 c.data.clock=14*60.0
 await take("patrol")
 h.position=Vector3(-2,.03,-9.65)
 h.reset_physics_interpolation()
 game.incident.timers=[.49,1.7]
 game.voice_time=0
 await take("guard")
 game.menu("phone")
 await take("phone")
 game.menu("pause")
 await take("controls")
 game.menu("")
 game.incident.info.merge({"hp":[0,0],"closed":true,"rescued":true,"reported":true},true)
 for d in game.incident.drones:d.hide()
 game.incident.delivery.hide()
 h.position=Vector3(2,.02,14)
 h.reset_physics_interpolation()
 c.events.spawn_villain()
 game.voice_time=0
 c.events.villain_timer=.23
 await take("counter")
 c.events.clear()
 c.events.next_kind=1
 c.events.spawn()
 h.position=Vector3(0,6,0)
 h.flying=true
 h.pivot.rotation=Vector3(0,1.25,0)
 h.reset_physics_interpolation()
 await take("direction")
 c.events.clear()
 h.flying=false
 h.position=Vector3(2,.04,1)
 h.pivot.rotation=Vector3(.09,-1.43,0)
 h.reset_physics_interpolation()
 game.timer=0
 await take("signs")
 quit()
