extends SceneTree
# Run with a disposable HOME. Use the native renderer for visual checks.
var game
func _initialize():
 call_deferred("showcase")

func shot(name):
 for i in 4: await process_frame
 await RenderingServer.frame_post_draw
 var image=root.get_texture().get_image()
 if image.save_png(OS.get_environment("PATROL_CAPTURE")+"/"+name+".png") != OK:
  quit(1)
 print("CAPTURE ",name)

func showcase():
 if OS.get_environment("PATROL_CAPTURE").is_empty():
  quit(1)
  return
 game=load("res://patrol.tscn").instantiate()
 game.profile.path="user://capture-"+str(Time.get_ticks_usec())+".json"
 root.add_child(game)
 await shot("powered")
 game.index=1
 game.draw_menu()
 await shot("armored")
 game.index=2
 game.choose()
 await shot("civilian")
 game.choose()
 game.start(1)
 for i in 12:await physics_frame
 await shot("street")
 game.hero.flying=true
 game.hero.position.y=5
 for i in 33:await physics_frame
 await shot("wings")
 game.start(0)
 Input.action_press("forward")
 for i in 19:await physics_frame
 await shot("run")
 Input.action_release("forward")
 quit()
